"""A smooth scalp without ears for each baked body, with its hairline and head shape keys."""

import numpy as np
from scipy.ndimage import map_coordinates
from scipy.special import sph_harm_y

from garments import Library
from groom import unit
from source import OUTPUT
from .geometry import PI, dot, heading, ramp, spline
from .torso import Torso

SHAPES = ("profile2", "profile3", "round", "square", "age")
ORIGIN = {"male": [0, .054, -.008], "female": [0, .043, -.005]}
# Right half of the hairline from the forehead over temple, sideburn and ear to the nape.
HAIRLINE = np.array([
    [0, 54, -95], [23, 55, -91], [42, 55, -82], [53, 47, -75], [59, 33, -71], [64, 19, -63],
    [68, 4, -47], [70, -13, -33], [71, -33, -27], [72, -36, -19], [74, -17, -13], [75, -1, -8],
    [76, 4, 6], [75, -3, 22], [70, -22, 32], [63, -46, 39], [55, -70, 47], [45, -87, 56],
    [26, -92, 67], [0, -93, 73]], dtype=float)


def displacement(model, attribute):
    """Expand a sparse position channel from the MakeHuman conversion."""
    item = model.document["accessors"][attribute]
    delta = np.zeros((item["count"], 3))
    if "sparse" not in item:
        return delta

    def read(key, dtype):
        view = model.document["bufferViews"][item["sparse"][key]["bufferView"]]
        return np.frombuffer(model.source, dtype, view["byteLength"] // np.dtype(dtype).itemsize,
                             view["byteOffset"])

    delta[read("indices", "<u2")] = read("values", "<f4").reshape(-1, 3)
    return delta


def orders(degree):
    return [(l, m) for l in range(degree + 1) for m in range(l + 1)]


def harmonics(polar, turn, degree):
    """Tabulate real spherical harmonics, first the cosine and then the sine half of each order."""
    waves = [(sph_harm_y(l, m, polar, 0.).real, m * turn) for l, m in orders(degree)]
    return np.stack([p * np.cos(a) for p, a in waves] + [p * np.sin(a) for p, a in waves], axis=-1)


class Skull:
    STEPS = (181, 361)

    def __init__(self, body):
        model = Library(OUTPUT / (body + ".glb"))
        self.body = body
        self.joints = self.skeleton(model)
        self.origin = self.joints["head"][1] + ORIGIN[body]
        self.torso = Torso(body, self.origin)
        mesh = next(m for m in model.document["meshes"] if m["name"] == "skin")
        part = mesh["primitives"][0]
        points = (model.read(part["attributes"]["POSITION"]) - self.origin) * 1000
        targets = dict(zip(mesh["extras"]["targetNames"], part["targets"]))
        shapes = [displacement(model, targets[key]["POSITION"]) for key in SHAPES]
        self.ears = self.breadth(points)
        scalp, pull = self.scalp(points, model.read(part["attributes"]["NORMAL"]))
        data = np.concatenate([np.linalg.norm(points, axis=1)[:, None], *shapes], axis=1)[scalp]
        self.tabulate(unit(points[scalp]), data, pull[scalp])

    @staticmethod
    def skeleton(model):
        skin = model.document["skins"][0]
        pivots = -model.read(skin["inverseBindMatrices"])[:, 12:15]
        joints, parents = {}, {}
        for index, pivot in zip(skin["joints"], pivots):
            node = model.document["nodes"][index]
            joints[node["name"]] = (parents.get(index), pivot)
            parents.update({child: node["name"] for child in node.get("children", [])})
        return joints

    @staticmethod
    def breadth(points):
        """Measure how far the ears stand off the middle of the head."""
        x, y, z = abs(points[:, 0]), points[:, 1], points[:, 2]
        return x[(x > 60) & (y < 15) & (y > -60) & (z > -30) & (z < 40)].max()

    @staticmethod
    def scalp(points, normals):
        """Choose the skin for the fit and tell how much it weighs above and below it.

        Skin above weighs more, so that the smooth scalp rests on its bumps like an upper hull. The ears would leave dents.
        The face only pushes outwards, so that a fringe passes over the brows and ignores the eyes. The nose hardly counts."""
        x, y, z = abs(points[:, 0]), points[:, 1], points[:, 2]
        outside = dot(unit(points), normals)[:, 0] > .15
        ear = (x > 62) & (y < 0) & (y > -68) & (z > -18) & (z < 30)
        face = (z < -62) & (y < 12) & (x < 60)
        nose = face & (x < 24) & (y < -14)
        throat = (y < -60) & (z < 20)
        pull = np.stack((np.where(nose, .03, 14.), np.where(face, .03, 1.)), axis=-1)
        return outside & (y > -118) & ~ear & ~throat, pull

    def tabulate(self, directions, data, pull, degree=20):
        """Fit every channel and sample it on a one degree grid of directions."""
        polar = np.arccos(np.clip(directions[:, 1], -1, 1))
        basis = harmonics(polar, np.arctan2(directions[:, 0], -directions[:, 2]), degree)
        energy = np.array([(l * (l + 1.)) ** 2 for l, _ in orders(degree)] * 2)
        stiffness = np.diag(energy * len(basis) * 2.5e-8 + 1e-9)
        weight = np.ones(len(basis))
        for _ in range(8):
            weighed = basis.T * weight
            fit = np.linalg.solve(weighed @ basis + stiffness * weight.mean(), weighed @ data)
            weight = np.where(data[:, 0] > basis @ fit[:, 0], *pull.T)
        cosine, sine = np.split(fit, 2)
        phi, theta = np.linspace(0, PI, self.STEPS[0]), np.linspace(-PI, PI, self.STEPS[1])
        table = np.zeros((*self.STEPS, data.shape[1]))
        for i, (l, m) in enumerate(orders(degree)):
            along = sph_harm_y(l, m, phi, 0.).real
            around = np.cos(m * theta)[:, None] * cosine[i] + np.sin(m * theta)[:, None] * sine[i]
            table += along[:, None, None] * around
        rays = heading(theta, phi[:, None])
        surface = rays * table[..., :1]
        ring = np.concatenate((surface[:, -2:-1], surface, surface[:, 1:2]), axis=1)
        normal = np.cross(np.gradient(ring, axis=1), np.gradient(ring, axis=0))[:, 1:-1]
        normal[[0, -1]] = rays[[0, -1]]
        self.table = np.concatenate((table[..., :1], unit(normal), table[..., 1:]), axis=-1)

    def sample(self, directions, channels):
        d = directions.reshape(-1, 3)
        row = np.arccos(np.clip(d[:, 1], -1, 1)) / PI * (self.STEPS[0] - 1)
        column = (np.arctan2(d[:, 0], -d[:, 2]) / PI + 1) * .5 * (self.STEPS[1] - 1)
        out = [map_coordinates(self.table[..., c], (row, column), order=1) for c in channels]
        return np.stack(out, axis=-1).reshape(*directions.shape[:-1], -1)

    def normal(self, directions):
        return unit(self.sample(directions, (1, 2, 3)))

    def surface(self, directions, lift=0.):
        """Place points above the scalp, measured along its normal."""
        lift = np.broadcast_to(np.asarray(lift, dtype=float), directions.shape[:-1])[..., None]
        return directions * self.sample(directions, (0,)) + self.normal(directions) * lift

    def clearance(self, points):
        """Measure how far points hover above the scalp along the ray from the skull centre."""
        return np.linalg.norm(points, axis=-1) - self.sample(unit(points), (0,))[..., 0]

    def hairline(self, s, *, forehead=0., sideburn=1.):
        """Trace the hairline from the left nape over the forehead at 0 to the right nape at 1."""
        landmarks = HAIRLINE.copy()
        landmarks[:5, 1] += forehead * np.array([1, 1, 1, .8, .4])
        landmarks[7:11] += (1 - sideburn) * np.array([[2, 7, 5], [3, 24, 10], [1, 26, 5], [0, 11, 2]])
        half = spline(landmarks, np.linspace(0, 1, 400))
        length = np.concatenate(([0], np.cumsum(np.linalg.norm(np.diff(half, axis=0), axis=1))))
        t = np.abs(np.asarray(s, dtype=float))
        edge = np.stack([np.interp(t * length[-1], length, half[:, k]) for k in range(3)], axis=-1)
        edge[..., 0] *= np.where(np.asarray(s) < 0, -1, 1)
        return unit(edge)

    def offsets(self, points, anchors):
        """Move roots with the head shapes. Hanging lengths keep the offset of their anchor."""
        follow = ramp(150, 40, self.clearance(points))[..., None]
        out = {}
        for i, key in enumerate(SHAPES):
            delta = self.sample(unit(anchors), range(4 + 3 * i, 7 + 3 * i)) * follow
            delta[np.linalg.norm(delta, axis=-1) < .00024] = 0
            out[key] = delta
        return out

    def weights(self, points, _, chest):
        """Anchor roots to the head, loose ends to the two hair joints and front lengths to the chest."""
        links = np.zeros((len(points), len(self.joints)))
        joint = list(self.joints).index
        y, z = points[:, 1], points[:, 2]
        loose = ramp(-34, -174, y) * (.19 + .56 * ramp(6, 116, z)) * (1 - chest)
        rest = ramp(-90, -235, y) * .85 * chest
        ends = ramp(-114, -254, y)
        links[:, joint("head")] = 1 - loose - rest
        links[:, joint("hair")] = loose * (1 - ends)
        links[:, joint("ends")] = loose * ends
        links[:, joint("spine_03")] = rest
        return links

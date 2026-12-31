"""Cut necklines and sleeves on MakeHuman's tights helper and sew them to the exposed skin."""

import numpy as np

from complexion import fade
from gltf import normals
from layers_mesh import boundary, relax
from layers_sport import available, cover, straps, tailor
from source import DATA, Mesh
from tops.tailor import folds

from . import cuffs, necklines
from .shell import loops, packed


def neckline(model, neck):
    """Round the corners of a box cut, interpolating its width and depth across each shoulder."""
    x, y, z = model.points.T
    width, shoulder, _ = model.joints["upperarm_r"]
    front, drop, rear, fall, radius = {
        "round": (0.45, 0.034, 0.45, 0.003, 0.055),
        "boat": (0.57, 0.011, 0.59, 0.071, 0.036),
        "vee": (0.43, 0.066, 0.46, 0.017, 0.030),
        "shirt": (0.43, 0.052, 0.44, -0.022, 0.028),
        "zip": (0.43, 0.150, 0.44, -0.022, 0.012),
        "high": (0.397, -0.014, 0.39, -0.021, 0.042),
        "square": (0.48, 0.048, 0.61, 0.087, 0.013),
        "bias": (0.50, 0.050, 0.57, 0.091, 0.042),
    }[neck]
    back = fade(-0.036, 0.025, z)
    dx = abs(x) - width * (front + (rear - front) * back)
    dy = shoulder - y - (drop + (fall - drop) * back)
    slope = {"vee": 0.98, "shirt": 0.71, "zip": 1.50}.get(neck, 0)
    dy += abs(x) * slope * (1 - back)
    if neck == "bias":
        dy += x * 0.56
    corner = np.hypot(np.maximum(dx + radius, 0), np.maximum(dy + radius, 0))
    return corner + np.minimum(np.maximum(dx, dy) + radius, 0) - radius


def sleeve(model, cut):
    """Measure a cuff perpendicular to the actual upper or lower arm, on both sides."""
    arm = model.joints["upperarm_r"]
    x, y, z = model.points.T
    back = np.clip((z + 0.022) / 0.064, 0, 1)
    width = 0.89 if cut.neck == "square" else 0.94
    curve = 0.325 * np.clip((arm[1] + 0.025 - y) / 0.17, 0, 1)**1.5
    armhole = arm[0] * (width + 0.04 * back + curve) - abs(x)
    if not cut.sleeve:
        return armhole
    elbow, wrist = model.joints["lowerarm_r"], model.joints["hand_r"]
    segment = int(cut.sleeve >= 1)
    start, end = ((arm, elbow), (elbow, wrist))[segment]
    length = np.linalg.norm(end - start)
    points = np.column_stack((abs(x), y, z))
    distance = (cut.sleeve - segment) * length - (points - start) @ ((end - start) / length)
    bones = [i for i, name in enumerate(model.joints) if name.startswith(("upperarm", "lowerarm", "hand"))]
    sleeve = np.where(model.weights[:, bones].sum(axis=1) > 0.35, distance, 1)
    return np.where(x < 0, armhole, sleeve) if cut.style == "punk" else sleeve


def openings(points, faces):
    """Identify the four open edges by their position in the bind pose."""
    rings = sorted(loops(faces), key=lambda r: points[r, 0].mean())
    left, first, second, right = rings
    waist, neck = sorted((first, second), key=lambda r: points[r, 1].mean())
    return waist, (neck, left, right)


class Bodice:
    def __init__(self, model):
        self.model = model
        points = model.points
        self.helper = Mesh(DATA / "3dobjs/base.obj", "helper-tights").triangles[:, :, 0]
        self.outward = normals(points, self.helper)
        self.region = available(model, points[model.faces, 1].mean(axis=1) >= 0.20)
        x, y, z = points.T
        width, shoulder, _ = model.joints["upperarm_r"]
        self.waist = model.joints["spine_02"][1]
        self.bottom = np.maximum(y - self.waist, abs(x) - 0.27)
        self.upper = self.region & (self.bottom[model.faces].mean(axis=1) > 0.050)
        self.limit = straps(abs(x), y - shoulder, z, width)

    def sew(self, shell, cut, number):
        """Stitch the neck and bare armholes to the original skin and leave every sleeve open."""
        model = self.model
        cuff = sleeve(model, cut)
        distance = self.limit
        if cut.neck != "scoop":
            distance = np.maximum(distance, np.minimum(neckline(model, cut.neck), cuff))
        if cut.style in necklines.OPEN:
            distance = np.minimum(distance, necklines.opening(model, cut.style))
        distance = np.minimum(distance, self.bottom)
        free = cuffs.free_arms(cut)
        hang = np.where(model.points[:, 0] > 0, cuff, 1) if cut.style == "punk" else cuff
        under = np.minimum(distance, hang - cuffs.reach(cut)) if free else distance
        covered = cover(model.faces, self.region, under)
        exposed = self.upper & ~covered
        panels = self.helper[distance[self.helper].mean(axis=1) > 0.008]
        waistline, _ = openings(model.points, panels)
        panels = panels[~np.isin(panels, waistline).all(axis=1)]
        _, edges = openings(model.points, model.faces[covered])
        waist, borders = openings(model.points, panels)
        ease = cut.ease
        if cut.style in ("tiered", "dirndl"):
            ease += 0.033 * np.exp(-((cuff - 0.073) / 0.060)**2)
        if cut.style == "cabana":
            ease += 0.028 * np.exp(-((cuff - 0.044) / 0.035)**2)
        if cut.style == "kaftan":
            ease += 0.025 * fade(0.20, 0, cuff)
        if cut.style == "gothic":
            ease += 0.046 * fade(0.14, 0, cuff) + 0.015 * np.exp(-((cuff - 0.38) / 0.058)**2)
        if cut.style in cuffs.BELLS:
            wave = folds(model.points, model, cut.sleeve, cuff * 1000)
            ease += (0.008 * wave - 0.006) * fade(0.145, 0, cuff)
        elif free:
            ease += (cuffs.room(cut) - cut.ease) * fade(0.170, 0, hang)
        points = model.points.copy()
        width, height, _ = model.joints["upperarm_r"]
        armpit = np.hypot(abs(points[:, 0]) - width, points[:, 1] - height + 0.09)
        ease = 0.006 + (ease - 0.006) * fade(0.045, 0.13, armpit)
        ids = np.unique(panels)
        points[ids] += self.outward[ids] * ease[ids, None]
        cloth, edges = cuffs.seams(points, panels, borders, edges, free)
        joined = np.vstack((model.faces[exposed], cloth))
        ids, local = np.unique(cloth, return_inverse=True)
        rings = [(edge, False) for edge in (*edges, waist)]
        values = tailor(packed(points, model.deltas, model.weights), joined, ids, rings, level_y=False)
        points = values[:, :3]
        points[waist, 1] = self.waist
        cuffs.tuck(points, model.faces[exposed], free, model, cut, hang)
        if cut.style in ("sundress", "pinafore", "heart"):
            draw_straps(points, model.joints["upperarm_r"], cut.style, ids, model.faces[exposed])
        if cut.style == "heart":
            values = necklines.sweetheart(model, values, cloth, model.faces[exposed], borders[0], edges[0])
            local = np.searchsorted(ids, cloth)
            points = values[:, :3]
        smooth = normals(points, np.vstack((model.faces[~covered], cloth)))
        shapes = {key: values[:, 3*i:3*i+3] for i, key in enumerate(model.deltas, 1)}
        if cut.style in necklines.OPEN:
            necklines.expose(model, number, exposed, values, smooth, shapes)
        else:
            model.skin(f"dressTrim{number}", exposed, points, smooth, weights=values[:, 15:], **shapes)
        upper = values[ids]
        faces = local.reshape(-1, 3)
        rest = model.points[ids]
        if cut.style == "dirndl":
            distance = abs(upper[:, 0]) - width * (0.84 + 0.43 * fade(height - 0.025, height - 0.18, upper[:, 1]))
            rest = puff_sleeves(shell, upper, faces, distance, rest)
        else:
            shell.add(upper)
            shell.panel(faces)
        rims = [np.searchsorted(ids, edge) for edge in edges]
        if free:
            cuffs.turn(shell, rims, free, model, cut, rest)
        return np.searchsorted(ids, waist), rims


def draw_straps(points, shoulder, style, cloth, skin):
    """Narrow the straps, spreading the displacement into the shoulder but fixing neck and wrists."""
    x, y, _ = points[cloth].T
    along = abs(x) / shoulder[0]
    target = np.interp(along, [0.28, 0.41, 0.96, 1.20], [0.28, 0.58, 0.737, 1.20])
    pull = fade(-0.098, -0.003, y - shoulder[1])
    pull *= 1.0 if style == "sundress" else 0.78
    change = np.where((along > 0.28) & (along < 1.20), (target - along) * shoulder[0] * pull, 0)
    shift = np.zeros_like(points)
    shift[cloth, 0] = change * np.sign(x)
    shift[cloth, 1] = -change * 0.27 * fade(-0.005, 0.039, y - shoulder[1])
    interior = np.setdiff1d(skin, boundary(skin))
    points += relax(shift, skin, 18, interior)


def puff_sleeves(shell, values, faces, distance, rest):
    """Split the two-tone sleeve seams and the fitting surface along one curve through the helper triangles."""
    split = {}

    def joint(a, b):
        pair = min(a, b), max(a, b)
        if pair not in split:
            split[pair] = len(values) + len(split)
        return split[pair]

    panels = [[], []]
    for face in faces:
        side = distance[face] > 0
        if side.all() or not side.any():
            panels[int(side[0])].append(face)
        else:
            lone = int(side.sum() == 1)
            a, b, c = np.roll(face, -np.argmax(side == lone))
            u, v = joint(a, b), joint(a, c)
            panels[lone].append((a, u, v))
            panels[1 - lone].extend(((u, b, c), (u, c, v)))
    left, right = np.array(list(split)).T
    ratio = (distance[left] / (distance[left] - distance[right]))[:, None].clip(0.06, 0.94)
    values, rest = (np.vstack((rows, rows[left] + ratio * (rows[right] - rows[left]))) for rows in (values, rest))
    shell.add(values)
    colors = np.repeat([0, 1], [len(group) for group in panels])
    shell.panel(np.vstack(panels), colors[:, None])
    return rest

"""Fit the exposed abdomen to the waistbands of the original trousers and shorts."""

import numpy as np

from bake import OUTFITS, raise_waistband
from complexion import fade
from garments_fit import trousers
from layers_mesh import boundary
from source import Garment
from underwear.finish import back_ease, skin
from underwear.panels import CLOTH, LEGS


CUTS = {"waistJeans": 1, "waistDenim": 2, "waistSuit": 3, "waistWork": 7, "waistShorts": 8}
RISE = 0.024


def waistband(model, cut):
    """Intersect the recessed trousers at the belt and carry along their morphs and weights."""
    pattern = 2 if cut == 8 else cut
    cloth = Garment("clothes/" + OUTFITS[pattern - 1])
    fitted = cloth.fit(model.adult)
    points = model.convert(fitted)
    mesh = cloth.mesh
    mesh.uv_detail = cloth.fabric(points, cut == 7)
    if cut == 2 and model.gender == "male":
        raise_waistband(mesh, points)
    points = trousers(pattern, points, model.joints)["POSITION"]
    if cut == 8:
        hip = model.joints["thigh_r"][1]
        points[:, 1] -= 0.032 * fade(hip - 0.025, hip + 0.090, points[:, 1])
    faces, uv = mesh.triangles.transpose(2, 0, 1)
    faces = faces[mesh.uv_detail[uv[:, 0], 0] > 0]
    height = points[:, 1] - model.joints["pelvis"][1] - RISE
    a, b = faces, np.roll(faces, -1, axis=1)
    crossing = (height[a] <= 0) & (height[b] > 0)
    a, b = a[crossing], b[crossing]
    t = (height[a] / (height[a] - height[b]))[:, None]

    def row(data):
        return data[a] + (data[b] - data[a]) * t

    offsets = {key: row((cloth.fit(model.adult + change) - fitted) * model.scale)
               for key, change in model.shapes.items()}
    return dict(points=row(points), weights=row(cloth.transfer(model.weights)), **offsets)


def around(points, ring, depth):
    """Interpolate all attributes between the same two neighbours across the wrap at the back."""
    def angle(p):
        return np.arctan2(p[:, 0], p[:, 2] - depth)

    theta, axis = angle(points), angle(ring["points"])
    order = np.argsort(axis)
    index = np.searchsorted(axis[order], theta)
    a, b = order[index - 1], order[index % len(order)]
    turn = 2 * np.pi
    t = ((theta - axis[a]) % turn / ((axis[b] - axis[a]) % turn))[:, None]
    return {key: data[a] + t * (data[b] - data[a]) for key, data in ring.items()}


class Pattern:
    """Share the measured rings across the bra and cropped-top generators."""

    def __init__(self, block):
        self.centre = block.model.joints["pelvis"]
        rim = boundary(block.faces[block.legs])[:, 0]
        rim = rim[block.values["points"][rim, 1] > block.hip + 0.130]
        self.upper = {key: block.values[key][rim] for key in ("points", *block.model.deltas)}
        _, y, z = self.upper["points"].T
        self.upper["backEase"] = np.column_stack((np.zeros((len(y), 2)), back_ease(y, z, block.hip)))
        self.belts = {name: waistband(block.model, cut) for name, cut in CUTS.items()}

    def fit(self, piece, name):
        """Return untucked skin attributes. Supply the original block before applying backEase."""
        _, hip, depth = self.centre
        x, y, z = piece.points.T
        height = y - hip
        selected = (abs(x) < 0.26) & (height < 0.136) & (height >= -0.010)
        fitted = {key: piece.values[key].copy() for key in self.belts[name]}
        fitted["backEase"] = np.column_stack((np.zeros((len(y), 2)), back_ease(y, z, hip)))
        points = piece.points[selected]
        upper = around(points, self.upper, depth)
        belt = around(points, self.belts[name], depth)
        x, y, z = points.T
        h = y - hip
        fraction = np.clip((h - RISE) / (upper["points"][:, 1] - hip - RISE), 0, 1)
        front = fade(-0.064, -0.127, z)
        blend = 1 - fade(0.057, 0.136, h) * front
        tuck = 0.112 * fade(0.030, 0.017, h)
        ease = (0.040 + 0.015 * front) * np.sin(np.pi * fraction)
        angle = np.arctan2(abs(x), depth - z)
        pocket = fade(0.30, 0.87, angle) * fade(1.38, 1.04, angle)
        side = fade(1.18, 1.44, angle) * fade(2.22, 1.80, angle)
        allowance = ease + (0.010 + 0.043 * pocket - 0.025 * side) * fade(0.068, 0.030, h) - tuck
        for key, data in fitted.items():
            if key == "weights":
                strength = 0.33 * fade(0.130, RISE, h)
                data[selected] += strength[:, None] * (belt[key] - data[selected])
                continue
            start = belt.get(key, 0)
            goal = start + fraction[:, None] * (upper[key] - start)
            if key == "points":
                goal[:, 1] = y
                goal += (goal - self.centre) * [1, 0, 1] * allowance[:, None]
            data[selected] += blend[:, None] * (goal - data[selected])
        return fitted


def bridges(block):
    """Yield the abdomen fitted to each pair of trousers, down to its lining, with the original texture corners."""
    pattern = Pattern(block)
    piece = block.piece(block.legs)
    for level in (76, 43, 29, 21, 9):
        piece.material.fill(CLOTH)
        piece.cut(1000 * (piece.points[:, 1] - block.hip) - level, LEGS)
    original = piece.values
    for name in CUTS:
        piece.values = original | pattern.fit(piece, name)
        yield name, piece
        piece.values = original


def export(block):
    for name, piece in bridges(block):
        skin(piece, block.model, name, CLOTH)

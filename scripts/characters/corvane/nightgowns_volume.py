"""Let the cloth fall from the bust and give every sleeve its own volume."""

import numpy as np

from complexion import fade
from gltf import normals
from layers_mesh import boundary, relax
from tops.tailor import folds

TOP = 105  # Millimetres below the shoulder where the torso no longer touches the arms.


class Hull:
    """The widest reach of the chest above each level, which a loose gown hangs from."""

    def __init__(self, block):
        points = block.values["points"][np.unique(block.faces[block.torso])]
        points = points[abs(points[:, 0]) < 1.02 * block.width]
        drop = 1000 * (block.shoulder - points[:, 1])
        self.levels = np.arange(TOP, 301, 15)
        rows = [points[abs(drop - level) < 18] for level in self.levels]
        self.width = np.maximum.accumulate([abs(row[:, 0]).max() for row in rows])
        self.front = np.maximum.accumulate([-row[:, 2].min() for row in rows])
        self.rear = np.maximum.accumulate([row[:, 2].max() for row in rows])

    def at(self, drop, ease):
        """Half width, half depth and centre of the falling cloth."""
        width, front, rear = (np.interp(drop, self.levels, data) for data in (self.width, self.front, self.rear))
        return width + 0.3 * ease, (front + rear) / 2 + ease, (rear - front) / 2


def fall(piece, cut, hull, outer):
    """Push the chest panels out to the hull, so that nothing follows the body below the bust."""
    v = piece.values
    width, depth, centre = hull.at(v["drop"], cut.ease)
    x, _, z = outer.T
    z = z - centre
    reach = (abs(x / width)**2.3 + abs(z / depth)**2.3)**(1 / 2.3)
    angle = np.arctan2(x / width, -z / depth)
    wave = np.cos(cut.folds * angle + 0.38 * np.sin(3 * angle))
    pull = fade(TOP - 5, min(170, cut.seam - 12), v["drop"]) * fade(0.45, 0.08, v["sleeve"]) * (1 - cut.snug)
    scale = 1 + pull * (np.maximum(reach, 1) / np.maximum(reach, 1e-6) - 1)
    x, z = x * scale, z * scale
    swell = 1 + cut.gather * wave * fade(cut.seam - 80, cut.seam, v["drop"]) / np.maximum(0.1, np.hypot(x, z))
    outer[:, 0], outer[:, 2] = x * swell, z * swell + centre
    return pull


def sleeve(piece, model, cut):
    """Ease in millimetres along the arm, measured from the cuff."""
    if not cut.sleeve:
        return 0
    v = piece.values
    arm, wave = v["arm"], folds(piece.points, model, cut.sleeve, v["arm"])
    reach = fade(164, 232, abs(v["x"])) * fade(0.20, 0.84, v["sleeve"])
    if cut.neck == "bardot":
        reach *= fade(48, 90, v["neck"])
    length = 210 * min(cut.sleeve, 1) + 200 * max(cut.sleeve - 1, 0)
    grip = fade(4, 34, arm)
    if cut.cuff == "bell":
        return 34 * fade(174, 0, arm) * reach * (1 + 0.22 * wave)
    if cut.cuff == "flutter":
        return 24 * fade(95, 0, arm) * reach * (1 + 0.42 * wave)
    if cut.cuff == "kimono":
        return 30 * fade(270, 30, arm) * reach
    if cut.cuff == "puff":
        crown = np.exp(-((arm - 0.52 * length) / (0.42 * length))**2)
        return 36 * crown * grip * reach * (1 + 0.16 * wave)
    if cut.cuff == "bishop":
        return (9 + 25 * np.exp(-((arm - 74) / 62)**2)) * grip * reach * (1 + 0.20 * wave)
    if cut.cuff == "tight":
        return 0
    return (9 + 280 * cut.ease) * fade(320, 60, arm) * reach


def hang(outer, piece, cut):
    """Let the lower half of a wide cuff sag instead of standing round the wrist."""
    if cut.cuff == "kimono":
        v = piece.values
        below = fade(0.012, -0.030, outer[:, 1] - piece.points[:, 1])
        outer[:, 1] -= 0.045 * fade(170, 10, v["arm"]) * fade(0.30, 0.9, v["sleeve"]) * below


def calm(piece, block, loose):
    """Wide cloth ignores the small dents of a changing figure."""
    held = np.setdiff1d(loose, boundary(piece.faces))
    for key in block.model.deltas:
        piece.values[key] = relax(piece.values[key], piece.faces, 14, held)


def shape(piece, block, cut, hull):
    """Store the finished outer surface and its normals."""
    v = piece.values
    x, y, _ = piece.points.T
    arms = [i for i, name in enumerate(block.model.joints) if name.startswith(("upperarm", "lowerarm", "hand"))]
    v["sleeve"] = v["weights"][:, arms].sum(axis=1)
    armhole = np.hypot(abs(x) - block.width, y - block.shoulder + 0.098)
    ease = 5 + 1000 * (min(cut.ease, 0.014) - 0.005) * fade(0.045, 0.125, armhole)
    ease = 4 + (ease - 4) * fade(5, 80, v["neck"]) + sleeve(piece, block.model, cut)
    if not cut.sleeve:
        ease = 4 + (ease - 4) * fade(5, 70, v["arm"])
    outward = relax(v["normal"], piece.faces, 5)
    outward[:, 0] *= fade(0, 0.045, abs(x))
    outer = piece.points + 0.001 * np.asarray(ease)[..., None] * outward
    pull = fall(piece, cut, hull, outer)
    hang(outer, piece, cut)
    loose = (pull > 0.2) | (v["neck"] > 25) & (v["arm"] > 24)
    if cut.cuff in ("kimono", "bell", "flutter"):
        wide = (v["arm"] > 24) & (v["sleeve"] > 0.6)
        outer = relax(outer, piece.faces, 14, np.flatnonzero(wide))
    calm(piece, block, np.flatnonzero(loose))
    v["outer"] = outer
    v["clothNormal"] = normals(outer, piece.faces)

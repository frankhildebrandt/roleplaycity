"""French ribs follow the arm grain, with shallow compression folds around the elbow."""

import numpy as np

from bottoms.insets import split
from complexion import fade
from dresses.shell import unit
from tops.tailor import cuff


def grain(points, joints):
    """Measure the torso and both sleeve segments in metres, mirrored at the hidden seams."""
    right = points.copy()
    right[:, 0] = abs(right[:, 0])
    x, y, z = right.T
    result = np.column_stack((0.13 * np.arctan2(points[:, 0], abs(z + 0.035)), -y))
    arm = [joints[bone + "_r"] for bone in ("upperarm", "lowerarm", "hand")]
    for index, (a, b) in enumerate(zip(arm, arm[1:])):
        axis = unit(b - a)
        across = unit(np.cross(axis, [0, 0, 1]))
        along = (right - a) @ axis
        radial = right - a - along[:, None] * axis
        radius = np.maximum(0.001, np.linalg.norm(radial, axis=1))
        arc = np.arcsin(np.clip(radial @ across / radius, -1, 1))
        height = along + np.linalg.norm(a - arm[0]) - arm[0][1]
        layer = np.column_stack((np.copysign(0.188 - 0.055 * arc, points[:, 0]), height))
        weight = fade(0.170, 0.248, x)
        if index:
            weight *= fade(-0.049, 0.042, along)
        result += weight[:, None] * (layer - result)
    return result


def knit(piece, joints):
    """Allow the free cuff to open softly below a gathered forearm."""
    v = piece.values
    x, y = abs(v["x"]), v["y"]
    wrist = v["free"]
    reach = fade(188, 258, x)
    elbow = cuff(piece.points, joints, 1)
    creases = np.exp(-(elbow / 67)**2) * np.sin(0.102 * elbow + 0.018 * x)
    cuff_roll = 8 * fade(77, 32, wrist) + 2.2 * np.exp(-((wrist - 57) / 12)**2)
    folds = 0.003 * np.sin(0.095 * y + 0.028 * x) * fade(55, 119, x) * fade(187, 142, x)
    folds *= fade(-86, -183, y) * fade(6, 43, v["hem"])
    v["outer"] += (0.001 * reach * (2.5 * creases + cuff_roll) + folds)[:, None] * v["normal"]


def racing(piece, joints, cut):
    """Shape eight raised rib lines on each detached sleeve and tension the sides of the bandeau."""
    v = piece.values
    upper = -cuff(piece.points, joints, 0.41)
    hand = cuff(piece.points, joints, cut.sleeve)
    arm = [i for i, name in enumerate(joints) if name.startswith(("upperarm", "lowerarm", "hand"))]
    v["sleeves"] = edge = np.minimum.reduce((upper, hand, (v["weights"][:, arm].sum(axis=1) - 0.34) * 1000))
    elbow = cuff(piece.points, joints, 1)
    ripple = np.sin(0.11 * elbow + 0.012 * abs(v["x"])) * np.exp(-(elbow / 50)**2)
    ridge = (1 + np.cos((edge - 4) * 2 * np.pi / 11)) * fade(49, 37, edge)
    side = fade(50, 124, abs(v["x"])) * fade(200, 154, abs(v["x"]))
    pull = np.sin(v["y"] * 0.136 + abs(v["x"]) * 0.034) * fade(0, 24, v["band"])
    lift = np.where(edge > 0, 0.0016 * ridge + 0.0024 * ripple, 0.0022 * side * pull)
    v["outer"] += lift[:, None] * v["normal"]


def tension(piece):
    """Draw two soft wrinkles out of each side seam without cutting across the sleeves."""
    v = piece.values
    for height in (149, 206):
        v["pull"] = v["y"] + height + 0.14 * abs(v["x"])
        for offset in (-9, 0, 9):
            split(piece, np.maximum(v["pull"] - offset, v["sleeves"] + 8))
        pull = np.exp(-(v["pull"] / 7)**2) * fade(18, 102, abs(v["x"]))
        lift = 0.0035 * pull * fade(0, 18, v["band"])
        v["outer"] += lift[:, None] * v["normal"]

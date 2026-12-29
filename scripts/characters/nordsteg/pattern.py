"""Shape the front and back before fitting the two lips of each turned hem."""

import numpy as np

from coats.baltic_parts.panels import reshape
from complexion import fade
from source import BONES
from underwear.weights import blend


def tailor(piece, cut, *, panels, block):
    """Grade the free front towards each chest and keep long panels on their own thigh."""
    body = block.model.gender
    v = piece.values
    x, _, z = v["outer"].T
    edge = fade(0.154, 0.079, abs(x)) * fade(-0.066, -0.116, z)
    chest = fade(-9, 69, v["y"]) * fade(387, 290, v["y"])
    inset = edge * chest * (0.0040 if body == "male" else 0.0025)
    reshape(piece, inset[:, None] * [0, 0, 1])
    lumbar = v["back"] * fade(0.134, 0.025, abs(x)) * np.exp(-((v["y"] - 339) / 78)**2)
    reshape(piece, lumbar[:, None] * [0, 0, 0.005])
    if cut.drop < 0:
        back = fade(0.155, 0.112, abs(x)) * v["back"]
        room = back * fade(15, -73, cut.drop) * np.exp(-((v["hem"] - 54) / 76)**2)
        reshape(piece, room[:, None] * [0, 0, 0.003 if body == "male" else 0.011])
    if cut.drop > 0:
        skirt(piece, cut, 248 if body == "male" else 200)
    panels(piece, cut)
    if cut.drop > 0:
        stride(piece, block.hip)


def skirt(piece, cut, lap):
    """Keep the belt close and curve long quarters back before they reach the seated wrists."""
    v = piece.values
    x, _, z = v["outer"].T
    drop = cut.drop - v["hem"]
    front = fade(-0.02, -0.13, z)
    centre = fade(0.171, 0.081, abs(x)) * fade(0, 55, v["gap"])
    waist = fade(-140, -38, drop) * fade(88, 0, drop)
    room = fade(-10, 106, drop) * fade(0.084, 0.162, abs(x))
    dx = 0.013 * np.sign(x) * room
    swing = np.clip(drop / 238, 0, 1) * fade(123, 15, v["gap"]) * front
    dx += 0.038 * np.sign(x) * swing
    dz = 0.011 * waist * centre * front - 0.013 * room * fade(0.007, -0.096, z)
    dy = np.zeros_like(dx)
    if cut.drop > lap:
        dy = 0.001 * (cut.drop - lap) * fade(80, cut.drop, drop) * fade(-0.015, -0.105, z)
    reshape(piece, np.column_stack((dx, dy, dz)))


def stride(piece, hip):
    """Keep curved quarters at the pelvis until their finished hem reaches the moving leg."""
    v = piece.values
    x, y, z = v["outer"].T
    drop = (hip - y) * 1000
    support = fade(0.022, -0.090, z) * fade(0.30, 0.06, v["arm"]) * fade(-148, -65, drop)
    leg = fade(-90, 64, drop)
    blend(v["weights"], BONES, support, pelvis=1 - leg, thigh_l=(x < 0) * leg, thigh_r=(x >= 0) * leg)


def gather(piece, cut, waist, wrist):
    """Pool fabric just above the rib, tapering to zero at the front fastening."""
    v = piece.values
    arm = fade(0.14, 0.79, v["arm"])
    puff = arm * wrist * np.exp(-((v["wrist"] - cut.cuff - 38) / 47)**2)
    hem = waist * np.exp(-((v["hem"] - cut.hem - 37) / 48)**2)
    wrinkle = 1 + 0.29 * np.cos(v["x"] * 0.084 + v["hem"] * 0.008)
    swell = puff + (1 - arm) * hem * wrinkle * fade(17, 69, v["gap"])
    reshape(piece, 0.001 * swell[:, None] * v["clothNormal"])


def bevel(piece, offset):
    """Offset only the opening lips, allowing a diagonal zip to return to centre at the waist."""
    v = piece.values
    travel = np.interp(v["y"], *np.array(offset).T) * fade(111, 6, v["gap"]) * (1 - v["back"])
    reshape(piece, travel[:, None] * [0.001, 0, 0])


def fold_line(piece, line, width, rise):
    """Press a fine ridge into the cloth on the upper side of a yoke seam."""
    v = piece.values
    v["fold"] = line
    piece.seam(line, width)
    strength = fade(-54, -9, v["fold"]) * fade(7, -5, v["fold"])
    strength *= fade(24, 94, np.hypot(abs(v["x"]) - 175, v["y"] - 95))
    reshape(piece, 0.001 * rise * strength[:, None] * v["clothNormal"])

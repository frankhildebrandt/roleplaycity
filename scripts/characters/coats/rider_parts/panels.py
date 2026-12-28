"""Re-cut bound edges and continue the racing stripes around the moving sleeves."""

import numpy as np

from complexion import fade
from gltf import normals
from underwear.panels import BAND, BUTTON, LEGS, STITCH


def trim(piece, edge, amount, width):
    """Cut through both the original binding and the cloth, then turn the new edge."""
    v = piece.values
    v[edge] -= amount
    piece.cut(v[edge], LEGS, BAND)
    piece.cut(v[edge], LEGS)
    piece.binding(v[edge], width, BAND)


def hem(piece, cut, rise):
    trim(piece, "hem", rise * fade(0.35, 0.06, piece.values["arm"]), cut.hem)


def stripes(piece, *bands, side=None):
    """Measure from the shoulder joint and exclude the torso behind the armpit."""
    v = piece.values
    for level, width, role in bands:
        along = v["along"] * v["arm"]
        if side:
            along *= side * np.sign(v["x"])
        piece.seam(along - level, width, role)


def hairpin(piece, cut):
    piece.seam(piece.values["gap"] - 19, 6, BUTTON)
    stripes(piece, (94, 14, BAND), (118, 10, STITCH), (142, 14, BAND))
    piece.seam(piece.values["wrist"] - cut.cuff - 14, 6, STITCH)


def taillight(piece, cut):
    x, _, z = piece.values["outer"].T * 1000
    hem(piece, cut, 47 - 0.18 * z + 0.13 * x)
    stripes(piece, (122, 38, BAND))


def dock(piece, cut):
    x, _, z = piece.values["outer"].T * 1000
    hem(piece, cut, 36 - 32 * fade(123, 51, abs(x)) * fade(0, -85, z))


def rotunda(piece, cut):
    """Open out the short sleeves into two fluted cuffs."""
    v = piece.values
    piece.seam(v["wrist"] - cut.cuff - 12, 6, STITCH)
    flare = fade(110, 0, v["wrist"]) * fade(0.30, 0.8, v["arm"])
    radius = 0.012 + 0.004 * np.cos(112 * v["outer"][:, 2])
    v["outer"] += (radius * flare)[:, None] * v["clothNormal"]
    v["clothNormal"] = normals(v["outer"], piece.faces)


def flank(piece, cut):
    piece.seam(piece.values["gap"] - 19, 6, BUTTON)
    stripes(piece, (124, 43, BAND), (158, 10, BUTTON), side=-1)


def bass(piece, cut):
    stripes(piece, (97, 27, BAND), (126, 9, STITCH))
    piece.seam(piece.values["hem"] - cut.hem - 10, 5, STITCH)


def crescent(piece, cut):
    x, _, z = piece.values["outer"].T * 1000
    hem(piece, cut, 47 - 25 * fade(148, 48, abs(x)) - 0.14 * z)
    stripes(piece, (134, 12, BUTTON))


def wake(piece, cut):
    x, _, z = piece.values["outer"].T * 1000
    vent = 68 * fade(59, 0, abs(x)) * fade(0, 68, z)
    hem(piece, cut, vent + 62 * fade(0, -120, z))


def blade(piece, cut):
    v = piece.values
    hem(piece, cut, 61 + 0.32 * v["outer"][:, 0] * 1000)
    bias = np.interp(v["y"], [0, 90, 205, 275], [0, 22, 12, 0])
    trim(piece, "gap", bias * (v["x"] > 0) * (1 - v["back"]), 15)
    piece.cut(np.maximum(114 - v["x"] + 0.68 * v["y"], v["along"] - 88), BAND)

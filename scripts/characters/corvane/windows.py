"""Local refinement for cutouts in the garment block."""

import numpy as np

from underwear.panels import BAND, CLOTH, SKIN


def refine_front(piece, x_max, y_low, y_high, step):
    """Split coarse front torso triangles before cutting tight windows or ladder slits."""
    v, patch = piece.values, -4
    box = np.maximum.reduce((abs(v["x"]) - x_max, y_low - v["y"], v["y"] - y_high)) + 300 * v["back"]
    piece.cut(box, patch)
    for offset in np.arange(-x_max, x_max + 1, step):
        piece.cut(piece.values["x"] - offset, patch, patch)
    for offset in np.arange(y_low, y_high + 1, step):
        piece.cut(piece.values["y"] - offset, patch, patch)
    piece.material[piece.material == patch] = CLOTH


def window(piece, distance, width):
    """Cut through the front only and bind the exposed edge."""
    v = piece.values
    v["window"] = distance + 350 * v["back"]
    piece.cut(v["window"], SKIN)
    piece.binding(v["window"], width, BAND)


def ladder(piece, distance, levels, width, binding):
    """Leave horizontal bands across an opening while protecting the surrounding cloth."""
    aside = -5
    v = piece.values
    v["slit"] = distance + 350 * v["back"]
    piece.cut(-v["slit"], aside)
    for level in levels:
        piece.seam(v["y"] - level, width, BAND)
    piece.material[piece.material == CLOTH] = SKIN
    piece.material[piece.material == aside] = CLOTH
    piece.binding(v["slit"], binding, BAND)

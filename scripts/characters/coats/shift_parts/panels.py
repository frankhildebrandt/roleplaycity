"""Stitch the yokes and narrow piping directly into each open pattern."""

import numpy as np

from complexion import fade
from needlework import FACING, SEQUIN
from underwear.panels import BAND, BUTTON, STITCH

from ..baltic_parts.panels import hemline, lap, reshape


def zip_track(piece):
    """Fit narrow matching teeth along both edges of an open zip."""
    piece.cut(piece.values["gap"] - 2.8, BUTTON, BAND)


def quay(piece, cut):
    """Seal the yoke with a reflective strip and ease the long skirt over the knees."""
    v = piece.values
    lap(piece, cut)
    zip_track(piece)
    v["shield"] = v["y"] + 0.10 * abs(v["x"]) - 148
    piece.cut(v["shield"], BAND)
    piece.seam(v["shield"] - 14, 8)
    piece.seam(v["wrist"] - 69, 10, BAND)
    hemline(piece, 21 * v["back"] - 20 * (1 - v["back"]))


def static(piece, cut):
    """Slant the waist belt under the two different lapels."""
    v = piece.values
    piece.seam(v["hem"] - cut.hem - 6, 2)
    piece.seam(v["wrist"] - 14, 2)
    hemline(piece, -0.16 * v["x"] * (1 - v["back"]))


def heirloom(piece, cut):
    """Turn up two uneven cuffs and let one side hang slightly lower."""
    lap(piece, cut)
    v = piece.values
    piece.seam(v["wrist"] - 57 - 0.011 * v["x"], 3)
    piece.seam(v["y"] + (1 - v["back"]) * 200 - 72, 2)
    hemline(piece, -0.056 * v["x"] + 5 * np.cos(v["x"] * 0.056))


def detour(piece, cut):
    """Gather a loose nylon shell into the ribbing and carry diagonal piping into the sleeves."""
    v = piece.values
    zip_track(piece)
    arm = fade(0.13, 0.81, v["arm"])
    v["bias"] = (1 - arm) * (v["y"] + 0.49 * abs(v["x"])) + arm * (v["along"] + 108)
    piece.cut(v["bias"] - 158, BAND)
    piece.seam(v["bias"] - 179, 6)
    piece.seam(v["bias"] - 211, 15, BAND)
    sleeve = fade(0.1, 0.8, v["arm"])
    waist = (1 - sleeve) * np.exp(-((v["hem"] - 81) / 43)**2) * fade(18, 68, v["gap"])
    puff = sleeve * np.exp(-((v["wrist"] - 88) / 43)**2)
    reshape(piece, (0.008 * waist + 0.012 * puff)[:, None] * v["clothNormal"])


def crows(piece, cut):
    """Curve the raglan insert around the armpit and stripe the knitted cuffs."""
    v = piece.values
    piece.cut(98 + 0.46 * v["y"] - abs(v["x"]) - v["arm"] * 144, BAND)
    for edge, width in (("wrist", cut.cuff), ("hem", cut.hem)):
        for distance in (12, 24):
            piece.cut(abs(v[edge] - distance) - 2.4, STITCH, BAND)
        piece.seam(v[edge] - width - 5, 2)


def house(piece, cut):
    """Give the fitted front rounded quarters and split the centre back above the seat."""
    lap(piece, cut)
    v = piece.values
    piece.cut(v["gap"] - 16, FACING, BAND)
    piece.cut(v["wrist"] - 12, FACING, BAND)
    piece.seam(v["wrist"] - 20, 2)
    x = abs(v["outer"][:, 0]) * 1000
    hemline(piece, -44 * fade(105, 46, x) * (1 - v["back"]) - 40 * fade(54, 0, x) * v["back"])


def encore(piece, cut):
    """Curve the front into two tapered points beneath the hook."""
    v = piece.values
    piece.seam(v["wrist"] - 27, 2)
    piece.seam(v["wrist"] - 36, 3, SEQUIN)
    hemline(piece, 39 * fade(150, 60, abs(v["x"])) * (1 - v["back"]) - 21 * v["back"])

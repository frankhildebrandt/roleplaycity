"""Shape the turned edges and cut colour blocks into the continuous jacket mesh."""

import numpy as np

from complexion import fade
from gltf import normals
from underwear.panels import BAND, BUTTON, STITCH


def hem(piece, drop):
    """Carry the sewn waistband with the new hem, leaving the sleeve ends in place."""
    v = piece.values
    body = fade(0.35, 0.05, v["arm"])
    shift = 0.001 * drop * body * fade(170, 45, v["hem"])
    v["outer"][:, 1] -= shift
    changed = shift != 0
    v["clothNormal"][changed] = normals(v["outer"], piece.faces)[changed]


def turnback(piece, cut):
    """Roll the fabric out over the fold and finish it with a narrow topstitch."""
    v = piece.values
    roll = fade(cut.cuff + 32, cut.cuff - 11, v["wrist"])
    v["outer"] += 0.005 * roll[:, None] * v["clothNormal"]
    piece.seam(v["wrist"] - cut.cuff - 8, 4)


def track(piece, cut):
    """Sweep a broad arc from the centre zip across both upper arms."""
    v = piece.values
    v["arc"] = v["y"] - np.interp(abs(v["x"]), [0, 98, 182, 306], [165, 104, 35, 109])
    piece.seam(v["arc"], 36, BAND)
    piece.seam(v["arc"] - 30, 6)
    piece.seam(v["gap"] - 19, 5, BUTTON)


def college(piece, cut):
    """Leave a narrow strip of the body colour between each raglan sleeve and its ribbing."""
    v = piece.values
    piece.cut(np.maximum(114 + 0.56 * v["y"] - abs(v["x"]), cut.cuff + 24 - v["wrist"]), BAND)
    piece.seam(v["wrist"] - cut.cuff - 12, 6, BAND)
    piece.seam(v["hem"] - cut.hem - 12, 7, BAND)


def deck(piece, cut):
    v = piece.values
    hem(piece, 31 * (1 - v["back"]) * fade(140, 62, abs(v["x"])))
    piece.seam(v["hem"] - cut.hem - 9, 5)
    piece.seam(v["wrist"] - cut.cuff - 12, 9, BAND)


def denim(piece, cut):
    v = piece.values
    turnback(piece, cut)
    piece.seam(v["y"] - 102 + 0.42 * abs(v["x"]), 6)
    piece.seam(v["hem"] - cut.hem - 8, 4)


def shift(piece, cut):
    v = piece.values
    hem(piece, 25 * v["back"] - 47 * fade(75, 156, abs(v["x"])))
    turnback(piece, cut)
    piece.seam(np.maximum(v["y"] - 89, 180 - abs(v["x"])), 12, BAND)


def transfer(piece, cut):
    v = piece.values
    piece.seam(v["gap"] - 19, 5, BUTTON)
    piece.cut(v["y"] - 76 + 0.31 * v["x"], BAND)
    piece.seam(v["wrist"] - cut.cuff - 19, 8)


def sprint(piece, cut):
    v = piece.values
    hem(piece, 22 * v["back"] - 28 * (1 - v["back"]) * fade(149, 83, abs(v["x"])))
    piece.cut(v["y"] - 132 + 0.54 * abs(v["x"]), BAND)
    piece.seam(v["wrist"] - cut.cuff - 28, 27, BAND)


def coach(piece, cut):
    v = piece.values
    piece.seam(v["hem"] - cut.hem - 13, 6)
    v["biceps"] = v["along"] - 450 * (1 - v["arm"])
    piece.seam(v["biceps"] - 132, 38, BAND)
    piece.seam(v["biceps"] - 172, 9, BAND)


def cardigan(piece, cut):
    v = piece.values
    hem(piece, -38 * (1 - v["back"]) * fade(127, 62, abs(v["x"])))
    piece.binding(v["gap"], 36, BAND)
    for level in (91, 128):
        piece.seam(v["wrist"] - level, 18, BAND)


def ball(piece, cut):
    v = piece.values
    hem(piece, 23 * v["back"] - 60 * fade(60, 159, abs(v["x"])))
    piece.seam(v["gap"] - 23, 5, BAND)
    piece.seam(126 + 0.54 * v["y"] - abs(v["x"]), 12, BAND)
    piece.seam(v["wrist"] - cut.cuff - 19, 12, BAND)


def cycle(piece, cut):
    v = piece.values
    hem(piece, 60 * v["back"] * fade(172, 70, abs(v["x"])) - 31 * (1 - v["back"]))
    piece.seam(v["gap"] - 19, 5, BUTTON)
    piece.seam(v["y"] - 122 - 0.21 * v["x"], 23, BAND)
    piece.seam(v["wrist"] - cut.cuff - 20, 10, BUTTON)


def crop(piece, cut):
    v = piece.values
    hem(piece, 0.22 * v["x"])
    turnback(piece, cut)
    piece.seam(v["y"] - 57 - 0.22 * v["x"], 7)


def skate(piece, cut):
    v = piece.values
    piece.seam(v["gap"] - 19, 5, BUTTON)
    yoke = v["y"] - 85 - 0.53 * abs(v["x"])
    sleeve = 250 * (0.53 - v["arm"])
    piece.cut(np.maximum(np.minimum(yoke, sleeve), cut.cuff + 32 - v["wrist"]), BAND)

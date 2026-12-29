"""Bind raw edges and cut contrast panels into the actual outer shell."""

import numpy as np

from complexion import fade
from underwear.panels import BAND, BUTTON, CLOTH, LACE, STITCH


def quilt(piece):
    """Turn horizontal channels around each arm and taper the padding before the zip and cuffs."""
    v = piece.values
    sleeve = fade(0.1, 0.8, v["arm"])
    v["channel"] = v["y"] + sleeve * (v["along"] - v["y"])
    first, pitch = 101, 86
    for level in range(first, 450, pitch):
        piece.seam(v["channel"] - level, 5, STITCH)
    along = v["channel"]
    loft = fade(44, 87, along) * fade(475, 433, along)
    loft *= fade(16, 68, v["gap"]) * fade(49, 98, v["wrist"])
    loft *= -np.cos((along - first) * (2 * np.pi / pitch))
    v["outer"] += 0.007 * loft[:, None] * v["clothNormal"]


def bindings(piece, cut):
    """Keep long facings, cuffs and hem bands on the same welded surface as the print."""
    v, style = piece.values, cut.style
    if style == "watch":
        piece.cut(np.maximum(abs(v["outer"][:, 0]) * 1000 - 129, v["y"] - 8), BAND)
        piece.cut(abs(v["outer"][:, 0]) * 1000 - 93, CLOTH, BAND)
    width = {"knit": 38, "kimono": 32, "parka": 28, "watch": 21, "tux": 8, "hussar": 9,
             "glass": 26, "raven": 9, "felt": 26, "puffer": 22, "flight": 25}.get(style, 15)
    welt = style in ("racer", "tux", "zip", "fleece", "compass", "storm", "trucker", "puffer")
    piece.binding(v["gap"], width, STITCH if welt else BAND)
    piece.binding(v["neck"], 11, BAND)
    piece.binding(v["wrist"], cut.cuff, LACE if style == "wings" else BAND)
    piece.binding(v["hem"], cut.hem, LACE if style == "wings" else BAND)
    if style in ("racer", "zip", "fleece", "diagonal"):
        piece.seam(v["gap"] - width - 4, 5, BUTTON)
    if style in ("denim", "short", "knit", "kimono", "hussar", "sailor"):
        piece.seam(v["wrist"] - cut.cuff - 10, 6, STITCH)
    if style in ("denim", "kimono", "sailor", "rally"):
        piece.seam(v["hem"] - cut.hem - 10, 6, STITCH)


def panels(piece, style, shoulder):
    """Carry the yokes, sleeve stripes and padded segments through the side seams."""
    v = piece.values
    if style == "denim":
        piece.seam(v["y"] + 0.14 * abs(v["x"]) - 99, 6)
        piece.seam(abs(v["x"]) - 118 + 0.048 * v["y"], 4)
    if style == "racer":
        for level in (65, 87, 109, 131):
            piece.seam(np.maximum(v["along"] - level, 207 - abs(v["x"])), 6, STITCH)
    if style == "parka":
        piece.seam(v["y"] - 311, 23, STITCH)
    if style == "rally":
        for level, width in ((151, 44), (192, 11)):
            piece.seam(v["y"] - 0.34 * v["x"] - level, width, BAND)
        piece.seam(v["wrist"] - 97, 25, BAND)
    if style == "fleece":
        piece.cut(v["y"] - 137 + 0.35 * abs(v["x"]), BAND)
        piece.seam(v["y"] - 147 + 0.35 * abs(v["x"]), 6)
    if style == "sailor":
        piece.seam(v["wrist"] - 47, 7, BAND)
        x, y, z = v["outer"].T * 1000
        piece.cut(np.maximum.reduce((abs(x) - 137, 1000 * shoulder - y - 164, -z - 31)), BAND)
    if style == "diagonal":
        piece.cut(v["y"] - 137 - 0.55 * v["x"], BAND)
        piece.seam(v["y"] - 156 - 0.55 * v["x"], 10, STITCH)
        piece.seam(v["wrist"] - 90, 14, STITCH)
    if style == "watch":
        for level in range(55, 390, 58):
            piece.seam(v["y"] - level, 5, STITCH)
    if style == "visor":
        piece.cut(v["y"] - 113 - 0.41 * v["x"], BAND)
    if style == "puffer":
        quilt(piece)
    if style == "trucker":
        piece.seam(v["y"] - 156 + 0.43 * abs(v["x"]), 8)

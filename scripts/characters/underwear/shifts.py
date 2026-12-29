"""Cut three opaque base layers for the dock, rehearsal room and club."""

import numpy as np

from underwear import bras, briefs
from underwear.panels import BAND, CLOTH, STITCH


TOPS = {
    24: bras.Cut("henley", 44, 37, 78, 70, 292, 8, 4),
    25: bras.Cut("square", 72, 81, 98, 36, 216, 10, 5),
    26: bras.Cut("pulse", 14, 17, 79, 49, 255, 7, 4),
}
BOTTOMS = {
    19: briefs.Cut("thermal", 105, -542, -549, 13, 9),
    20: briefs.Cut("rib", 119, -133, -196, 11, 6, 3),
    21: briefs.Cut("relay", 72, -247, -300, 10, 4),
}

# Keep fabric roles 0–8 available for the common trims and outerwear.
WAFFLE, DARN, STRIPE, PIPING, INSERT = range(9, 14)


def patch(piece, x, y, width, height):
    """Turn a slanted repair panel into the garment and surround it with contrasting stitches."""
    v = piece.values
    repair = np.maximum(abs(x + 0.13 * y) - width, abs(y - 0.13 * x) - height)
    v["repair"] = np.maximum(repair, 150 * v["back"] - 30)
    piece.seam(v["repair"], 3, STITCH)
    piece.cut(v["repair"], DARN)


def thermal(piece, block, shirt):
    """Set a three-button placket above a darn and put the larger patch over just one knee."""
    v = piece.values
    if shirt:
        piece.cut(np.maximum.reduce((abs(v["x"]) - 11, -v["y"] - 160, 100 * v["back"] - 25)), BAND)
        patch(piece, v["x"] + 75, v["y"] + 219, 40, 35)
    else:
        knee = block.model.joints["calf_r"]
        piece.seam(v["hem"] - 17, 3)
        patch(piece, 1000 * (piece.points[:, 0] - knee[0]), 1000 * (piece.points[:, 1] - knee[1]), 53, 62)
    piece.material[piece.material == CLOTH] = WAFFLE


def knit(piece, shirt):
    """Break the broad knit stripes at a diagonal shoulder yoke or two plain hip panels."""
    v = piece.values
    if shirt:
        v["join"] = -v["y"] - 87 - 0.26 * v["x"]
    else:
        v["join"] = 107 - 0.28 * v["y"] - v["x"]
    piece.seam(v["join"], 4, BAND)
    piece.cut(v["join"], INSERT)
    piece.material[piece.material == CLOTH] = STRIPE


def pulse(piece, shirt):
    """Follow a chevron through the racerback or two swept panels down the outer thigh."""
    v = piece.values
    if shirt:
        v["track"] = v["y"] + 157 - 0.51 * abs(v["x"] + 24)
    else:
        v["track"] = 119 - v["x"] - 0.28 * v["y"] - 58 * np.exp(-((v["y"] + 183) / 83)**2)
    piece.seam(v["track"] - 11, 3, PIPING)
    piece.seam(v["track"], 6, PIPING)
    piece.cut(v["track"], INSERT)


def detail(piece, block, cut):
    """Cut the finish before exporting skin so every new boundary retains matching weights."""
    shirt = isinstance(cut, bras.Cut)
    if cut.style in ("henley", "thermal"):
        thermal(piece, block, shirt)
    elif cut.style in ("square", "rib"):
        knit(piece, shirt)
    else:
        pulse(piece, shirt)

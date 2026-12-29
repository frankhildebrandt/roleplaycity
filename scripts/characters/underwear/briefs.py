"""Draft the waistband, paired leg openings and seat on the fitted tights helper."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from underwear.panels import BAND, LACE, LEGS, SKIN, STITCH


class Cut(NamedTuple):
    style: str
    rise: int
    outside: int
    inside: int
    band: int
    binding: int
    ease: int = 0


CUTS = {
    2: Cut("boxer", 74, -208, -213, 30, 11, 3),
    3: Cut("shorts", 65, -245, -268, 25, 16, 15),
    4: Cut("hipster", 47, -67, -146, 15, 8),
    5: Cut("classic", 66, -28, -133, 18, 8),
    6: Cut("high", 94, 43, -126, 16, 9),
    7: Cut("waist", 120, -19, -136, 33, 6),
    8: Cut("overlay", 78, -18, -132, 18, 7),
    9: Cut("cycle", 95, -338, -339, 40, 30),
    10: Cut("lace", 69, -40, -135, 23, 24),
    11: Cut("retro", 115, -143, -170, 24, 13, 5),
    12: Cut("chevron", 89, 0, -126, 26, 7),
    13: Cut("track", 85, -167, -235, 32, 12, 12),
    14: Cut("tanga", 78, 47, -134, 13, 6),
    15: Cut("string", 87, 73, -136, 12, 4),
    16: Cut("brazilian", 53, -7, -134, 9, 18),
    17: Cut("double", 104, 7, -131, 15, 6),
    18: Cut("panty", 124, -102, -159, 39, 21),
}


WINGS = {"tanga": (34, 145, 137), "string": (52, 127, 97), "brazilian": (12, 165, 146)}


def straps(piece, cut):
    """Keep the back bridge and the two side windows above the opaque central panel."""
    v = piece.values
    if cut.style == "double":
        lower = cut.band + 21
        piece.seam(v["rise"] - lower - cut.band / 2, cut.band, BAND)
        piece.cut(np.maximum(78 - v["x"], v["rise"] - lower), SKIN)
    elif cut.style == "string":
        seat = 23 + 0.007 * (v["x"] - 27)**2
        v["bridge"] = np.maximum(9 - v["x"], seat - v["y"] + 170 * (1 - v["back"]))
        piece.cut(v["bridge"], SKIN)
        piece.binding(v["bridge"], cut.binding, BAND)


def tailor(piece, block, cut):
    """Raise the leg opening at the hip while retaining the full central panel in every style."""
    px, py, pz = piece.points.T
    x = abs(px) * 1000
    y = (py - block.hip) * 1000
    back = fade(-0.080, 0.008, pz)
    rise = cut.rise - 7 * (1 - back) * np.exp(-(x / 87)**2)
    if cut.style == "chevron":
        rise = cut.rise - (54 - back * 28) * np.maximum(1 - x / 151, 0)
    if cut.style == "double":
        rise = cut.rise - (31 - 17 * back) * fade(140, 0, x)
    if cut.style == "lace":
        rise += 6 * np.cos(0.048 * x)
    if cut.style in WINGS:
        dip, front, rear = WINGS[cut.style]
        rise = cut.rise - dip * (1 - 0.62 * back) * fade(front, 0, x)
        blend = (1 - back) * fade(35, front, x) + back * fade(46, rear, x)
    elif cut.style == "track":
        blend = fade(102, 194, x)**1.8
    elif cut.inside < -150:
        blend = fade(24, 194, x)
    else:
        side = fade(22, 166, x)
        blend = side + back * (side**2.5 - side)
    opening = cut.inside + blend * (cut.outside - cut.inside)
    if cut.style in ("cycle", "thermal"):
        opening *= (block.hip - block.model.joints["calf_r"][1]) / 0.440
    piece.values.update(x=x, y=y, back=back, hem=y - opening, rise=rise - y)
    v = piece.values
    piece.cut(v["rise"], SKIN)
    piece.cut(v["hem"], LEGS)
    band = LACE if cut.style == "lace" else BAND
    binding = STITCH if cut.style in ("boxer", "classic", "waist", "overlay", "chevron") else band
    if cut.style in ("brazilian", "panty"):
        binding = LACE
    piece.binding(v["rise"], cut.band, band)
    piece.binding(v["hem"], cut.binding, binding)
    straps(piece, cut)
    details(piece, cut)


def details(piece, cut):
    """Cut the applied V ribbons over a complete slip, the plackets and the sports piping."""
    v = piece.values
    x, y, rear = v["x"], v["y"], v["back"]
    if cut.style == "overlay":
        branch = np.maximum(0, y + 90) * (0.73 - 0.21 * rear)
        piece.seam(x - 9 - branch, 17, BAND)
    elif cut.style in ("boxer", "retro"):
        piece.seam(x - 55 - 0.13 * y + 80 * rear, 4)
        piece.cut(v["x"] - 12 + 45 * v["back"] + np.maximum(0, -67 - v["y"]), BAND)
    elif cut.style in ("shorts", "cycle", "track"):
        inset = np.interp(y, [-350, -205, -120, 0, 100], [158, 163, 159, 141, 120])
        piece.cut(inset - x, BAND)
        piece.seam(v["hem"] - cut.binding - 7, 4)
    elif cut.style in ("waist", "high", "hipster"):
        piece.seam(x - 83 - y * 0.18, 4, BAND)
    elif cut.style == "panty":
        piece.seam(x - 83 - 0.0015 * (y + 23)**2, 6, BAND)
    elif cut.style in ("tanga", "string"):
        piece.cut(111 - x, BAND)
    if cut.style in ("boxer", "classic", "cycle", "chevron", "waist"):
        piece.seam(v["rise"] - cut.band - 5)

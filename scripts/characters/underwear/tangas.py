"""Draft the front, back and elastic for briefs 22–32 on the adult fitting block."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from underwear.panels import BAND, CLOTH, LACE, LEGS, SKIN, STITCH


class Cut(NamedTuple):
    """Waist heights, elastic width and panel half-widths in millimetres from the pelvis."""

    style: str
    hip: int
    front: int
    back: int
    band: int
    bib: tuple[int, int, int]
    seat: tuple[int, int, int, int]


# Half-widths at -65, 0 and 90 mm in front and -65, 0, 45 and 100 mm behind.
CUTS = {
    22: Cut("low", 65, 46, 58, 18, (55, 87, 141), (19, 58, 100, 138)),
    23: Cut("vee", 112, 42, 63, 13, (50, 72, 114), (14, 37, 61, 102)),
    24: Cut("petal", 87, 70, 78, 35, (58, 91, 150), (22, 72, 109, 145)),
    25: Cut("fan", 99, 61, 67, 9, (49, 81, 125), (13, 47, 86, 126)),
    26: Cut("tee", 63, 44, 61, 9, (49, 74, 125), (6, 6, 6, 6)),
    27: Cut("fork", 113, 52, 31, 10, (51, 65, 103), (7, 7, 21, 21)),
    28: Cut("yoke", 96, 80, 94, 24, (57, 78, 118), (5, 5, 21, 82)),
    29: Cut("twin", 82, 36, 74, 7, (49, 88, 140), (6, 6, 6, 6)),
    30: Cut("shell", 54, 40, 51, 8, (77, 152, 194), (112, 172, 190, 195)),
    31: Cut("wrap", 95, 56, 83, 12, (68, 108, 180), (87, 144, 167, 182)),
    32: Cut("piped", 123, 108, 116, 21, (55, 84, 164), (67, 105, 142, 175)),
}


def waist(cut, x, back):
    """Shape the centre front and back independently, joining them at both hips."""
    side = abs(x)
    dip = cut.hip - (cut.front + back * (cut.back - cut.front))
    if cut.style in ("vee", "fork"):
        return cut.hip - dip * np.maximum(1 - side / 138, 0)
    if cut.style == "wrap":
        return cut.hip - dip * np.maximum(1 - abs(x - 39) / 129, 0) - 0.09 * x
    return cut.hip - dip * fade(140, 0, side)


def opening(cut, x, y, back):
    """Taper only the rear panel into a strap, widening again at the enclosed gusset."""
    front = np.interp(y, [-135, -98, -65, 0, 90], [24, 39, *cut.bib])
    seat = np.interp(y, [-125, -103, -65, 0, 45, 100], [13, min(cut.seat[0], 24), *cut.seat])
    if cut.style == "shell":
        front += 5 * np.cos(x / 12)
    if cut.style == "wrap":
        front += 0.11 * x * fade(-95, 0, y)
    return np.minimum(y + 131 - 12 * back, front + back * (seat - front) - abs(x))


def details(piece, cut):
    """Set flat bindings, lace and panel seams into the cloth itself."""
    v, style = piece.values, cut.style
    if style in ("shell", "petal"):
        piece.binding(v["hem"], 21 if style == "shell" else 16, LACE)
    else:
        piece.binding(v["hem"], 2.5 if style in ("tee", "fork", "yoke", "twin") else 4, STITCH)
    if style in ("low", "vee"):
        piece.seam(v["rise"] - cut.band - 5, 2)
    elif style in ("tee", "twin"):
        piece.cut(v["rise"] - 2, STITCH, BAND)
        piece.cut(4 - v["rise"], CLOTH, BAND)
    elif style == "fan":
        piece.seam(v["hem"] - 10, 4, BAND)
    elif style == "fork":
        piece.seam(v["rise"] - 22 + v["back"] * 110, 6, BAND)
    elif style == "yoke":
        piece.seam(v["rise"] - 38 + 0.21 * abs(v["x"]), 3, BAND)
    elif style == "wrap":
        v["fold"] = v["y"] + 0.42 * v["x"] - 31 - 210 * v["back"]
        piece.seam(v["fold"], 15, BAND)
        piece.seam(v["fold"] + 12, 2)
    elif style == "piped":
        v["join"] = abs(v["x"]) - 67 - 0.003 * (v["y"] + 9)**2 - 11 * v["back"]
        piece.seam(v["join"] + 6, 3)
        piece.cut(-v["join"], BAND)


def fit_waist(piece, hip):
    """Keep the shared skin and cloth inside low hems and the pointed front of the gothic bodice."""
    x, y, z = piece.points.T
    height = y - hip
    angle = np.arctan2(x, z + 0.035)
    radial = np.column_stack((np.sin(angle), np.zeros_like(y), np.cos(angle)))
    ease = 0.0035 * fade(0.115, 0.087, height) * fade(0.008, 0.040, height)
    point = 0.013 * fade(0.108, 0.065, height) * fade(0.029, 0.067, height)
    point *= fade(0.110, 0.035, abs(x)) * fade(-0.025, -0.104, z)
    piece.values["backEase"] -= ease[:, None] * radial
    piece.values["underPoint"] = -point[:, None] * radial


def tailor(piece, block, cut):
    """Keep the elastic continuous even where the side is narrower than one source triangle."""
    fit_waist(piece, block.hip)
    v = piece.values
    x, y, z = piece.points.T
    x, y = x * 1000, (y - block.hip) * 1000
    back = fade(-0.080, 0.008, z)
    v.update(x=x, y=y, back=back, rise=waist(cut, x, back) - y)
    piece.cut(v["rise"], SKIN)
    piece.binding(v["rise"], cut.band, LACE if cut.style in ("petal", "yoke") else BAND)
    if cut.style in ("fan", "twin"):
        gap = 8 + 32 * fade(62, 150, abs(v["x"])) if cut.style == "fan" else 25
        piece.seam(v["rise"] - gap, cut.band, BAND)
    v["hem"] = opening(cut, v["x"], v["y"], v["back"])
    piece.cut(v["hem"], LEGS)
    details(piece, cut)

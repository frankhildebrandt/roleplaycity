"""Draft briefs 117–122, whose windows, slanted waist and bones shape the pattern instead of its trim."""

import numpy as np

from complexion import fade
from underwear.panels import BAND, CLOTH, LEGS, SKIN, STITCH
from underwear.tangas import Cut, fit_waist, opening


CUTS = {
    117: Cut("window", 116, 101, 108, 15, (55, 84, 158), (52, 101, 144, 178)),
    118: Cut("slant", 82, 73, 80, 17, (56, 88, 148), (44, 92, 131, 168)),
    119: Cut("triple", 108, 56, 84, 7, (52, 82, 124), (38, 82, 112, 132)),
    120: Cut("cross", 63, 63, 63, 11, (52, 96, 170), (50, 104, 148, 180)),
    121: Cut("drop", 115, 103, 114, 13, (56, 86, 146), (48, 96, 138, 172)),
    122: Cut("bones", 124, 116, 121, 9, (51, 76, 132), (40, 86, 124, 158)),
}


def rounded(*distances, radius=9):
    """Return the smallest distance with a soft transition, so that a binding can follow the corners."""
    return -radius * np.log(sum(np.exp(-distance / radius) for distance in distances))


def refine(piece, y, size, step=7):
    """Split the coarse cloth behind the back into small triangles before cutting a tight curve."""
    v, patch = piece.values, -4
    piece.cut(np.maximum(abs(v["x"]), abs(v["y"] - y)) - size + 300 * (1 - v["back"]), patch)
    for offset in np.arange(-size, size + 1, step):
        for axis, centre in (("x", 0), ("y", y)):
            piece.cut(piece.values[axis] - centre - offset, patch, patch)
    piece.material[piece.material == patch] = CLOTH


def open_window(piece, distance, width):
    """Cut a hole where the distance is negative and bind its edge with a flat elastic."""
    piece.values["window"] = distance
    piece.cut(piece.values["window"], SKIN)
    piece.binding(piece.values["window"], width, BAND)


def window(piece, cut):
    """Open a triangle over each front hip, parallel to the waistband and the leg."""
    v = piece.values
    inside = rounded(v["rise"] - cut.band - 6, v["hem"] - 12, abs(v["x"]) - 58)
    open_window(piece, 260 * v["back"] - inside, 5)


def triple(piece, cut):
    """Leave two more narrow bands free between the waistband and the leg."""
    v = piece.values
    for gap in (22, 42):
        piece.seam(v["rise"] - gap - 14 * v["back"] * fade(150, 60, abs(v["x"])), cut.band, BAND)


def cross(piece, cut):
    """Cross two bands below the navel. Behind the hip both run together into one waistband."""
    v = piece.values
    side = np.minimum(abs(v["x"]) / 150, 1)
    v["lower"] = v["y"] - 57 + 28 * side * (2 - side) - v["back"] * 0.52 * abs(v["x"])
    piece.seam(v["lower"], cut.band, BAND)
    v["wedge"] = np.minimum(v["lower"], v["rise"] - cut.band)
    piece.cut(-v["wedge"], SKIN)


def drop(piece, cut):
    """Open a drop in the small of the back, just below the waistband."""
    refine(piece, 70, 34)
    v = piece.values
    height = v["y"] - 70
    half = np.interp(height, [-22, 24], [1.0, 0.55])
    open_window(piece, np.hypot(v["x"] / half, height) - 21 + 300 * (1 - v["back"]), 5)


def bones(piece, cut):
    """Run curved bones from the waistband into the leg, as on a girdle."""
    v = piece.values
    for start in (31, 74, 118):
        piece.seam(abs(v["x"]) - start + 0.0005 * (v["y"] - 30)**2, 5, BAND)


BANDS = {"triple": triple, "cross": cross}
PANELS = {"window": window, "drop": drop, "bones": bones}


def waist(cut, x, back):
    """Slope the waist across the body or dip it evenly towards the centre."""
    if cut.style == "slant":
        return cut.hip + 0.17 * x
    if cut.style == "cross":
        return cut.hip + 0.32 * abs(x)
    return cut.hip - (cut.hip - cut.front - back * (cut.back - cut.front)) * fade(140, 0, abs(x))


def tailor(piece, block, cut):
    """Free bands cross the leg opening and come before it. Windows and bones stay inside the finished panel."""
    fit_waist(piece, block.hip)
    v = piece.values
    x, y, z = piece.points.T
    x, y = x * 1000, (y - block.hip) * 1000
    back = fade(-0.080, 0.008, z)
    leg = y - 0.13 * x if cut.style == "slant" else y
    v.update(x=x, y=y, back=back, rise=waist(cut, x, back) - y, hem=opening(cut, x, leg, back))
    piece.cut(v["rise"], SKIN)
    piece.binding(v["rise"], cut.band, BAND)
    if cut.style in BANDS:
        BANDS[cut.style](piece, cut)
    piece.cut(v["hem"], LEGS)
    piece.binding(v["hem"], 4, STITCH)
    if cut.style in PANELS:
        PANELS[cut.style](piece, cut)

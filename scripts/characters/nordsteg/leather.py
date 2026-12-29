"""Pechdraht. Suede, padded hides, broken hardware and travelling leather."""

import numpy as np

from coats.baltic_parts.panels import hemline, reshape
from coats.rider_parts.panels import hem, stripes, trim
from coats.shift_parts.panels import zip_track
from complexion import fade
from needlework import FACING, piping
from trade.trim import snap
from underwear.panels import BAND, BUTTON, CLOTH

from .marks import rivet
from .pattern import bevel, fold_line, gather
from .trim import buckle, buttons, collar, lapel, slider, welt


def umbrella(piece, cut):
    """Lift three scallops over the shoulder blades and gather the suede over both ribs."""
    v = piece.values
    zip_track(piece)
    scallop = 15 * np.cos(v["x"] * np.pi / 52)
    fold_line(piece, v["y"] - 106 - scallop + 200 * (1 - v["back"]), 3, 6)
    gather(piece, cut, 11, 8)


def tanner(front, back, gap):
    """Fold back each end of the dog-ear collar over a pair of small buttons."""
    for side in (-1, 1):
        lapel(front, side, gap, [(-59, 98), (-41, 114), (-19, 122), (17, 110), (24, 83)], CLOTH)
        welt(front, (side * 145, 247), (side * 74, 334), 24)
        snap(front, side * 111, 289, 6, 3.8, FACING)
    for y in (-19, 6):
        snap(front, 89, y, 5.6, 5.2, BAND)
    slider(front, gap, 381)
    rivet(back, 0, 76, 0.75)


def padding(piece, cut):
    """Pipe two raised ribs across each shoulder and shorten the front over the tank."""
    v = piece.values
    zip_track(piece)
    stripes(piece, (94, 19, FACING), (124, 9, BUTTON))
    arm = fade(0.35, 0.96, v["arm"])
    pad = np.exp(-((v["along"] - 94) / 17)**2) + 0.7 * np.exp(-((v["along"] - 124) / 10)**2)
    reshape(piece, (0.004 * pad * arm)[:, None] * v["clothNormal"])
    hemline(piece, 31 * v["back"] - 16 * (1 - v["back"]))


def piston(front, back, gap):
    """Leave a narrow throat tab and adjust the slash pockets to the riding position."""
    piping(front, [(70, 9), (111, 4)], 24, FACING, 2.6)
    snap(front, 82, 8, 6, 4.3)
    slider(front, gap, 408)
    welt(front, (-83, 148), (-149, 107), 14, zippered=True)
    for side in (-1, 1):
        welt(front, (side * 135, 275), (side * 73, 356), 9, zippered=True)
        piping(back, [(side * 135, 49), (side * 109, 116), (side * 100, 235),
                      (side * 85, 363)], 6, BAND, 2.0)
    rivet(front, 111, 126)


BIAS = [(-33, 0), (65, 14), (183, 3), (340, -10), (399, -3)]


def asymmetric(piece, cut):
    """Set the zip diagonally from the right collar to the left belt end."""
    v = piece.values
    bevel(piece, BIAS)
    zip_track(piece)
    piece.seam(v["wrist"] - 34, 3.5, BUTTON)
    hemline(piece, 24 * v["back"] - 0.058 * v["x"])


def crossbelt(front, back, gap):
    """Unequal snapped lapels and a buckled half belt flank the opening."""
    for side in (-1, 1):
        depth = 177 - side * 41
        profile = [(-60, 101), (-29, 128), (2, 132), (19, 105), (32, 152),
                   (59, 140), (99, 114), (depth, 74 + side * 4)]
        lapel(front, side, gap, profile, FACING, BIAS)
        snap(front, side * 128, 48, 7.3, 6)
        snap(front, side * 110, -11, 5.8, 6)
        welt(front, (side * 139, 232), (side * 86, 326), 13, zippered=True)
        piping(front, [(side * 77, 369), (side * 145, 365)], 30, FACING, 3.1)
    buckle(front, -92, 368, 35, 32, 5.5)
    slider(front, gap, 344, shift=-10)
    rivet(back, 0, 156, 1.95)
    piping(back, [(-114, 311), (-72, 372), (72, 372), (114, 311)], 4, BAND, 2)


def torn(piece, cut):
    """Cut the broken front to a different length on each side and shear both sleeve ends."""
    v = piece.values
    x, _, z = v["outer"].T * 1000
    hem(piece, cut, 50 - 0.27 * x + 17 * np.cos(0.056 * x + 0.024 * z))
    tear = 10 + 7 * np.sin(v["outer"][:, 2] * 135 + v["x"] * 0.072)
    trim(piece, "wrist", tear, cut.cuff)
    bias = np.interp(v["y"], [20, 85, 147, 205, 239, 274], [0, 19, 5, 10, 23, 13])
    trim(piece, "gap", bias * (v["x"] < 0) * (1 - v["back"]), 12)
    piece.cut(np.maximum(v["gap"] - 3.5, v["x"]), BUTTON, BAND)
    stripes(piece, (93, 26, FACING), side=-1)


def rupture(front, back, gap):
    """Lace a split panel shut and cross the cut-off straps behind a riveted patch."""
    lapel(front, 1, gap, [(-53, 109), (-15, 123), (23, 111), (47, 144), (100, 126), (168, 76)], FACING)
    for i, y in enumerate((52, 89, 126, 163)):
        for x in (-102, -140):
            snap(front, x, y, 5, 4.8)
            if i:
                piping(front, [(x, y), (-242 - x, y - 37)], 5, BAND, 3 + x * 0.007)
    for x, y in ((103, 7), (112, 62), (126, 58), (108, 78)):
        snap(front, x, y, 4.7, 5.4)
    welt(front, (82, 243), (144, 208), 11, zippered=True)
    for s in (-1, 1):
        piping(back, [(135 * s, 40), (-92 * s, 253)], 21, FACING, 1.9 + s * 0.5)
        buckle(back, 99 * s, 74, 24, 25)
    rivet(back, 0, 164, 3, 5)


def vent(piece, cut):
    """Ease a split over the driver's seat while leaving the front skirt nearly square."""
    v = piece.values
    hem(piece, cut, 104 * v["back"] * fade(49, 0, abs(v["x"])))
    fold_line(piece, v["y"] - 94 + 0.13 * abs(v["x"]) + 170 * (1 - v["back"]), 3.5, 3.0)


def tourer(front, back, gap):
    """Set low driving pockets and a sliding buttoned half belt into the long coat."""
    collar(front, gap, span=147, length=96)
    buttons(front, gap, np.linspace(103, 492, 4), 9, FACING, 14)
    for side in (-1, 1):
        welt(front, (side * 135, 288), (side * 86, 420), 27)
        piping(back, [(side * 143, 318), (side * 58, 324), (side * 4, 314)], 35, BAND, 3)
        snap(back, side * 61, 321, 8, 5, FACING)
    rivet(back, 0, 65, 0.87)

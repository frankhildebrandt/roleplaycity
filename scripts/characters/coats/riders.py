"""Unbranded motorcycle cuts with five original patches sewn into the back."""

import numpy as np

from underwear.panels import BAND, BUTTON, STITCH

from .badges import Badge
from .facings import fold, lacing, points
from .outdoor import buckle
from .stage import star


def arc(mark, radius, start, end, width, role=BAND, lift=10):
    angle = np.deg2rad(np.linspace(start, end, 1 + int(abs(end - start) / 12)))
    mark.stripe(radius * np.column_stack((np.cos(angle), np.sin(angle))), width, role, lift)


def wheel(front, back):
    """Spread two stepped wings around the spokes above a pair of waist tabs."""
    mark = Badge(back, 0, 174)
    arc(mark, 57, -88, 268, 14)
    for angle in np.linspace(0, np.pi, 4, endpoint=False):
        spoke = 48 * np.array([np.cos(angle), np.sin(angle)])
        mark.stripe([-spoke, spoke], 7, BUTTON, 11)
    mark.dot(0, 0, 17, 15)
    for side in (-1, 1):
        for i in range(3):
            y = -29 + 23 * i
            mark.stripe([(side * 63, y), (side * (87 - 5 * i), y),
                         (side * (153 - 17 * i), y - 47 + i * 7)], 14, BAND)
        edge = fold(front, side, [(-73, 91, 104), (-38, 81, 115), (3, 80, 129), (42, 78, 145),
                                  (64, 77, 112), (72, 75, 141), (111, 69, 117), (154, 61, 93), (194, 59, 64)])
        front.tape(edge, 5, STITCH, 13)
        front.stud(side * 126, 46, 9, 15)
        front.zip((side * 132, 261), (side * 83, 350))
        back.tape([(side * 148, 424), (side * 64, 414)], 28)
        back.stud(side * 73, 415, 8, 12)


def gear(front, back):
    """Set crossed pistons in a toothed ring on a boxy cut-off denim jacket."""
    mark = Badge(back, 0, 154)
    arc(mark, 90, 2, 358, 17, STITCH)
    for angle in np.arange(12) * np.pi / 6:
        radial = np.array([np.cos(angle), np.sin(angle)])
        mark.stripe([96 * radial, 111 * radial], 21, BAND, 12)
    for side in (-1, 1):
        mark.stripe([(-side * 52, 48), (side * 49, -42)], 14, BUTTON, 13 + side)
        mark.stripe([(side * 25, -62), (side * 65, -20)], 33, BAND, 17)
        mark.stripe([(side * 28, -67), (side * 70, -23)], 6, BUTTON, 21)
        mark.dot(-side * 52, 48, 16, 16)
        points(front, side)
        front.pocket(side * 120, 101, 57, 91)
        front.tape([(side * 89, 235), (side * 102, 341)], 6, STITCH)
    for y in range(86, 387, 71):
        front.stud(85, y, 7)


def compass(front, back):
    """Suspend a compass rose over a long rain tail with a rear map pocket."""
    mark = Badge(back, 0, 157)
    for quadrant in range(4):
        arc(mark, 78, 90 * quadrant + 4, 90 * quadrant + 86, 9)
    star(back, 0, 157, 125)
    back.zip((105, 339), (-105, 339))
    for side in (-1, 1):
        front.zip((side * 130, 62), (side * 91, 167))
        front.pocket(side * 115, 323, 87, 116)
        front.tape([(side * 64, 236), (side * 146, 242)], 31)
        buckle(front, side * 96, 238)


def flame(front, back):
    """Turn a curved flame above a forked, laced waist."""
    mark = Badge(back, 0, 151)
    mark.fill([(-122, 7, 11), (-92, -15, 23), (-65, -25, 46), (-36, -37, 61),
               (-7, -53, 67), (27, -62, 78), (60, -57, 72), (87, -31, 51), (99, 1, 17)])
    mark.fill([(-65, -88, -84), (-31, -84, -56), (4, -95, -44),
               (41, -92, -38), (69, -71, -18), (88, -38, -20)], BAND, 10)
    mark.fill([(-60, 98, 102), (-26, 72, 106), (6, 48, 112),
               (41, 58, 104), (70, 43, 82), (88, 23, 49)], BAND, 10)
    mark.fill([(-54, 6, 10), (-18, 12, 31), (11, -13, 36), (43, -30, 45),
               (69, -17, 35), (86, 2, 11)], STITCH, 14)
    mark.stripe([(11, 8), (3, 38), (14, 65)], 12, BUTTON, 18)
    for side in (-1, 1):
        lacing(front, side, 208, 4)
        front.tape([(side * 95, 98), (side * 138, 72)], 13, STITCH)
        front.stud(side * 105, 93, 7, 12)


def visor(front, back):
    """A full-face helmet with a swept visor sits over a racing stripe."""
    mark = Badge(back, 0, 207)
    mark.fill([(-100, -11, 21), (-86, -63, 54), (-61, -88, 82), (-25, -102, 97),
               (12, -105, 86), (46, -94, 103), (70, -52, 109), (89, 73, 98)], BAND, 10)
    mark.fill([(-35, 18, 98), (-19, -12, 96), (12, -8, 88), (29, 61, 98)], STITCH, 14)
    mark.stripe([(12, -24), (71, -25)], 7, BUTTON, 17)
    mark.dot(-24, -12, 13, 17)
    mark.stripe([(-90, -15), (-67, -54), (-34, -72)], 11, BUTTON, 15)
    for side in (-1, 1):
        front.tape([(side * 90, 198), (side * 137, 251), (side * 100, 359)], 16, STITCH)
        front.tape([(side * 88, 207), (side * 121, 251), (side * 92, 331)], 5, BUTTON, 12)
    front.zip((-137, 78), (-97, 113))

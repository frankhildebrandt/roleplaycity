"""Coastal town tailoring, from a naval reefer to a cropped shell jacket."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from ..facings import fold
from ..outdoor import buckle


def reefer(front, back):
    """Fan out the top pair of brass buttons beneath short, broad reefer lapels."""
    back.tape([(0, 0), (0, 490)], 4, STITCH)
    back.tape([(-118, 285), (0, 301), (118, 285)], 32, BAND, 9)
    for side in (-1, 1):
        lapel = fold(front, side, [(-63, 88, 106), (-34, 81, 127), (-7, 78, 140), (23, 79, 146),
                                   (37, 80, 113), (45, 80, 160), (79, 82, 145), (115, 79, 123),
                                   (157, 71, 94), (194, 63, 67)], BAND, 12)
        front.tape(lapel, 4, STITCH, 16)
        for x, y in ((98, 183), (78, 264), (72, 345)):
            front.stud(side * x, y, 12, 12)
        front.tape([(side * 137, 246), (side * 111, 363)], 22, BAND)
        front.tape([(side * 137, 246), (side * 111, 363)], 5, STITCH, 11)
        back.tape([(side * 121, 67), (side * 81, 278), (side * 113, 475)], 4, STITCH)
        back.stud(side * 102, 287, 10, 15)


def drizzle(front, back):
    """Conceal the fastening behind one rain guard and continue the piping into the pockets."""
    back.stud(0, 128, 7, 16)
    for side in (-1, 1):
        edge = fold(front, side, [(-35, 83, 106), (-8, 77, 132), (25, 82, 151),
                                  (64, 98, 151), (102, 125, 142)], BAND, 9)
        front.tape(edge, 5, STITCH, 13)
        line = [(side * 129, 111), (side * 90, 249), (side * 99, 332), (side * 145, 439)]
        front.tape(line, 5, STITCH)
        front.tape(line[-2:], 18, BAND, 9)
        back.tape([(side * 92, 138), (side * 65, 284), (side * 138, 560)], 5, BAND)
    front.tape([(84, 15), (69, 173), (61, 324), (97, 467)], 23, CLOTH, 7)
    for x, y in ((82, 38), (65, 249), (90, 439)):
        front.stud(x, y, 7, 13)


def trench(front, back):
    """Keep the buckle on one loose belt end and button down a single storm flap."""
    back.tape([(-147, 54), (0, 120), (147, 54)], 11, BAND)
    back.stud(0, 115, 8, 11)
    storm = fold(front, -1, [(-21, 107, 136), (14, 109, 154), (62, 98, 158), (99, 93, 154),
                             (134, 87, 143), (159, 89, 107)], CLOTH, 8)
    front.tape(storm[-4:], 8, BAND, 11)
    front.stud(-104, 141, 8, 16)
    back.tape([(-134, 291), (0, 299), (134, 291)], 37, BAND, 8)
    for side in (-1, 1):
        fold(front, side, [(-57, 88, 101), (-15, 77, 115), (28, 79, 123), (43, 82, 101),
                           (56, 83, 134), (97, 87, 122), (153, 78, 108), (201, 68, 87),
                           (251, 60, 63)], BAND, 14)
        front.tape([(side * 112, -21), (side * 154, -9)], 22, STITCH, 10)
        front.stud(side * 123, -18, 7, 16)
        front.tape([(side * 139, 292), (side * 67, 303)], 37, BAND, 9)
        front.tape([(side * 113, 273), (side * 116, 324)], 13, STITCH, 14)
        front.tape([(side * 90, 408), (side * 146, 363)], 24, BAND)
        back.tape([(side * 91, 268), (side * 91, 322)], 14, STITCH, 13)
    buckle(front, 84, 301, 16)
    for x in (-97, -79):
        front.stud(x, 300, 4, 14)
    back.tape([(0, 119), (0, 261)], 5, STITCH)
    back.tape([(0, 327), (0, 581)], 5, STITCH)


def shell(front, back):
    """Repeat the curve of the scallop embroidery in two short rolled facings."""
    for side in (-1, 1):
        edge = fold(front, side, [(-54, 88, 108), (-20, 81, 122), (21, 80, 132), (63, 89, 133),
                                  (104, 92, 126), (148, 83, 106), (196, 72, 78)], STITCH, 10)
        front.tape(edge, 7, BAND, 14)
        front.tape([(side * 82, 233), (side * 127, 263)], 16, BAND)
        front.stud(side * 86, 236, 9, 12)
    for angle in np.linspace(-1.04, 1.04, 9):
        radius = 128 - 23 * angle**2
        x, y = radius * np.sin(angle), 180 - radius * np.cos(angle)
        back.tape([(0.22 * x, 161), (x, y)], 9, BAND, 9)
        back.stud(x, y, 6, 14)
    back.tape([(-36, 184), (0, 164), (36, 184)], 10, BUTTON, 13)

"""High waists, scalloped boleros and a fluted peplum."""

import numpy as np

from underwear.panels import BAND, BUTTON, STITCH

from ..facings import fold
from .folds import peplum, turnups


def spencer(front, back):
    """Set paired cord loops beneath a standing collar and gather the back high."""
    for side in (-1, 1):
        for y in (70, 145):
            loop = [(70, y), (106, y - 15), (129, y - 13), (138, y),
                    (129, y + 13), (106, y + 15), (70, y)]
            front.tape([(side * x, h) for x, h in loop], 8, BAND, 8)
            front.stud(side * 71, y, 10, 14)
            front.stud(side * 122, y, 6, 12)
        front.tape([(side * 135, 186), (side * 94, 237)], 6, STITCH)
        back.tape([(side * 123, 16), (side * 59, 105), (side * 35, 223)], 10)
        back.tape([(side * 12, 228), (side * 85, 186), (side * 120, 224)], 6, STITCH)
    back.stud(0, 225, 12)
    turnups(front, 70, 24)


def pearl(front, back):
    """Scallop a short shrug with graduated beads and a suspended double strand."""
    for side in (-1, 1):
        edge = fold(front, side, [(-73, 92, 109), (-43, 82, 127), (-7, 79, 136),
                                  (23, 84, 131), (46, 89, 113), (68, 94, 139), (91, 99, 144),
                                  (115, 104, 132), (127, 108, 121), (142, 111, 142),
                                  (166, 119, 144), (187, 124, 129)], BAND)
        front.tape(edge, 5, STITCH, 13)
        for x, y, r in ((107, 6, 12), (119, 88, 10), (130, 157, 8)):
            front.stud(side * x, y, r, 15)
        back.stud(side * 123, 29, 10, 14)
    x = np.linspace(-122, 122, 19)
    for depth in (88, 122):
        back.tape(np.column_stack((x, 30 + depth * (1 - (x / 122)**2))), 6, BUTTON, 8)
    back.stud(0, 158, 13, 14)
    turnups(front, 27, 13)


def windward(front, back):
    """Open three overlapping folds from each shoulder like a concertina."""
    for side in (-1, 1):
        for i in range(3):
            x = 119 - 19 * i
            edge = fold(front, side, [(-65, x + 7, x + 27), (-32, x, x + 32),
                                      (10, x, x + 44), (43, x + 5, x + 36),
                                      (82, x + 9, x + 26), (120, 89 + 5 * i, 130 - 9 * i),
                                      (156, 87, 118 - 8 * i), (197, 79, 94 - 5 * i),
                                      (218, 74, 78)], BAND, 9 + 6 * i)
            front.tape(edge[:-1], 5, STITCH, 13 + 6 * i)
            back.tape([(side * (137 - i * 22), -12), (side * (112 - i * 23), 57),
                       (side * (26 - i * 8), 178)], 10, BAND, 7 + 3 * i)
        front.stud(side * 84, 216, 11, 24)
    back.stud(0, 187, 14, 14)


def pleats(front, back):
    """Carry princess seams through the waist into a rippling skirt."""
    peplum(front)
    for side in (-1, 1):
        front.tape([(side * 148, 32), (side * 106, 125), (side * 98, 212), (side * 77, 318)], 9)
        front.tape([(side * 116, 218), (side * 103, 319)], 5, STITCH)
        back.tape([(side * 122, -6), (side * 66, 150), (side * 83, 242), (side * 72, 317)], 7)
    for y in range(83, 311, 43):
        front.stud(80 - 0.054 * y, y, 7, 9)
    back.tape([(-100, 318), (0, 292), (100, 318)], 12, STITCH)
    back.stud(0, 296, 11, 13)

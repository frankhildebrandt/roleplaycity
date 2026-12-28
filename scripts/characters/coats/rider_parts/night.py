"""Straps, fringe and sharp-edged evening cuts for the quay after dark."""

import numpy as np

from underwear.panels import BAND, BUTTON, STITCH

from ..facings import fold, points
from ..outdoor import buckle
from .trim import ring, zip_track


def cross(front, back):
    """Anchor a pair of crossed shoulder straps to a single metal loop between the blades."""
    for side in (-1, 1):
        front.tape([(side * 134, -26), (side * 122, 60), (side * 104, 109)], 26)
        front.tape([(side * 81, 59), (side * 105, 113)], 18, STITCH, 10)
        front.stud(side * 82, 61, 6, 14)
        front.tape([(side * 116, 135), (side * 136, 188), (side * 96, 302)], 24)
        front.tape([(side * 99, 136), (side * 83, 212)], 18, STITCH)
        front.stud(side * 84, 208, 6, 12)
        ring(front, side * 109, 123, 17, 7, 13)
        front.tape([(side * 60, 294), (side * 143, 322)], 35, BAND, 9)
        buckle(front, side * 96, 305)
        back.tape([(side * 127, 13), (side * 95, 92), (side * 15, 187)], 35, BAND, 8)
        back.tape([(side * 17, 225), (side * 69, 296), (side * 119, 389)], 35, BAND, 8)
        for x, y in ((57, 136), (73, 302)):
            back.stud(side * x, y, 7, 14)
    ring(back, 0, 205, 30, 12, 16)
    back.tape([(-148, 323), (0, 302), (148, 323)], 27, STITCH, 13)


def chain(front, back):
    """Hang individual tapered leather strips below a curved, studded yoke."""
    for side in (-1, 1):
        points(front, side, long=True)
        front.zip((side * 143, 284), (side * 87, 390))
        for i in range(3):
            x = side * (96 + i * 19)
            y = 138 - 13 * i
            tip = 213 + i * 12
            fold(front, 1, [(y, x - 7, x + 7), (tip - 17, x - 5, x + 6), (tip, x, x + 2)])
            front.stud(x, y, 7, 14)
    for x, y in ((91, 80), (88, 161), (76, 246), (69, 330), (76, 417)):
        front.stud(x, y, 7)
    x = np.arange(-136, 137, 17)
    y = 122 - 0.003 * x**2
    for i, (start, top) in enumerate(zip(x, y, strict=True)):
        tip = top + 108 + (i % 2) * 29
        drift = 0.075 * start
        fold(back, 1, [(top, start - 7, start + 7), (top + 45, start - 6, start + 6),
                       (tip - 16, start + drift - 5, start + drift + 5), (tip, start + drift, start + drift + 2)],
             BAND if i % 2 else STITCH)
    back.tape(np.column_stack((x, y)), 23, BAND, 12)
    for col, top in zip(x[::2], y[::2], strict=True):
        ring(back, col, top, 10, 5, 16)


def wake(front, back):
    """Draw the long leather coat in with a high split belt and release two trailing tails."""
    for side in (-1, 1):
        edge = fold(front, side, [(-52, 94, 103), (-22, 86, 126), (9, 80, 148),
                                  (51, 86, 160), (79, 91, 124), (85, 92, 161),
                                  (119, 88, 146), (161, 82, 122), (212, 72, 99), (278, 61, 68)])
        front.tape(edge, 5, BUTTON, 14)
        front.tape([(side * 67, 315), (side * 144, 299)], 41, STITCH)
        for x in (82, 119):
            front.stud(side * x, 331 - x / 5, 8, 13)
        front.tape([(side * 103, 440), (side * 149, 393)], 19, BAND)
        back.tape([(side * 136, 16), (side * 66, 162), (side * 44, 304),
                   (side * 83, 431), (side * 132, 556)], 9, BAND)
        back.tape([(side * 124, 26), (side * 51, 166), (side * 30, 283)], 5, STITCH)
    back.tape([(-145, 299), (0, 318), (145, 299)], 38, BAND, 10)
    buckle(back, 0, 316, 17)


def blade(front, back):
    """Balance one long pointed facing and a blade-shaped shoulder against a sloping hem."""
    edge = fold(front, -1, [(-48, 96, 122), (-7, 82, 148), (31, 82, 163), (64, 81, 131),
                            (83, 80, 162), (122, 76, 127), (183, 65, 92), (247, 60, 67)], STITCH)
    front.tape(edge, 7, BAND, 13)
    for x, y in ((-131, 43), (-126, 101), (-101, 144)):
        front.stud(x, y, 7, 16)
    zip_track(front, [(152, 15), (114, 118), (75, 267)])
    front.tape([(-138, 295), (-81, 262)], 21, BAND)
    front.stud(-94, 270, 7, 12)
    for i in range(3):
        t = np.linspace(0, 1, 13)
        x = -139 + i * 26 + (272 - 34 * i) * t
        y = 172 + i * 61 - 161 * t
        width = 3 + 15 * np.sin(np.pi * t)
        back.patch(np.column_stack((x, y - width)), np.column_stack((x, y + width)), BAND, 9)
        back.tape(np.column_stack((x, y + width)), 5, BUTTON, 12)

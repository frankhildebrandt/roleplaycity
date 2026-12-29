"""Motorcycle tailoring from a cropped double rider to a longer touring coat."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from ..facings import fold
from ..outdoor import buckle
from .trim import ring, zip_track


def countersteer(front, back):
    """Turn back unequal notched lapels above a long diagonal zip and a split belt."""
    for side, tip in ((-1, (150, 72, 79)), (1, (226, 60, 68))):
        edge = fold(front, side, [(-52, 94, 104), (-22, 83, 117), (7, 80, 135), (36, 81, 146),
                                  (48, 82, 110), (57, 82, 154), (90, 82, 128),
                                  (122, 78, 101), tip])
        front.tape(edge, 5, STITCH, 13)
        front.stud(side * 128, 69, 7, 16)
        front.tape([(side * 140, -23), (side * 201, -2)], 23, BAND, 7)
        front.stud(side * 152, -19, 7, 12)
        front.tape([(side * 58, 350), (side * 139, 350)], 32, BAND, 9)
        front.tape([(side * 126, 326), (side * 126, 374)], 13, STITCH, 13)
        back.tape([(side * 141, 45), (side * 97, 119), (side * 65, 244), (side * 84, 337)], 6, STITCH)
        back.tape([(side * 145, 345), (side * 76, 353)], 26)
        back.stud(side * 84, 352, 7, 12)
    zip_track(front, [(-139, 102), (-102, 194), (-60, 329)])
    front.zip((122, 220), (89, 306))
    buckle(front, 84, 350)
    front.stud(-75, 350, 7, 14)
    back.tape([(-148, 42), (0, 100), (148, 42)], 24)
    back.tape([(-147, 63), (0, 121), (147, 63)], 5, STITCH)


def hairpin(front, back):
    """Sweep the racing lines around a hairpin between two ribbed upper sleeves."""
    for side in (-1, 1):
        line = [(side * 146, 47), (side * 92, 122), (side * 73, 247), (side * 115, 370)]
        front.tape(line, 22)
        front.tape(line, 5, BUTTON, 10)
        front.stud(side * 116, 372, 7, 13)
        back.tape([(side * 138, 49), (side * 112, 145), (side * 94, 302), (side * 132, 391)], 7, STITCH)
    front.tape([(83, 15), (133, 24)], 26, BAND)
    front.stud(96, 17, 7, 12)
    front.tape([(-69, 389), (-70, 418)], 12, STITCH, 9)
    ring(front, -70, 415, 10, 5)
    for radius, width, role in ((71, 22, BAND), (48, 7, BUTTON)):
        t = np.linspace(-np.pi, 0, 15)
        curve = np.column_stack((radius * np.cos(t), 172 + radius * np.sin(t)))
        back.tape([(-radius, 300), *curve, (radius, 204)], width, role)
    for y in (221, 246, 271):
        back.tape([(40, y), (60, y + 13), (80, y)], 9)


def taillight(front, back):
    """Mount a triple lens on a tapered back yoke and roll the hem up towards the front."""
    for side in (-1, 1):
        edge = fold(front, side, [(-42, 94, 156), (-8, 86, 175), (25, 88, 161),
                                  (61, 93, 136), (87, 103, 111)], STITCH)
        front.tape(edge, 6, BAND, 13)
        front.stud(side * 109, 64, 8, 15)
        back.tape([(side * 151, 42), (side * 106, 98), (side * 83, 139)], 19, STITCH)
    front.zip((-142, 121), (-119, 178))
    back.tape([(-132, 119), (-89, 143), (89, 143), (132, 119)], 39, BAND, 9)
    for x in (-56, 0, 56):
        ring(back, x, 143, 17, 8, 14)
        back.stud(x, 143, 8, 15)


def flank(front, back):
    """Offset a map pocket, storm flap and glove zip above the touring jacket's long skirt."""
    edge = fold(front, -1, [(8, 77, 156), (43, 74, 163), (84, 72, 152), (128, 69, 140),
                            (167, 66, 122), (196, 63, 76)], BAND)
    front.tape(edge, 5, STITCH, 13)
    for y in (58, 152):
        front.stud(-89, y, 8, 16)
    front.pocket(106, 74, 66, 102)
    zip_track(front, [(79, 212), (94, 368)])
    for side in (-1, 1):
        front.tape([(side * 73, 288), (side * 131, 295)], 30, STITCH)
        front.stud(side * 122, 294, 7, 12)
        front.tape([(side * 92, 427), (side * 143, 364)], 20, BAND)
        back.tape([(side * 139, 44), (side * 73, 110), (side * 60, 255)], 19)
    back.tape([(-134, 284), (0, 300), (134, 284)], 38, BAND)
    buckle(back, 0, 298)
    rows = np.linspace(-122, 122, 13)
    y = 353 + 14 * np.cos(rows / 77)
    back.patch(np.column_stack((rows, y)), np.column_stack((rows, y + 78)), CLOTH, 8, 5)
    back.tape(np.column_stack((rows, y + 16)), 14, STITCH, 12)
    back.tape(np.column_stack((rows, y + 16)), 5, BUTTON, 16)
    back.tape([(93, 371), (98, 397)], 11, BAND, 19)
    ring(back, 98, 400, 10, 5, 23)

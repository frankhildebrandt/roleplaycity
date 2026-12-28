"""Raised pockets, fastenings and yokes on the open everyday and racing jackets."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .facings import fold, points


def denim(front, back):
    """Two snapped chest pockets and buttoned tabs that adjust the cropped waistband."""
    for side in (-1, 1):
        points(front, side)
        x = side * 119
        front.pocket(x, 105, 61, 93)
        front.tape([(x - 18, 198), (x + 18, 198)], 5, STITCH, 13)
        back.tape([(side * 154, 314), (side * 86, 329)], 23, CLOTH, 8)
        back.stud(side * 92, 328, 8, 14)
    for x, y in ((81, 44), (79, 114), (76, 182), (77, 252), (82, 324)):
        front.stud(x, y, 7)


def racer(front, back):
    """Reinforce the shoulder blades and offset the breast zip from the main track."""
    front.zip((-139, 102), (-79, 131))
    front.tape([(83, 27), (124, 39)], 24, BAND)
    front.stud(114, 36, 8, 13)
    for side in (-1, 1):
        front.zip((side * 130, 269), (side * 85, 360))
        front.tape([(side * 70, 434), (side * 143, 412)], 24, STITCH)
        front.stud(side * 79, 432, 7)
        back.tape([(side * 145, 124), (side * 111, 213), (side * 105, 350)], 6, STITCH)
    for level in (54, 75, 96, 117):
        back.tape([(-144, level), (0, level + 18), (144, level)], 6, STITCH)


def knit(front, back):
    """Wide knitted welt pockets, large buttons and a short half belt."""
    for side in (-1, 1):
        front.pocket(side * 136, 337, 78, 118, False)
        back.stud(side * 108, 310, 10, 14)
    back.tape([(-119, 310), (0, 326), (119, 310)], 37)
    for x, y in ((96, 129), (92, 213), (86, 297), (86, 381), (98, 465)):
        front.stud(x, y, 12, 12)


def hoodie(front, back):
    """Split the pouch along the zip, with a different pull length on each drawstring."""
    for side in (-1, 1):
        tip = (side * 110, 122 + side * 29)
        front.tape([(side * 91, 24), (side * 104, 79), tip], 7, BAND, 12)
        front.stud(side * 91, 24, 9, 15)
        front.stud(*tip, 6, 16)
        edge = fold(front, side, [(163, 101, 114), (191, 101, 134),
                                  (221, 100, 160), (245, 100, 161)], CLOTH)
        front.tape(edge, 12, STITCH, 13)


def fringe(panel, left, right, base):
    """Taper each strand to a free point below the sloping yoke."""
    for x in range(left, right, 14):
        y = base - 0.32 * abs(x)
        tip = y + 65 + 19 * np.cos(x * 0.073)
        fold(panel, 1, [(y, x - 5, x + 5), (y + 27, x - 5, x + 6),
                        (tip, x + 1, x + 3)], BAND, 9)
    panel.tape([(left - 3, base - 0.32 * abs(left)), (right, base - 0.32 * abs(right))], 13, STITCH, 14)


def western(front, back):
    """Continue the fringed chevron around the back and add pearl snaps at the front."""
    for side in (-1, 1):
        points(front, side, True)
        fringe(front, *sorted((side * 89, side * 154)), 157)
        fringe(back, *sorted((0, side * 140)), 145)
        front.tape([(side * 83, 282), (side * 132, 302)], 14)
        front.stud(side * 110, 293, 7, 12)
    for y in range(209, 467, 61):
        front.stud(74, y, 7)


def rally(front, back):
    """Appliqué a two-digit start number below the sloping colour panels."""
    back.tape([(-98, 246), (-83, 220), (-40, 220), (-22, 234), (-22, 260),
               (-92, 331), (-21, 331)], 21, BUTTON, 11)
    back.tape([(12, 220), (93, 220), (40, 338)], 21, BUTTON, 11)
    back.tape([(20, 280), (92, 280)], 13, BUTTON, 13)
    for side in (-1, 1):
        front.tape([(side * 99, 354), (side * 144, 280)], 17, STITCH)
        front.stud(side * 144, 280, 6, 13)
    front.tape([(106, 92), (145, 92)], 23, BAND)
    front.tape([(113, 92), (138, 92)], 6, BUTTON, 11)

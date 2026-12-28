"""Denim, workwear and a long sideline shell from the harbour workshops."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from ..facings import fold, points


def denim(front, back):
    """Topstitch pointed breast pockets into long princess seams below the yoke."""
    for side in (-1, 1):
        points(front, side)
        edge = fold(front, side, [(89, 84, 150), (123, 84, 148), (153, 85, 145),
                                  (171, 90, 139), (194, 109, 115)], CLOTH, 10)
        front.tape(edge, 5, STITCH, 13)
        fold(front, side, [(88, 83, 151), (106, 84, 149), (126, 112, 121)], BAND, 14)
        front.stud(side * 116, 113, 6, 19)
        front.tape([(side * 112, 193), (side * 89, 291), (side * 113, 382)], 6, STITCH)
        for offset in (0, 10):
            back.tape([(side * (125 + offset), 54), (side * (63 + offset), 252),
                       (side * (82 + offset), 387)], 4, STITCH)
        back.tape([(side * 135, 353), (side * 84, 364)], 20, BAND)
        back.stud(side * 95, 362, 6, 12)
    for x, y in ((81, 31), (74, 109), (67, 187), (60, 265), (58, 343), (69, 407)):
        front.stud(x, y, 7)


def shift(front, back):
    """Give the workshirt a pencil sleeve, a long tool loop and an off-centre pair of bags."""
    for side in (-1, 1):
        points(front, side)
    front.pocket(-112, 104, 67, 99, False)
    front.tape([(-100, 107), (-100, 200)], 4, STITCH, 14)
    front.tape([(-110, 82), (-110, 106)], 11, BUTTON, 11)
    front.pocket(122, 296, 72, 141)
    front.pocket(-124, 350, 78, 98, False)
    front.tape([(126, 141), (132, 196), (126, 245)], 19, BAND)
    for y in (144, 241):
        front.stud(126, y, 6, 12)
    for x, y in ((77, 42), (73, 123), (69, 204), (70, 285), (74, 366), (86, 447)):
        front.stud(x, y, 6)
    back.tape([(-154, 83), (0, 99), (154, 83)], 10, STITCH)
    for side in (-1, 1):
        back.tape([(side * 23, 100), (side * 24, 181), (side * 37, 376)], 6, STITCH)
    back.tape([(-25, 82), (0, 117), (25, 82)], 14, BAND, 11)


def coach(front, back):
    """Set a low sun inside the brick arch and draw in the long hem with two toggles."""
    for side in (-1, 1):
        points(front, side)
        front.tape([(side * 125, 340), (side * 162, 437)], 27, BAND)
        front.tape([(side * 99, 478), (side * 140, 496)], 6, BUTTON)
        front.stud(side * 137, 495, 9, 12)
        for y in (194, 238, 282):
            back.tape([(side * 101, y), (side * 101, y + 38)], 37, BAND)
    for x, y in ((84, 37), (82, 124), (79, 212), (82, 300), (87, 388), (94, 474)):
        front.stud(x, y, 8)
    front.tape([(-99, 127), (-145, 127)], 29, BAND)
    front.tape([(-109, 127), (-134, 127)], 8, CLOTH, 12)
    for i in range(7):
        theta = np.linspace(i + 0.06, i + 0.94, 5) * np.pi / 7
        arc = np.column_stack((101 * np.cos(theta), 190 - 101 * np.sin(theta)))
        back.tape(arc, 37, BUTTON if i == 3 else BAND, 10)
    fold(back, 1, [(182, -9, 9), (190, -27, 27), (206, -39, 39),
                   (222, -43, 43), (233, -43, 43)], BUTTON, 12)
    for y, width in ((244, 60), (267, 41), (290, 23), (341, 124)):
        back.tape([(-width, y), (width, y)], 10, BAND, 10)


def crop(front, back):
    """Pair a cropped diagonal belt with broken lapels and one angled ticket pocket."""
    for side in (-1, 1):
        lapel = fold(front, side, [(-73, 89, 106), (-33, 82, 121), (10, 78, 131),
                                   (31, 82, 139), (50, 84, 113), (58, 85, 155),
                                   (94, 86, 143), (143, 83, 107), (183, 77, 81)], BAND, 11)
        front.tape(lapel, 5, STITCH, 15)
        front.stud(side * 126, 77, 6, 18)
        back.tape([(side * 131, 81 + side * 29), (side * 41, 269 + side * 9)], 9, STITCH)
    front.zip((134, 157), (93, 196))
    for side in (-1, 1):
        y = 321 + side * 23
        front.tape([(side * 109, y), (side * 141, y + side * 8)], 23, CLOTH, 10)
        front.stud(side * 115, y, 8, 15)
    back.tape([(-70, 289), (70, 320)], 25, BAND)
    for x in (-55, 55):
        back.stud(x, 305 + x * 0.22, 7, 11)

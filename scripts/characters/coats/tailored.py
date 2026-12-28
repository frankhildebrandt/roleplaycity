"""Short evening jackets, a dinner jacket and embroidered island styles."""

import numpy as np

from underwear.panels import BAND, BUTTON, STITCH

from .badges import Badge
from .facings import fold
from .outdoor import buckle


def blazer(front, back):
    """Keep the peak above the notch and draw the waist in with two long darts."""
    for side in (-1, 1):
        lapel = fold(front, side, [(-75, 89, 99), (-42, 80, 101), (-15, 77, 104),
                                   (23, 80, 120), (48, 82, 132), (56, 83, 109),
                                   (63, 86, 150), (87, 84, 141), (118, 81, 128), (152, 74, 112),
                                   (184, 69, 92), (224, 61, 69)], BAND)
        front.tape(lapel, 4, STITCH, 13)
        front.tape([(side * 87, 286), (side * 132, 269)], 16, STITCH)
        back.tape([(side * 123, 87), (side * 75, 279), (side * 89, 354)], 5, STITCH)
    front.stud(64, 319, 11)
    front.stud(125, 83, 6, 16)


def tux(front, back):
    """Roll a continuous shawl lapel down to one button and tuck a folded square in the welt."""
    for side in (-1, 1):
        edge = fold(front, side, [(-75, 89, 99), (-42, 80, 101), (-15, 76, 105),
                                  (26, 79, 117), (52, 83, 128), (89, 89, 135),
                                  (124, 87, 133), (156, 82, 122), (198, 76, 109), (234, 70, 92),
                                  (265, 64, 78), (306, 54, 59)], STITCH)
        front.tape(edge, 5, BAND, 12)
        front.tape([(side * 77, 359), (side * 151, 357)], 13, BAND)
        back.tape([(side * 132, 64), (side * 81, 273), (side * 109, 485)], 4, STITCH)
    front.stud(57, 339, 10)
    fold(front, -1, [(142, 128, 131), (156, 118, 139), (169, 116, 150)], BUTTON, 16)
    front.tape([(-111, 171), (-153, 165)], 12, BAND, 20)
    back.tape([(0, 61), (0, 493)], 4, STITCH)


def hussar(front, back):
    """Drape five pairs of braid loops between the snaps on the two open front panels."""
    for side in (-1, 1):
        front.tape([(side * 83, 5), (side * 149, 27)], 25, BAND)
        front.stud(side * 89, 7, 9, 13)
        for i in range(5):
            y = 85 + 55 * i
            start, end = 68 - i * 2, 145 - 6 * i
            arc = np.linspace(0, 1, 7)
            path = np.column_stack((side * (start + (end - start) * arc), y + np.sin(np.pi * arc) * 17))
            front.tape(path, 9, BUTTON, 10)
            front.stud(side * start, y, 7, 15)
            front.stud(side * end, y, 10, 15)
        back.tape([(side * 115, 59), (side * 42, 291), (side * 89, 369)], 12, BAND)
        back.stud(side * 42, 291, 11, 13)


def kimono(front, back):
    """Appliqué an egret in flight above ripples on the long back panel."""
    bird = Badge(back, 0, 218)
    bird.fill([(-108, -108, -101), (-93, -96, -65), (-72, -79, -33), (-48, -76, 9),
               (-25, -56, 38), (0, -30, 48), (22, -9, 34)], BAND, 10)
    bird.fill([(-70, 68, 73), (-53, 32, 70), (-28, 12, 57), (2, 8, 41)], BAND, 9)
    bird.stripe([(-102, 57), (-42, 34), (11, 20), (49, 18), (54, 3), (46, -16),
                 (59, -35), (86, -38)], 12, BUTTON, 17)
    bird.fill([(-42, 82, 90), (-31, 83, 121)], BUTTON, 18)
    bird.dot(84, -38, 9, 21)
    bird.dot(97, -101, 28)
    for i, width in enumerate((119, 89, 63)):
        x = np.linspace(-width, width, 15)
        bird.stripe(np.column_stack((x, 93 + 27 * i + 8 * np.cos(x * 0.058))), 9, BAND)
    for side in (-1, 1):
        front.stud(side * 103, 284, 9, 11)
        front.tape([(side * 103, 285), (side * 132, 341), (side * 141, 384)], 8, BUTTON)


def sailor(front, back):
    """Fold a square collar over the shoulders and stitch an anchor inside the two border lines."""
    for side in (-1, 1):
        edge = fold(front, side, [(-75, 91, 121), (-54, 82, 133), (-26, 81, 141),
                                  (0, 79, 143), (41, 83, 141), (79, 86, 124),
                                  (125, 84, 105), (164, 77, 81)], BAND)
        front.tape(edge, 6, BUTTON, 13)
        for y in (209, 259):
            front.stud(side * 88, y, 9, 12)
    for k in (0, 14):
        r = 126 - k
        back.tape([(-r, -43), (-r, 153 - k), (r, 153 - k), (r, -43)], 6, BUTTON, 8)
    anchor = Badge(back, 0, 79)
    anchor.stripe([(0, -35), (0, 41)], 9, BUTTON, 17)
    anchor.stripe([(-31, -15), (31, -15)], 8, BUTTON, 17)
    anchor.stripe([(-45, 5), (-32, 29), (0, 44), (32, 29), (45, 5)], 9, BUTTON, 19)
    anchor.dot(0, -35, 10, 21)


def wings(front, back):
    """Build two tapered fans of sequinned feathers around the central clasp."""
    sequin = 5
    for side in (-1, 1):
        for i in range(5):
            a = np.linspace(0, 1, 7)
            x = 14 + (131 - 14 * i) * a
            y = 105 + i * 14 - (126 - 15 * i) * a + 27 * np.sin(np.pi * a)
            width = 2 + 11 * np.sin(np.pi * a)
            left = np.column_stack((x * side, y - width))
            right = np.column_stack((x * side, y + width))
            back.patch(left, right, sequin if i % 2 == 0 else BAND, 16 - i, 3)
        front.stud(side * 116, 71, 13, 14)
        front.tape([(side * 114, 91), (side * 127, 132)], 11, sequin, 12)
    back.stud(0, 128, 18, 19)


def diagonal(front, back):
    """A sloping crop with offset buckle straps above and below the diagonal zip."""
    for side, y in ((1, 85), (-1, 222)):
        front.tape([(side * 82, y), (side * 141, y + 23)], 29, STITCH, 11)
        buckle(front, side * 111, y + 11, 18)
    front.zip((141, 279), (112, 355))
    back.zip((104, 285), (-81, 195))

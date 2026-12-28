"""A long felt overcoat, quilted down, shearling-trimmed leather and heavy denim."""

from underwear.panels import BAND, BUTTON, STITCH

from .facings import fold, points
from .outdoor import buckle


def felt(front, back):
    """Set a double row of horn buttons below broad notched lapels and a martingale at the back."""
    for side in (-1, 1):
        lapel = fold(front, side, [(-73, 92, 107), (-47, 84, 121), (-15, 80, 129), (24, 81, 137),
                                   (54, 82, 145), (73, 85, 115), (84, 87, 160), (126, 84, 139),
                                   (178, 78, 114), (228, 64, 87), (264, 61, 64)], BAND, 12)
        front.tape(lapel, 6, STITCH, 16)
        for y in range(288, 503, 70):
            front.stud(side * 92, y, 11, 12)
        front.tape([(side * 155, 349), (side * 132, 456)], 26)
        back.tape([(side * 129, 55), (side * 74, 299), (side * 125, 651)], 4, STITCH)
        back.stud(side * 111, 308, 11, 14)
    back.tape([(-126, 308), (0, 320), (126, 308)], 43, BAND, 9)


def puffer(front, back):
    """Bring a storm flap over the zip and tighten each half of the padded hem independently."""
    for side in (-1, 1):
        front.zip((side * 157, 288), (side * 106, 379))
        front.tape([(side * 94, 1), (side * 109, 66)], 9, BAND, 12)
        front.stud(side * 108, 65, 9, 15)
        front.tape([(side * 87, 443), (side * 125, 455)], 7, BUTTON, 11)
        front.stud(side * 89, 443, 8, 15)
    for y in range(103, 440, 82):
        front.stud(79, y, 8)


def flight(front, back):
    """Double the contrasting pile around the collar and cinch the leather above the ribbed waistband."""
    for side in (-1, 1):
        edge = fold(front, side, [(-74, 92, 122), (-43, 82, 148), (-17, 81, 157), (17, 81, 161),
                                  (51, 82, 145), (90, 85, 136), (126, 83, 106), (151, 81, 85)], BAND, 18)
        front.tape(edge, 11, STITCH, 22)
        front.tape([(side * 142, 240), (side * 87, 328)], 26, BAND)
        front.tape([(side * 82, 368), (side * 154, 368)], 27, STITCH)
        buckle(front, side * 111, 368)
        back.tape([(side * 145, 47), (side * 111, 211), (side * 143, 369)], 8, STITCH)
    front.zip((-103, 144), (-109, 219))
    back.tape([(-153, 99), (0, 113), (153, 99)], 12)


def trucker(front, back):
    """Box pleats below two large breast pockets end at the dropped waistband."""
    for side in (-1, 1):
        points(front, side)
        front.pocket(side * 126, 119, 72, 111)
        for x in (94, 109):
            front.tape([(side * x, 232), (side * (x + 25), 392), (side * (x + 19), 466)], 5, STITCH)
        front.tape([(side * 161, 297), (side * 133, 387)], 13, BAND)
        back.tape([(side * 134, 101), (side * 87, 349), (side * 92, 505)], 8, STITCH)
        back.tape([(side * 153, 525), (side * 97, 532)], 28)
        back.stud(side * 102, 532, 9, 13)
    for i, x in enumerate((84, 87, 87, 85, 81, 85, 98)):
        front.stud(x, 53 + i * 66, 8, 12)

"""Cropped city tailoring, a narrow two-button blazer and a braided box jacket."""

from underwear.panels import BAND, CLOTH, STITCH

from ..facings import fold
from .folds import turnups


def quay(front, back):
    """Break a short diamond lapel into two points above a high single fastening."""
    for side in (-1, 1):
        edge = fold(front, side, [(-73, 91, 102), (-45, 80, 111), (-12, 77, 114),
                                  (23, 78, 131), (43, 79, 139), (56, 80, 109), (77, 83, 145),
                                  (108, 83, 123), (142, 74, 101), (176, 65, 77), (201, 58, 62)])
        front.tape(edge, 5, STITCH, 13)
        front.tape([(side * 92, 281), (side * 129, 238)], 14, BAND)
        back.tape([(side * 139, 37), (side * 91, 94), (side * 61, 221), (side * 92, 310)], 6, STITCH)
    front.stud(67, 225, 12, 13)
    back.tape([(-135, 38), (0, 100), (135, 38)], 12)


def sluice(front, back):
    """Square the collar gorge and sweep the two button rows into a narrow waist."""
    for side in (-1, 1):
        fold(front, side, [(-74, 94, 103), (-35, 81, 117), (6, 74, 128),
                           (29, 74, 137), (49, 73, 106)], CLOTH, 12)
        edge = fold(front, side, [(33, 150, 155), (49, 106, 151), (63, 74, 142),
                                  (97, 71, 124), (135, 65, 102), (167, 60, 83), (205, 51, 56)], BAND, 12)
        front.tape(edge, 6, STITCH, 16)
        for x, y in ((98, 197), (83, 257), (71, 317)):
            front.stud(side * x, y, 11)
        back.tape([(side * 106, 15), (side * 57, 275), (side * 64, 356)], 5, STITCH)
        back.stud(side * 89, 286, 9, 15)
    back.tape([(-103, 284), (0, 298), (103, 284)], 33, BAND, 9)
    turnups(front, 49, 18)


def chalk(front, back):
    """Run a pencil-thin lapel down to two low buttons and slash the hip pockets."""
    for side in (-1, 1):
        edge = fold(front, side, [(-72, 91, 102), (-37, 79, 97), (0, 76, 96), (42, 84, 108),
                                  (74, 92, 117), (83, 93, 103), (91, 96, 123), (128, 93, 117),
                                  (177, 84, 105), (223, 75, 92), (265, 66, 77), (303, 55, 59)])
        front.tape(edge, 4, STITCH, 12)
        front.tape([(side * 96, 394), (side * 153, 361)], 14)
        front.tape([(side * 115, 214), (side * 102, 305), (side * 118, 375)], 4, STITCH)
        back.tape([(side * 116, 46), (side * 65, 282), (side * 110, 462)], 4, STITCH)
    front.tape([(-116, 163), (-151, 155)], 10)
    for y in (330, 385):
        front.stud(67 if y == 330 else 77, y, 8)
    back.tape([(0, 34), (0, 368), (14, 470)], 6, STITCH)


def foyer(front, back):
    """Frame four patch pockets and continue the braid around the cropped back."""
    for side in (-1, 1):
        front.tape([(side * 89, -35), (side * 80, 92), (side * 78, 223), (side * 81, 329)], 6, STITCH)
        for x, y, width, height in ((120, 87, 47, 56), (113, 236, 51, 73)):
            front.pocket(side * x, y, width, height, flap=False)
            front.stud(side * x, y + 16, 8, 17)
        back.tape([(side * 133, 34), (side * 104, 186), (side * 119, 315)], 5, STITCH)
    back.tape([(-122, 316), (122, 316)], 8, STITCH)
    turnups(front, 32, 13)

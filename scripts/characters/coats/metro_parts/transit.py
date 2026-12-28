"""Cropped and hip-length layers for the trip from the ferry to the skate park."""

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from ..badges import Badge
from ..facings import fold
from .court import letter


def deck(front, back):
    """Set a folded paper boat above the cropped band and curve two insets into the chest."""
    Badge(back, 0, 0).fill([(53, -3, 3), (83, -24, 24), (109, -43, 43),
                            (137, -65, 65), (161, -79, 79)])
    for side in (-1, 1):
        edge = fold(front, side, [(29, 86, 146), (56, 90, 147), (90, 98, 137),
                                  (114, 105, 127), (125, 113, 117)], BAND, 9)
        front.tape(edge, 5, STITCH, 13)
        front.tape([(side * 94, 195), (side * 133, 177)], 17, BAND)
        front.stud(side * 113, 187, 6, 12)
        fold(back, side, [(119, 112, 118), (149, 70, 99), (181, 24, 78),
                          (198, 1, 67)], BUTTON if side < 0 else STITCH, 13)
        back.tape([(side * 2, 198), (side * 72, 198)], 6, BAND, 16)
    back.tape([(-89, 221), (-31, 218), (26, 225), (89, 222)], 9, BAND)
    for y in (246, 275, 313):
        front.stud(79, y, 8)


def transfer(front, back):
    """Continue the sloping shoulder seam into a diagonal map pocket and a single back vent."""
    fold(front, -1, [(103, 85, 151), (125, 83, 150), (146, 81, 148),
                     (179, 78, 141), (217, 76, 110), (229, 77, 89)], CLOTH, 10)
    front.tape([(-148, 164), (-84, 226)], 21, BAND, 14)
    front.tape([(-148, 164), (-84, 226)], 6, BUTTON, 18)
    front.stud(-135, 176, 7, 21)
    front.zip((116, 94), (106, 192))
    for side in (-1, 1):
        front.tape([(side * 97, 326), (side * 146, 289)], 17, STITCH)
        front.stud(side * 101, 323, 6, 10)
    back.tape([(-135, 196), (-98, 203), (142, 131)], 26, BAND)
    back.tape([(-130, 176), (-98, 184), (141, 112)], 5, STITCH)
    back.stud(125, 136, 8, 12)


def cardigan(front, back):
    """Curve the shawl into a deep V with low rounded pockets and oversized buttons."""
    for side in (-1, 1):
        edge = fold(front, side, [(-73, 91, 112), (-42, 84, 129), (-17, 81, 136),
                                  (19, 84, 141), (68, 96, 149), (111, 101, 145),
                                  (159, 93, 134), (207, 84, 121), (253, 73, 106),
                                  (291, 62, 92), (329, 54, 74)], BAND, 9)
        front.tape(edge, 6, STITCH, 13)
        edge = fold(front, side, [(323, 99, 155), (354, 96, 158), (391, 96, 161),
                                  (423, 100, 158), (438, 110, 150), (444, 122, 137)], CLOTH, 9)
        front.tape(edge, 5, STITCH, 12)
        front.tape([(side * 98, 320), (side * 156, 320)], 21, BAND, 14)
    for x, y in ((65, 338), (75, 397), (84, 455)):
        front.stud(x, y, 13, 14)
    back.tape([(-134, 13), (-74, 76), (0, 103), (74, 76), (134, 13)], 12, BAND)


def skate(front, back):
    """Angle a split hand warmer away from the zip and set the mark below the folded hood."""
    for side in (-1, 1):
        tip = (side * 103, 158 + side * 23)
        front.tape([(side * 97, 8), (side * 116, 81), tip], 8, CLOTH, 11)
        front.stud(side * 97, 8, 9, 15)
        front.stud(*tip, 6, 16)
        edge = fold(front, side, [(249, 85, 108), (284, 83, 117), (314, 81, 132),
                                  (355, 87, 161), (403, 92, 163), (443, 97, 160)], CLOTH, 11)
        front.tape(edge[:4], 16, BAND, 16)
        front.tape(edge[3:], 5, STITCH, 14)
    letter(Badge(back, 0, 271, 0.87))
    back.tape([(-129, 351), (-88, 375), (88, 375), (129, 351)], 13, BAND)
    for side in (-1, 1):
        back.stud(side * 67, 395, 13, 12)

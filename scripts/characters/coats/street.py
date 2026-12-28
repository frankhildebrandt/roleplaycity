"""Sports, skate and music cuts, including the four crew jackets."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH


def pouch(panel):
    """Keep the two slanted entrances separate from the centre of the kangaroo pocket."""
    y = np.linspace(265, 426, 9)
    right = np.column_stack((np.interp(y, [265, 368, 426], [66, 131, 135]), y))
    left = right * [-1, 1]
    panel.patch(left, right, CLOTH, 10, 13)
    for edge in (left, right):
        panel.tape(edge, 15, BAND, 15)
    panel.tape([(-66, 265), (66, 265)], 7, STITCH, 13)


def open_front(panel, gap, drop):
    """Bind the unbuttoned edges over a contrasting jersey inset."""
    for side in (-1, 1):
        path = [(side * 71, 2), (side * gap, 91), (side * (gap - 6), drop)]
        panel.tape(path, 19, STITCH, 8)
        panel.tape(path, 5, BAND, 12)
        if side > 0:
            for y in range(110, drop, 84):
                panel.stud(gap - 3, y, 6, 14)


def street(panel, style):
    if style == "varsity":
        panel.placket(0, 3, 465, 7)
        panel.welts(286)
    elif style == "moth":
        panel.lapels(205, 11)
        panel.zip((-23, 126), (31, 443))
        for side in (-1, 1):
            panel.tape([(side * 61, 248), (side * 123, 236)], 13, BAND)
            for i in range(4):
                panel.stud(side * (44 + 24 * i), 423, 7, 11)
    elif style == "record":
        panel.cords()
        pouch(panel)
    elif style == "fox":
        panel.zip((0, 1), (0, 462))
        panel.welts(274, 87)
        for side in (-1, 1):
            for offset, width in ((0, 24), (28, 8)):
                panel.tape([(side * 10, 97 + offset), (side * 137, 31 + offset)], width)
    elif style == "bomber":
        panel.zip((0, 1), (0, 488))
        panel.welts(255, 139)
        panel.tape([(-116, 95), (-54, 95)], 23, STITCH)
        panel.tape([(-107, 95), (-62, 95)], 6, BAND, 10)
        panel.stud(-111, 95, 6)
    elif style == "baseball":
        open_front(panel, 42, 516)
        for side in (-1, 1):
            panel.tape([(side * 83, 4), (side * 122, 70), (side * 147, 101)], 13)
        for x, height in zip([-24, -12, 0, 12, 24], [34, 57, 91, 49, 28]):
            panel.tape([(x, 218 - height), (x, 218)], 8, CLOTH)
    elif style == "skate":
        open_front(panel, 56, 511)
        panel.collar_points()
        for side in (-1, 1):
            panel.pocket(103 * side, 125, 68, 87)
        panel.tape([(-25, 194), (26, 119)], 24, CLOTH, 8)
        for x, y in ((-21, 179), (16, 128)):
            panel.stud(x, y, 7, 13)
    elif style == "down":
        panel.zip((0, 6), (0, 473))
        panel.cords()
        panel.welts(275)
    elif style == "wind":
        panel.zip((0, 5), (0, 195))
        panel.cords()
        panel.pocket(0, 227, 247, 151)
        panel.tape([(-117, 271), (117, 271)], 12, BUTTON, 18)

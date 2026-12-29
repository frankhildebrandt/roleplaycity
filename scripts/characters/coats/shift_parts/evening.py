"""Formal and dance tailoring with satin peaks and narrow sequin piping."""

from needlework import FACING, SEQUIN, applique, piping
from underwear.panels import BAND, BUTTON, STITCH

from ..facings import fold


def peak(front, side):
    """Split the facing at the gorge so the two points lie flat when the chest expands."""
    collar = fold(front, side, [(-61, 88, 98), (-33, 83, 108), (0, 79, 122),
                                (23, 81, 129), (43, 82, 105), (54, 85, 89)], FACING, 4)
    piping(front, collar, 1.7, STITCH, 5.4)
    inner = [(83, 61), (82, 75), (81, 95), (78, 118), (74, 141), (70, 165),
             (64, 190), (60, 217), (56, 242), (54, 270)]
    outer = [(149, 34), (146, 59), (141, 85), (129, 114), (117, 143), (102, 173),
             (86, 202), (74, 226), (64, 249), (57, 272)]
    left = [(side * x, y) for x, y in inner]
    right = [(side * x, y) for x, y in outer]
    applique(front, left, right, FACING, 4.7, 7)
    piping(front, [left[0], *right], 1.8, STITCH, 6)


def house(front, back):
    """Run a peaked satin lapel into paired buttons and tuck two silk points into a welt."""
    for side in (-1, 1):
        peak(front, side)
        for x, y in ((66, 288), (66, 360)):
            front.stud(side * x, y, 5.2, 3.2)
        piping(front, [(side * 84, 329), (side * 147, 317)], 11, FACING, 2.4)
        piping(back, [(side * 111, 66), (side * 73, 289), (side * 113, 451)], 2)
    for x, y in ((118, 135), (129, 140)):
        front.patch([(x, y), (x - 12, 155)], [(x + 2, y), (x + 9, 155)], STITCH, 3.3)
    piping(front, [(103, 158), (141, 151)], 8, FACING, 4.6)
    piping(back, [(0, 8), (0, 455)], 1.6)


def encore(front, back):
    """Mirror the soft shawl collar in a low back chevron and a single concealed hook."""
    for side in (-1, 1):
        edge = fold(front, side, [(-55, 89, 106), (-33, 83, 111), (-3, 81, 117),
                                  (31, 83, 121), (68, 85, 121), (102, 85, 116),
                                  (134, 81, 108), (165, 75, 94), (194, 69, 80),
                                  (222, 63, 66)], BAND, 4)
        piping(front, edge, 5, SEQUIN, 5.5)
        piping(back, [(side * 122, 67), (side * 79, 118), (0, 168)], 7, SEQUIN, 2.7)
        piping(back, [(side * 122, 90), (side * 79, 141), (0, 191)], 2)
        front.tape([(side * 72, 233), (side * 63, 237)], 3, BUTTON, 3)

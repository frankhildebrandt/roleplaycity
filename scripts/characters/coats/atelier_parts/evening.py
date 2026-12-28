"""Dinner jackets, asymmetric evening wear and longer formal cuts."""

import numpy as np

from underwear.panels import BAND, BUTTON, STITCH

from ..facings import fold
from .folds import turnups


def premiere(front, back):
    """Raise the satin peaks past the collar and fan a three-point pocket square."""
    for side in (-1, 1):
        fold(front, side, [(-73, 91, 106), (-45, 80, 119), (-14, 77, 134),
                           (9, 76, 130), (45, 78, 99)], BAND, 10)
        edge = fold(front, side, [(2, 160, 164), (28, 125, 159), (52, 94, 151),
                                  (64, 80, 147), (100, 82, 133), (147, 76, 111), (193, 69, 92),
                                  (237, 62, 79), (290, 53, 61), (315, 48, 51)], STITCH, 13)
        front.tape(edge, 5, BAND, 17)
        front.tape([(side * 79, 388), (side * 153, 380)], 14)
        back.tape([(side * 144, 43), (side * 80, 242), (side * 75, 314), (side * 129, 493)], 5, STITCH)
    front.stud(57, 341, 12, 12)
    for i, x in enumerate((119, 131, 143)):
        fold(front, -1, [(160 - i * 7, x, x + 3), (176, x - 5, x + 10)], BUTTON, 11 + i * 3)
    front.tape([(-111, 178), (-154, 174)], 12, BAND, 20)
    back.tape([(0, 0), (0, 381)], 5, STITCH)


def box(front, back):
    """Roll a wide shawl collar into a waist sash with two matching square clasps."""
    for side in (-1, 1):
        edge = fold(front, side, [(-74, 91, 110), (-38, 82, 128), (3, 79, 144),
                                  (38, 85, 155), (78, 92, 161), (117, 94, 158), (155, 90, 146),
                                  (185, 88, 132), (222, 85, 111), (257, 77, 93), (302, 67, 72)])
        front.tape(edge, 7, STITCH, 14)
        front.tape([(side * 69, 330), (side * 131, 310)], 38, BAND, 9)
        for y in (313, 343):
            front.tape([(side * 71, y), (side * 99, y - 9)], 6, BUTTON, 14)
        for x, y in ((71, 313), (99, 304)):
            front.tape([(side * x, y), (side * x, y + 30)], 6, BUTTON, 15)
        back.tape([(side * 117, 3), (side * 81, 132), (0, 300)], 8, STITCH)
    back.tape([(-132, 311), (0, 335), (132, 311)], 39, BAND)
    turnups(front, 39, 18)


def light(front, back):
    """Set one draped rever opposite a slim one and repeat the sunburst across the back."""
    for side, reach in ((-1, 0.30), (1, 1)):
        edge = fold(front, side, [(y, x, x + reach * width) for y, x, width in (
            (-71, 92, 26), (-40, 82, 53), (2, 79, 88), (51, 91, 81), (99, 101, 62),
            (144, 94, 42), (191, 86, 28), (235, 78, 21), (279, 69, 24), (311, 62, 14))])
        front.tape(edge, 5, STITCH, 13)
        for i in range(4):
            back.tape([(side * (19 + 27 * i), 14 + i * 27), (side * (8 + 5 * i), 165)], 8, BAND)
        back.tape([(side * 131, 98), (0, 203), (side * 117, 377)], 6, STITCH)
    for x, y in ((106, 20), (126, 54), (141, 91), (145, 128)):
        front.tape([(x, y), (125, 106)], 5, BUTTON, 15)
    front.stud(125, 106, 14, 18)
    back.stud(0, 186, 15, 13)


def barometer(front, back):
    """Cut the skirts away below close-set fasteners and place two riding vents behind."""
    for side in (-1, 1):
        front.tape([(side * 93, -20), (side * 73, 104), (side * 60, 321), (side * 138, 499)], 7, STITCH)
        front.tape([(side * 117, 373), (side * 158, 424)], 18)
        back.tape([(side * 132, 7), (side * 62, 303), (side * 105, 513)], 8)
        back.tape([(side * 62, 303), (side * 67, 533)], 5, STITCH)
        back.stud(side * 62, 303, 12, 14)
    for i in range(4):
        x, y = 93 - i * 4, 69 + i * 67
        front.stud(x, y, 8)
        front.stud(x, y + 21, 8)
    turnups(front, 62, 20)


def steamer(front, back):
    """Extend a stepped collar into long piped facings and two deep inverted back pleats."""
    for side in (-1, 1):
        edge = fold(front, side, [(-74, 95, 106), (-38, 81, 121), (-5, 78, 148),
                                  (28, 81, 166), (61, 86, 157), (83, 87, 136), (119, 88, 129),
                                  (154, 82, 120), (190, 77, 112), (237, 69, 98), (289, 60, 79),
                                  (325, 53, 59)], BAND, 12)
        front.tape(edge, 5, STITCH, 16)
        front.tape([(side * 102, 349), (side * 157, 423)], 19, BAND)
        back.tape([(side * 141, 28), (side * 83, 174), (side * 35, 327)], 12)
        y = np.linspace(337, 597, 13)
        back.patch(np.column_stack((side * np.linspace(31, 51, 13), y)),
                   np.column_stack((side * np.linspace(39, 121, 13), y)), BAND)
        back.stud(side * 35, 327, 10, 14)
    front.stud(65, 347, 13, 14)
    back.tape([(-40, 321), (0, 341), (40, 321)], 16, STITCH, 8)

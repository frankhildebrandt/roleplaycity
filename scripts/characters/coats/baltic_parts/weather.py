"""Coastal rain and cold weather layers with working pockets and folded closures."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from ..facings import fold
from .deck import slider


def fishtail(front, back):
    """Run drawcords through the waist and finish both points of the split tail with eyelets."""
    shell = back.shell
    hem = 1000 * (back.shoulder - shell.rows[0][np.unique(shell.faces[0]), 1].min())
    for side in (-1, 1):
        x = side * 72
        back.tape([(side * 27, hem - 108), (x, hem - 48), (side * 132, hem - 96)], 8, BAND)
        back.stud(x, hem - 45, 8, 12)
        front.tape([(side * 96, 7), (side * 104, 60), (side * 92, 130 + side * 20)], 7, BAND, 12)
        front.stud(side * 96, 7, 9, 15)
        front.stud(side * 92, 130 + side * 20, 6, 16)
        front.pocket(side * 122, 350, 86, 126)
        front.tape([(side * 146, 169), (side * 105, 252)], 17, BAND)
        front.tape([(side * 81, 294), (side * 91, 329)], 6, BUTTON, 11)
        front.stud(side * 81, 294, 7, 15)
    for x, y in ((-77, 83), (-68, 173), (-61, 263), (-62, 353), (-76, 443)):
        front.stud(x, y, 7)
    back.tape([(0, 194), (0, 275)], 5, STITCH)
    back.tape([(0, 317), (0, hem - 158)], 5, STITCH)


def loft(front, back):
    """Leave the padded chevrons visible between two welt pockets and a ribbed neck tab."""
    slider(front, 62, 348)
    for side in (-1, 1):
        front.tape([(side * 133, 225), (side * 91, 333)], 22, BAND, 9)
        front.tape([(side * 133, 225), (side * 91, 333)], 5, STITCH, 14)
        front.stud(side * 94, 325, 6, 17)
    front.tape([(93, 30), (138, 12)], 28, BAND, 10)
    front.stud(103, 26, 9, 16)
    back.tape([(-33, 24), (0, 50), (33, 24)], 16, BAND, 11)


def toggle(front, y):
    """Hang a tapered horn from the right cord, leaving its matching loop open on the left."""
    for side in (-1, 1):
        fold(front, side, [(y - 19, 118, 135), (y, 98, 137), (y + 19, 118, 135)], BAND, 10)
        front.tape([(side * 119, y - 10), (side * 89, y - 9), (side * 79, y),
                    (side * 89, y + 9), (side * 119, y + 10)], 6, STITCH, 15)
    fold(front, 1, [(y - 26, 79, 84), (y - 20, 77, 90), (y + 5, 82, 98),
                    (y + 22, 89, 99), (y + 27, 94, 98)], BUTTON, 21)


def duffle(front, back):
    """Add three unfastened toggles, roomy square pockets and a rear box pleat."""
    for y in (135, 209, 283):
        toggle(front, y)
    for side in (-1, 1):
        front.pocket(side * 121, 355, 88, 125, False)
        front.tape([(side * 79, 480), (side * 162, 480)], 6, STITCH, 13)
        back.tape([(side * 12, 176), (side * 19, 348), (side * 32, 542)], 8, BAND)
    back.tape([(-38, 193), (38, 193)], 21, BAND, 11)
    for x in (-27, 27):
        back.stud(x, 193, 6, 15)


def marsh(front, back):
    """Piece a cord collar, quilted shoulder pad and wide rear game pocket into waxed cotton."""
    for side in (-1, 1):
        edge = fold(front, side, [(-52, 83, 109), (-18, 79, 129), (17, 81, 140),
                                  (49, 88, 135), (64, 106, 128), (70, 114, 122)], BAND, 13)
        front.tape(edge, 5, STITCH, 17)
        front.pocket(side * 116, 330, 72, 120)
        front.tape([(side * 118, 375), (side * 118, 441)], 12, BAND, 14)
        front.tape([(side * 132, 192), (side * 91, 250)], 17, BAND)
    fold(front, 1, [(20, 119, 158), (55, 99, 164), (92, 94, 161),
                    (134, 101, 148), (151, 110, 125)], CLOTH, 8)
    for y in (75, 96, 117):
        front.tape([(106, y), (144, y - 27)], 5, STITCH, 13)
    for x, y in ((-82, 80), (-73, 158), (-68, 236), (-64, 314), (-73, 392), (-79, 470)):
        front.stud(x, y, 7, 11)
    top = np.array([(-129, 299), (129, 345)])
    base = np.array([(-129, 435), (129, 435)])
    left, right = np.linspace(top, base, 8).transpose(1, 0, 2)
    back.patch(left, right, CLOTH, 9, 15)
    back.tape(base, 6, STITCH, 13)
    back.zip(*top)

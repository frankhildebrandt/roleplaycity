"""Federkai · four neck constructions for the counting house."""

import numpy as np

from needlework import FACING, applique
from tops.cuts import Cut
from tops.facings import ribbon
from underwear.panels import BAND, BUTTON, STITCH

from .bar import rolled, tabs
from .collars import leaf, upright
from .details import nib, placket, pocket
from .pattern import Shirt


def accounts(front, back):
    """Fold a slim tie down from a four-in-hand knot, leaving the points of the Kent clear."""
    upright(front, 27, BAND)
    leaf(front, back, -21, 54, 39, rise=32)
    placket(front, 39, 371, 0)
    y = np.r_[np.linspace(23, 315, 25), 327, 339]
    half = np.interp(y, [23, 116, 315, 339], [10, 15, 30, 1])
    centre = np.column_stack((3 * np.sin(y * 0.015), y))
    width = np.column_stack((half, np.zeros_like(half)))
    lift = 0.009 + 0.005 * np.exp(-((y - 43) / 42)**2)
    a, b = [front.surface.pin(front.xy(centre + sign * width), lift) for sign in (1, -1)]
    ribbon(front.shell, a, b, 0.0015, FACING, ridge=0.004)
    left = [(-19, -10), (-18, 1), (-11, 24), (-10, 28)]
    right = [(18, -10), (18, 1), (12, 24), (10, 28)]
    applique(front, left, right, FACING, 19, 5)
    front.tape([(-22, 185), (19, 185)], 6, BUTTON, 16)
    back.tape([(-143, 59), (0, 76), (143, 59)], 2.8, STITCH, 2.6)


def french(piece):
    """Double the French cuff over itself and mark the join with a thin strip of shadow."""
    v = piece.values
    rolled = np.exp(-((v["arm"] - 55) / 13)**2)
    v["outer"] += (0.005 * rolled)[:, None] * v["clothNormal"]
    piece.cut(v["arm"] - 64, FACING)


def proxy(front, back):
    """Spread two short leaves horizontally and keep their placket almost flush."""
    leaf(front, back, -3, 26, 91, rise=27, role=BAND)
    placket(front, 43, 389, 7, width=14)
    for side in (-1, 1):
        back.tape([(side * 103, 68), (side * 77, 247), (side * 82, 336)], 2.5, STITCH, 2.3)
    back.tape([(-122, 57), (0, 79), (122, 57)], 5, BAND, 2.5)


def oxford(front, back):
    """Button both collar tips to the cloth and open a box pleat below the locker loop."""
    tips = leaf(front, back, -4, 69, 54, rise=29)
    for x, y, _ in tips[:, :3]:
        front.surface.button(x, y + 0.012, 0.0043, 0.010)
    tabs(front)
    placket(front, 49, 387, 6, width=26)
    pocket(front, -86, 116, 82, 89)
    back.tape([(-146, 65), (0, 77), (146, 65)], 3, STITCH, 2.5)
    for side in (-1, 1):
        back.tape([(side * 14, 78), (side * 17, 164), (side * 14, 304)], 4, BAND, 2.8)
    back.tape([(-10, 74), (-8, 95), (8, 95), (10, 74)], 6, BAND, 4.1)


def club(front, back):
    """Round the contrasting leaves and connect them with a short metal collar bar."""
    upright(front, 23)
    leaf(front, back, -6, 51, 23, rise=28, round_tip=23, role=BAND)
    placket(front, 29, 387, 0, width=24)
    front.tape([(-37, 26), (37, 26)], 3.6, BUTTON, 12)
    for side in (-1, 1):
        front.stud(side * 37, 26, 5, 12)
    nib(front, -92, 130)
    back.tape([(-126, 62), (0, 89), (126, 62)], 10, BAND, 2.9)


SHIRTS = {
    84: Shirt(Cut("kent", 456, -14, -34, 72, 0, 1.86, 10, 0, 0), 43, 9, accounts, gather=6, tucked=True),
    85: Shirt(Cut("shirt", 464, 41, -22, 80, 0, 1.89, 11, 4, 0), 58, 8, proxy, french, 7, True),
    86: Shirt(Cut("shirt", 461, 44, -15, 76, 0, 1.53, 12, 5, 0), 41, 12, oxford, rolled, 9, True),
    87: Shirt(Cut("club", 443, 7, -29, 74, 0, 1.80, 10, 7, 0), 51, 10, club, gather=5, tucked=True),
}

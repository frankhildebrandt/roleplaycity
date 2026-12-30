"""Collars, buttons, braids and rings of the cropped tops. Heights are millimetres below the shoulder."""

import numpy as np

from hansekontor.collars import leaf
from hansekontor.details import placket
from needlework import applique, piping
from tops.hardware import eyelet
from underwear.panels import BAND, CLOTH, STITCH

from .crops_shapes import BACK_SLITS, FRONT_SLITS
from .lounge_trim import pocket as patch_pocket


def plain(front, back):
    """Leave the front clear for the selected print."""


def pocket(front, back):
    patch_pocket(front, -78, 112, 58, 58, welt=8)


def blouse(front, back):
    """Close a shirt collar and small buttons down to the pointed hem."""
    leaf(front, back, 13, 62, 66, rise=17, role=CLOTH)
    placket(front, 30, 372, 9, width=20)


def open_blouse(front, back):
    """Lay the collar open and set a row of buttons beside the bandeau."""
    leaf(front, back, 30, 74, 70, rise=15, role=CLOTH)
    for y in (232, 256, 280):
        front.stud(0, y, 5, 4)


def torn(front, back):
    """Rip three slashes with frayed lips into the cloth below the bust."""
    u = np.linspace(-1, 1, 13)
    for x, y, half in ((-52, 236, 44), (40, 252, 52), (-22, 276, 48)):
        jag = 2.4 * np.sin(9 * u + y)
        upper = np.column_stack((x + half * u, y - 5 * (1 - u**2) + jag))
        lower = np.column_stack((x + half * u, y + 7 * (1 - u**2) - 0.6 * jag + 1))
        applique(front, upper, lower, STITCH, 3, 3)


def crochet(front, back):
    """Sew a row of beads onto the band."""
    for x in range(-90, 91, 30):
        front.stud(x, 250, 5, 3)


def braid(panel, height, half):
    """Twist two cords over one bar."""
    x = np.linspace(-half, half, 2 * int(half / 12) + 1)
    wave = 3 * np.cos(np.arange(len(x)) * np.pi / 2)
    for sign in (-1, 1):
        piping(panel, list(zip(x, height + sign * wave)), 4, BAND if sign > 0 else CLOTH, 2.5 + sign * 0.8)


def braids(front, back):
    for panel, rows in ((front, FRONT_SLITS), (back, BACK_SLITS)):
        for (above, half), (below, _) in zip(rows, rows[1:]):
            braid(panel, -0.5 * (above + below), half)


def ringed(front, back):
    """Hold the standing collar with a metal ring."""
    eyelet(front.surface, 0, front.shoulder - 0.004, 0.017, 0.007)

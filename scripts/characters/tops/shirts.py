"""Fold the collars and fastenings of the hip-length shirts and blouses."""

import numpy as np

from dresses.details import bow, line, placket, pocket
from underwear.panels import BAND, CLOTH, STITCH

from .collars import collar
from .hardware import brooch


def gathered(front, y):
    """Pull a pair of small folds into the pin at the base of the sweetheart neckline."""
    for side in (-1, 1):
        for sign in (-1, 1):
            start = [side * 0.005, y - 0.138 + 0.003 * sign]
            edge = line(start, [side * 0.062, y - 0.138 + 0.024 * sign], 8)
            front.patch(edge, edge + [0, 0.009 * sign], CLOTH, 0.005)
    brooch(front, 0, y - 0.138, 0.019)


def surplice(front, y):
    """Continue the neckline into an overlapping fold, caught under the side tie."""
    t = np.linspace(0, 1, 24)
    seam = np.column_stack((-0.012 + 0.121 * t + 0.023 * np.sin(t * np.pi), y - 0.101 - 0.195 * t))
    fold = seam - np.column_stack((0.022 + 0.035 * np.sin(t * np.pi), 0.023 * (1 - t)))
    front.patch(fold, seam, CLOTH, 0.007, 6)
    front.tape(seam, 0.017, BAND, 0.010)
    front.tape(fold, 0.003, STITCH, 0.009)
    front.tape(line([0.097, y - 0.320], [0.048, y - 0.448]), 0.009, BAND, 0.006)
    bow(front, 0.096, y - 0.304, 0.73)


def shirt(front, y):
    """Set the first fastened button below the opening and keep both collar leaves apart."""
    collar(front.shell, y, "shirt")
    placket(front, y - 0.123, y - 0.458, 6)
    pocket(front, 0.084, y - 0.140, 0.078)
    for x, depth in ((0.046, 0.065), (0.024, 0.102)):
        front.button(-x, y - depth, 0.006, 0.007)


def lapels(front, y):
    """Finish the double-breasted blouse with two rows of covered buttons and an offset seam."""
    collar(front.shell, y, "lapel")
    for side in (-1, 1):
        seam = line([side * 0.060, y - 0.036], [side * 0.001, y - 0.119], 16)
        fold = line([side * 0.132, y - 0.047], [side * 0.003, y - 0.161], 16)
        front.patch(seam, fold, BAND, 0.009, 6)
        front.tape(fold, 0.004, STITCH, 0.012)
    front.tape(line([0.003, y - 0.159], [0.065, y - 0.445], 22), 0.005, STITCH)
    for depth in (0.214, 0.298, 0.382):
        for side in (-1, 1):
            front.button(0.033 * side, y - depth, 0.009, 0.007)


def decorate(front, y, style):
    """Keep the U-neck's short button band separate from the open shirt placket."""
    if style == "scoop":
        placket(front, y - 0.116, y - 0.196, 3)
    elif style == "heart":
        gathered(front, y)
    elif style == "surplice":
        surplice(front, y)
    elif style == "shirt":
        shirt(front, y)
    elif style == "lapel":
        lapels(front, y)

"""Folded ties, bindings and closures on blouses, casual shirts and festival wear."""

import numpy as np

from dresses.details import line, placket
from underwear.panels import BAND, CLOTH, STITCH

from . import collars, volume
from .hardware import eyelet


def bow_tie(front, y):
    """Gather two turned loops into a wide knot with unequal, flared tails."""
    for side in (-1, 1):
        t = np.linspace(0, 1, 8)
        loop = np.column_stack((side * (0.008 + 0.065 * t), y - 0.056 + 0.016 * t))
        width = np.column_stack((0.002 * t, 0.009 + 0.018 * np.sin(2.4 * t)))
        front.patch(loop - width, loop + width, BAND, 0.014)
        t = np.linspace(0, 1, 16)
        x = side * (0.006 + 0.022 * t + 0.012 * np.sin(t * np.pi))
        edge = np.column_stack((x, y - 0.057 - (0.182 + side * 0.028) * t))
        fold = np.column_stack((side * (0.012 + 0.025 * t), 0.022 * t))
        front.patch(edge, edge + fold, BAND, 0.008)
        front.tape(edge + fold, 0.004, STITCH, 0.011)
    front.tape(line([0, y - 0.035], [0, y - 0.074], 5), 0.027, CLOTH, 0.019)


def mandarin(front, y):
    """Fasten a short stand with three horizontal loops along a curved opening."""
    volume.collar(front.shell, "mandarin", y)
    t = np.linspace(0, 1, 22)
    edge = np.column_stack((0.097 * np.sin(t * np.pi / 2), y - 0.008 - 0.178 * t**1.5))
    front.tape(edge, 0.010, BAND, 0.007)
    for i in (3, 10, 17):
        x, h = edge[i]
        front.tape(line([x - 0.022, h], [x + 0.022, h], 6), 0.007, STITCH, 0.009)
        front.button(x + 0.008, h, 0.007, 0.012)


def diagonal(front, y):
    """Anchor a pair of pleats at the side of the one-sleeve top."""
    point = [0.092, y - 0.238]
    for sign in (-1, 1):
        path = line([-0.104, y - 0.110 - sign * 0.023], [point[0], point[1] + sign * 0.005], 18)
        path[:, 1] -= 0.035 * np.sin(np.linspace(0, np.pi, len(path)))
        front.patch(path, path - [0, 0.014], CLOTH, 0.007)
    eyelet(front, *point, 0.017, 0.013)


def decorate(front, y, style, piece):
    """Keep the middle of the ringer, raglan and short tee clear for the selected print."""
    if style == "tie":
        bow_tie(front, y)
    elif style == "carmen":
        for side in (-1, 1):
            end = [side * 0.024, y - 0.156 + side * 0.011]
            front.tape(line([0, y - 0.078], end, 8), 0.007, BAND, 0.006)
            front.button(*end, 0.006, 0.009)
    elif style == "mandarin":
        mandarin(front, y)
    elif style == "diagonal":
        diagonal(front, y)
    elif style == "fringe":
        volume.fringe(front.shell, piece, y)
        for side in (-1, 1):
            eyelet(front, side * 0.100, y - 0.087, 0.010)
    elif style == "lace":
        for i in range(5):
            front.button(0, y - 0.136 - 0.036 * i, 0.005)
    elif style == "polo":
        collars.collar(front.shell, y, style)
        placket(front, y - 0.084, y - 0.158, 2)
    elif style == "henley":
        placket(front, y - 0.060, y - 0.208, 4)
    elif style == "candy":
        for side in (-1, 1):
            loop = line([0.088 + side * 0.002, y - 0.056], [0.088 + side * 0.023, y - 0.047], 4)
            front.patch(loop, loop + [0, -0.021], BAND, 0.008)
            tail = line([0.088 + side * 0.005, y - 0.066], [0.088 + side * 0.016, y - 0.093], 4)
            front.tape(tail, 0.009, BAND, 0.007)
        front.button(0.088, y - 0.066, 0.008, 0.011)

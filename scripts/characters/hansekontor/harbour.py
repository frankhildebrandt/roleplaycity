"""Schottmaß · watch sweater, sailor's square, canvas smock and boat neck."""

import numpy as np

from needlework import FACING, applique, piping
from tops.cuts import Cut
from tops.facings import knot
from underwear.panels import BAND, BUTTON, CLOTH, STITCH
from underwear.shifts import WAFFLE

from .collars import leaf, upright
from .details import gauge
from .pattern import Shirt


def welts(piece):
    """Press the heavy knit against a deep rib and puff it out just above that join."""
    v = piece.values
    side = abs(v["x"])
    shirt = np.clip((204 - side) / 42, 0, 1)
    bulge = 0.008 * np.exp(-((v["hem"] - 66) / 34)**2)
    v["outer"] += (shirt * bulge)[:, None] * v["clothNormal"]
    piece.cut(np.maximum(v["hem"] - 42, side - 207), BAND)
    piece.cut(np.maximum(-v["y"] - 81 + 0.17 * abs(v["x"]), abs(v["x"]) - 196), WAFFLE)


def watch(front, back):
    """Roll a wool neck double and stop the shoulder rib with short horizontal tacks."""
    upright(front, 64, rolled=True)
    for panel in (front, back):
        for side in (-1, 1):
            panel.tape([(side * 114, 55), (side * 170, 45)], 5, BAND, 2.4)
    gauge(front, -83, 130, 0.6)


def bib(piece):
    """Continue the two front bands over the shoulder and square off the back panel."""
    v = piece.values
    piece.cut(np.maximum(-v["y"] - 19, abs(v["x"]) - 135), BAND)


def square(front, back):
    """Lay the sailor collar over a square canvas bib, with tied ends over the V."""
    t = np.linspace(0, 1, 13)
    for side in (-1, 1):
        inside = np.column_stack((side * (98 - 89 * t), 126 * t - 8))
        outside = np.column_stack((side * (146 - 121 * t + 5 * np.sin(np.pi * t)), 126 * t - 8))
        applique(front, inside, outside, BAND, 4.0, 5)
        for width in (0.32, 0.72):
            front.tape(inside + width * (outside - inside), 3.5, FACING, 6.0)
    y = np.linspace(13, 135, 11)
    span = 122 - 34 * np.maximum(0, 1 - y / 71)
    a, b = np.column_stack((-span, y)), np.column_stack((span, y))
    applique(back, a, b, BAND, 4.1, 15)
    for width, drop in ((112, 125), (101, 114)):
        back.tape([(-width, 58), (-width, drop), (width, drop), (width, 58)], 4, FACING, 6)
    for side in (-1, 1):
        path = [(side * 8, 119), (side * 25, 139), (side * 22, 193 + side * 8)]
        piping(front, path, 18, FACING, 6)
    knot(front.surface, front.xy((0, 122)), 1.45, 0.008)


def canvas(piece):
    """Release the body below a raglan shoulder, gathering the extra width into the elbow."""
    v = piece.values
    shoulder = 84 - abs(v["x"]) - 0.74 * v["y"]
    piece.cut(np.maximum(shoulder, -v["y"] - 214), FACING)


def docker(front, back):
    """Set a wide hand warmer below the short throat slit and leave both sides open."""
    leaf(front, back, 29, 66, 96, rise=18)
    front.tape([(-18, 104), (18, 104)], 9, BAND, 2.6)
    front.stud(11, 104, 5, 3.8)
    y = np.linspace(234, 376, 12)
    half = np.interp(y, [234, 254, 314, 376], [62, 70, 127, 131])
    a, b = np.column_stack((-half, y)), np.column_stack((half, y))
    applique(front, a, b, CLOTH, 4.3, 17)
    for edge in (a, b):
        front.tape(edge[1:8], 13, BAND, 6.5)
    front.tape([a[0], b[0]], 3, STITCH, 6.4)
    gauge(back, 0, 107, 1.24)


def horizon(piece):
    """Let the stripe curve from one sleeve to the other under the raised boat neckline."""
    v = piece.values
    piece.seam(-v["y"] - 66 + 0.00036 * v["x"]**2, 29, BAND)


def boat(front, back):
    """Reinforce one shoulder with a narrow button tab above the body stripe."""
    front.tape([(-156, 17), (-102, 27)], 18, FACING, 3.6)
    for i in range(3):
        front.stud(-148 + i * 19, 19 + 3 * i, 4.2, 4.6)
    for i in range(3):
        back.tape([(-19 + 8 * i, 337 + 14 * i), (19, 337 + 14 * i)], 6, BUTTON, 2)


SHIRTS = {
    76: Shirt(Cut("watch", 440, -28, -34, 72, 0, 1.88, 14, 0, 0), 59, 12, watch, welts, 13),
    77: Shirt(Cut("lapel", 453, 111, -18, 88, 0, 1.71, 13, 17, 9), 42, 16, square, bib, gather=8),
    78: Shirt(Cut("polo", 446, 91, -15, 80, 0, 1.14, 15, 10, 13), 27, 16, docker, canvas, 16),
    79: Shirt(Cut("boat", 454, 13, 18, 118, 0, 1.56, 10, 8, 8), 18, 13, boat, horizon),
}

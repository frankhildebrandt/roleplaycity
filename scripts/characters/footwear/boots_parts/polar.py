"""Quilted snow boot with a rolled fleece rim and a cord harness."""

import numpy as np

from footwear import ACCENT, GUM, LIGHT, SHADE, SOLE, THREAD

from .shaft import Shaft
from .trim import quarter, toe_cap, treads


def fleece(boot):
    """Vary the turn of the fleece at the lower fold, keeping the top edge seated."""
    rings = []
    for y, lift, depth in ((207, 0, 0), (211, 5, 5), (219, 8, 3), (243, 7, 2), (251, 0, 0)):
        ring = boot.ring(y, lift)
        ring[:, 1] += depth * np.cos(8 * boot.angles + 0.3)
        rings.append(ring)
    boot.shoe.loft(LIGHT, rings, caps=False)


def polar(s):
    s.sole(height=32, width=1.13, rim=GUM)
    s.upper(collar=114, throat=127, toe=51)
    boot = Shaft(s, [(128, 10), (138, 14), (150, 8), (165, 15), (181, 9),
                     (195, 15), (207, 8), (222, 11), (243, 9), (251, 10)])
    fleece(boot)
    boot.band(ACCENT, (115, 0), (118, 4), (129, 4), (132, 0))
    quarter(s, SHADE, [(5, 0, 22), (14, 0, 34), (34, 0, 40), (65, 0, 25),
                       (94, 0, 19), (138, 0, 13), (175, 0, 17), (205, 0, 23), (220, 0, 31)])
    toe_cap(s, 217, SHADE)
    treads(s, (22, 48, 74, 100, 128, 155, 182, 209, 236), 12, SOLE)
    for side in (-1, 1):
        boot.panel(ACCENT, [(y, side * 46, side * 67) for y in boot.levels[1:-3]], 4, 3)
        for base in (135, 167):
            points = [boot.at(base + 32 * t, side * (55 - 110 * t),
                              6 + (5 if side > 0 else 0) * np.sin(np.pi * t))
                      for t in np.linspace(0, 1, 9)]
            s.tube(THREAD, points, 3.2, 5)
        for y in (135, 167, 199):
            boot.panel(SHADE, [(h, side * 48, side * 61) for h in (y - 6, y + 6)], 3, 10)
    boot.panel(ACCENT, [(139, 94, 98), (151, 74, 118), (165, 68, 124),
                        (181, 74, 118), (193, 94, 98)], 6, 3)
    for i in range(3):
        a = i * np.pi / 3
        s.tube(LIGHT, [boot.at(165 + t * np.cos(a), 96 + t * np.sin(a), 5)
                       for t in (-18, -9, 0, 9, 18)], 2.2, 4)

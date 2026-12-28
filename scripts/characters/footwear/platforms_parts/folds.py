"""Folded leather and a spiral wrap over sculpted block heels."""

from math import cos, sin

import numpy as np

from footwear import ACCENT, GOLD, MAIN, METAL, SHADE, SOLE

from .heels import block
from .upper import Boot


def storm(s):
    """Fold a loose lapel over the ankle and button the low corner at the side."""
    s.sole(height=17, heel=62, width=1.02, toe=12, style="custom", rim=SHADE)
    block(s, SOLE, (0, 39, 31, 24), (5, 39, 32, 25))
    block(s, MAIN, (5, 39, 32, 25), (11, 42, 28, 19), (23, 49, 22, 14),
          (35, 54, 19, 13), (46, 53, 20, 16), (56, 48, 27, 24), (63, 43, 32, 34))
    block(s, GOLD, (5, 39, 32, 25), (9, 41, 30, 22))
    boot = Boot(s, 127, 41, [(148, 4), (172, 4), (191, 6), (199, 6)], lambda a: 10 * cos(a))

    def fold(t, lift):
        points = []
        for a in boot.angles:
            length = 40 + 19 * sin(a) - 6 * cos(2 * a)
            roll = 2.8 * cos(3 * a + 3 * t) * sin(np.pi * t)
            points.append(boot.at(boot.top - t * length, np.rad2deg(a), lift + roll))
        return np.array(points)

    rim = fold(1, 10)
    s.loft(ACCENT, [rim, fold(0.76, 11), fold(0.48, 9), fold(0.24, 6),
                    fold(0.06, 5), fold(0, 3), fold(0, -1)], caps=False)
    s.loft(SHADE, [fold(1, 0), rim], caps=False)
    s.tube(GOLD, np.vstack((rim, rim[0])), 1.6, 5)
    s.tube(GOLD, [boot.at(156, 90, d) for d in (3, 15)], 10, 12)
    s.tube(MAIN, [boot.at(156, 90, d) for d in (12, 17)], 6, 10)


def spiral(s):
    """Continue the twist of the square heel with a broad wrap over the vamp."""
    s.sole(height=18, heel=68, width=1.01, toe=21, style="custom", rim=SHADE)
    block(s, SOLE, (0, 44, 26, 19), (5, 44, 28, 21))
    rings = block(s, ACCENT, (5, 44, 28, 21), (11, 44, 27, 20), (20, 44, 25, 17),
                  (30, 44, 25, 16), (40, 44, 26, 16), (50, 44, 28, 17),
                  (59, 44, 30, 21), (69, 44, 34, 28), power=0.32, twist=84)
    for corner in (2, 6, 10, 14):
        s.tube(METAL, rings[:, corner], 1.6, 5)
    boot = Boot(s, 134, 39, [(144, 2.5), (154, 3), (170, 2), (185, 3), (197, 4)],
                lambda a: 11 * sin(a) - 8 * cos(a))
    sweep = [(-5, 0.1, 0.5), (-4, 1, 2.4), (-3, 2.3, 4.3), (-2, 3.3, 5.2),
             (-1, 4, 5.8), (0, 4.6, 6.4), (1, 5.1, 7.1), (2, 5.6, 7.7),
             (3, 6, 8.3), (4, 6.4, 8.8), (5, 6.9, 9.4), (6, 7.2, 10)]
    for j in range(7, 25):
        low = np.interp(j, [6, 16, 22, 24], [7.2, 9, 11.08, 11.44])
        high = np.interp(j, [6, 9, 24], [10, 10.96, 13.38])
        sweep.append((j, low, high))
    sweep.extend([(25, 11.8, 13.52), (26, 12.35, 13.72), (27, 13, 13.86), (28, 13.66, 13.94)])
    boot.panel_on_vamp(ACCENT, sweep, 3)
    s.tube(METAL, [boot.point(high, j, 2.8) for j, _, high in sweep], 1.45, 5)
    boot.band(ACCENT, (190, 0), (193, 3), (197, 2.5), (197, -1))

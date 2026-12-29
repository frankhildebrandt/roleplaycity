"""A plain stiletto, a contrasting sail panel and a high rear-laced platform."""

from math import cos, sin

import numpy as np

from footwear import ACCENT, GOLD, MAIN, METAL, SHADE, SOLE
from footwear.boots_parts.trim import toe_arc
from footwear.extra_parts.heels import stack

from .drape import crease
from .shaft import Overknee, button, seam


def stillwasser(s):
    """Keep the ankle, pointed toe and thigh in one uninterrupted leather surface."""
    s.sole(height=6, heel=92, width=0.94, toe=43, style="custom", rim=ACCENT)
    a = np.arange(14) * np.pi / 7

    def heel(y, x, z, center):
        return np.c_[x * np.sin(a), np.full_like(a, y), center + z * np.cos(a)]

    tip = heel(5, 4.5, 5, 19)
    s.loft(SOLE, [heel(0, 4.5, 5, 19), tip])
    s.loft(MAIN, [tip, heel(54, 5, 6, 20), heel(72, 7, 9, 22), heel(82, 12, 16, 26),
                  heel(89, 21, 26, 32), heel(93, 28, 35, 38)])

    def leather(y, a, extra):
        arch = 3.2 * crease(y, a, 262, 1.4, -18, 10)
        knee = 3.8 * crease(y, a, 519, 2.5, 23, 12) + 2.7 * crease(y, a, 561, 1.8, 24, 10)
        return y, max(-1, extra + arch + knee)

    profile = [(163, 2), (192, 5), (216, 7), (240, 6), (255, 4), (267, 3), (280, 1),
               (310, 0), (470, 0), (494, 1), (506, 1), (520, 1), (532, 1), (544, 1),
               (556, 1), (568, 1), (580, 1), (600, 0), (652, 0), (700, 1), (721, 1)]
    boot = Overknee(s, profile, lambda angle: 8 * cos(angle), leather,
                    collar=141, throat=122, toe=30)
    boot.band(MAIN, (715, 0), (718, 1), (721, 0))
    seam(boot, SHADE, 163, 718, lambda y: 180, 1, 0.9)


def segelliek(s):
    """Sweep a single contrasting sail panel from the arch to a thin slanted hem."""
    s.sole(height=8, heel=81, width=0.95, toe=35, style="stiletto", rim=SHADE)
    boot = Overknee(s, [(163, 3), (190, 5), (219, 6), (245, 5), (290, 0), (600, 0),
                        (655, 1), (695, 0), (709, 1)],
                    lambda a: 23 * cos(a - 0.6),
                    collar=145, throat=119, toe=32)
    boot.band(ACCENT, (694, 0), (699, 2), (707, 2), (709, 0))
    rows = []
    for y in boot.levels:
        t = (y - s.rise) / (boot.top - s.rise)
        edge = 135 - 79 * t
        rows.append((y, edge, edge + 6 + 27 * sin(np.pi * t) ** 2))
    boot.panel(ACCENT, rows, 6, 2)
    seam(boot, GOLD, 150, 697, lambda y: 134 - 79 * (y - s.rise) / (boot.top - s.rise), 1.3, 3)
    seam(boot, SHADE, 163, 694, lambda y: 180, 1.4)
    s.grid(SHADE, [toe_arc(s, z, 1.3, 35) for z in (223, 229)])


def corset(boot, levels):
    """Cross two ribbons down a back opening with a pair of flanking metal stays."""
    s = boot.shoe
    boot.panel(SHADE, [(y, 148, 212) for y in levels], 7, 2.5)
    for angle in (149, 211):
        seam(boot, METAL, levels[0], levels[-1], lambda y: angle, 1.6, 4)
    for y in levels:
        for angle in (159, 201):
            s.tube(METAL, [boot.at(y, angle, d) for d in (1, 5)], 5, 7)
    for lower, upper in zip(levels, levels[1:]):
        for side in (-1, 1):
            path = []
            for t in np.linspace(0, 1, 7):
                angle = 180 + side * (42 * t - 21)
                lift = 5 + (6 if side > 0 else 0) * sin(np.pi * t)
                path.append(boot.at(lower + t * (upper - lower), angle, lift))
            s.tube(ACCENT, path, 2.9, 5)


def nachtfaehre(s):
    """Balance a laced thigh boot on a fluted hourglass and a two-tone platform."""
    s.sole(height=32, heel=73, width=1.025, toe=12, style="custom", rim=ACCENT)
    stack(s, SOLE, (0, 19, 20), (5, 20, 21))
    stack(s, MAIN, (5, 20, 21), (16, 14, 13), (31, 10, 10), (48, 13, 14),
          (67, 24, 28), (74, 30, 34), flutes=0.19)
    stack(s, GOLD, (26, 12, 12), (31, 12, 12), (36, 12, 12))
    boot = Overknee(s, [(164, 3), (186, 5), (208, 7), (232, 7), (248, 5), (340, 1), (500, 0),
                        (625, 2), (655, 3), (685, 2), (708, 4)],
                    lambda a: 11 * cos(a) - 21 * cos(2 * a) - 9 * max(0, -cos(a)) ** 6,
                    collar=146, throat=119, toe=36)
    boot.band(SHADE, (663, 0), (672, 4), (702, 4), (708, 0))
    boot.band(GOLD, (701, 5), (705, 5))
    corset(boot, [213, 258, 301, 343, 385, 425, 463])
    corset(boot, [593, 621, 647, 670, 695])
    for sign in (-1, 1):
        rows = []
        for y in boot.levels:
            if y > 345:
                break
            a = np.interp(y, [146, 232, 340], [98, 74, 90])
            w = np.interp(y, [146, 232, 340], [4, 17, 2])
            rows.append((y, sign * (a - w), sign * (a + w)))
        boot.panel(ACCENT, rows, 5, 3)
    button(boot, 232, 74, 4, GOLD, 7)
    s.grid(SHADE, [toe_arc(s, z, 1.8, 31) for z in (194, 215)])
    s.tube(GOLD, toe_arc(s, 217, 2, 31), 1.5, 5)

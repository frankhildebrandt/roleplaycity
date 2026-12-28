"""Deep cleats, pointed arches and a padded snow collar."""

from math import cos, sin

import numpy as np

from footwear import ACCENT, GUM, LINING, MAIN, METAL, SHADE, SOLE
from footwear.boots_parts.trim import tab

from .heels import arch
from .soles import platform
from .upper import Boot


def cord(boot):
    """Cross the laces at separate depths over a continuous padded tongue."""
    s = boot.shoe
    holes = [(6.2, 1.1, 0), (7.5, 1.4, 0), (8.5, 1.9, 0),
             (9.35, 2.3, 0), (10.4, 2.6, 1), (11.4, 2.6, 6)]
    steps = np.linspace(-1, 1, 7)
    s.grid(LINING, [[boot.point(i, (j + 0.58) * t, h + 2.5) for t in steps] for i, j, h in holes])
    s.tube(ACCENT, [boot.point(6.2, 1.1 * t, 4.8) for t in steps], 2.8, 5)
    for i, j, h in holes:
        for side in (-1, 1):
            s.tube(METAL, [boot.point(i, side * j, d + h) for d in (0, 5)], 5.2, 8)
    for (i, j, h), (k, width, end) in zip(holes, holes[1:]):
        for sign in (-1, 1):
            path = []
            for t in np.linspace(0, 1, 7):
                lift = 4.5 + h + (end - h) * t + (4 + sign * 2.7) * sin(np.pi * t)
                path.append(boot.point(i + (k - i) * t, sign * (j - (j + width) * t), lift))
            s.tube(ACCENT, path, 2.8, 5)


def piles(s):
    """Sink a guard and a padded tongue into a pair of tall split tread blocks."""
    tread = [(0, 8), (9, 0), (33, 0), (37, 10), (43, 10), (47, 0), (77, 0),
             (86, 5), (95, 34), (101, 39), (130, 32), (140, 27), (149, 3), (155, 0),
             (177, 0), (181, 11), (187, 11), (191, 0), (215, 0), (219, 10), (225, 10),
             (229, 0), (250, 0), (275, 6)]
    platform(s, 49, 18, 1.075, 5, tread, [(SOLE, 0.57, 1.045), (SHADE, 0.88, 1.01),
                                          (ACCENT, 0.94, 1.02)])
    boot = Boot(s, 124, 48, [(144, 5), (160, 6), (176, 7), (187, 6)], lambda a: 18 * cos(a))
    boot.band(SHADE, (154, 0), (161, 5), (174, 7), (183, 5), (187, 0))
    tab(boot, 180)
    cap = [(i, 0, depth) for i, depth in enumerate((0.3, 1.3, 2, 3, 3.8, 4, 3.8, 3, 2, 1.3, 0.3), -5)]
    boot.panel_on_vamp(SOLE, cap, 2.4)
    cord(boot)


def gable(s):
    """Carry the hollow heel's pointed arch up into the ankle and wingtip."""
    s.sole(height=24, heel=65, width=0.99, toe=27, style="custom", rim=SOLE)
    arch(s)
    boot = Boot(s, 137, 37, [(156, 3), (174, 4), (194, 5), (208, 6)],
                lambda a: 16 * abs(sin(a)) ** 6 - 20 * abs(cos(a)) ** 2)
    boot.band(SHADE, (183, 0), (188, 2), (205, 3), (208, 0))
    wing = [0.2, 2, 3.1, 3.4, 4.4, 5.5, 4.4, 3.4, 3.1, 2, 0.2]
    boot.panel_on_vamp(ACCENT, [(j, 0, h) for j, h in enumerate(wing, -5)], 2.1)
    s.tube(METAL, [boot.point(h, j, 1.7) for j, h in enumerate(wing, -5)], 1.5, 6)
    for side in (-1, 1):
        center = side * 90
        lancet = [(138, 5), (156, 24), (174, 25), (191, 14), (204, 2)]
        boot.panel(ACCENT, [(y, center - w, center + w) for y, w in lancet], 6, 3.8)
        for sign in (-1, 1):
            s.tube(METAL, [boot.at(y, center + sign * w, 4) for y, w in lancet], 1.7, 5)
        for y in (159, 177):
            s.tube(METAL, [boot.at(y, center, d) for d in (3, 7)], 3.6, 8)


def puffer(s):
    """Quilt the collar and cinch a short insulated boot with a drawcord."""
    tread = [(0, 15), (4, 7), (10, 2.6), (14, 0), (70, 0), (84, 3), (100, 8),
             (120, 10), (143, 6), (163, 1), (179, 0), (218, 0), (252, 1), (269, 4)]
    platform(s, 47, 12, 1.09, -1, tread, [(GUM, 0.18, 1.055), (SHADE, 0.27, 1.08),
                                          (SHADE, 0.59, 1.09), (SHADE, 0.86, 1.04)])
    boot = Boot(s, 113, 51, [(128, 6), (143, 8), (158, 9), (171, 10)], lambda a: -7 * cos(a))
    for depth, radius in ((4.7, 5), (6.6, 7)):
        seam = [boot.point(depth * (1 - (j / radius) ** 2), j, 0.4)
                for j in np.linspace(-radius, radius, 4 * radius + 1)]
        s.tube(SHADE, seam, 1.45, 5)
    for y in (115, 141):
        boot.band(MAIN, (y, 0), (y + 4, 6), (y + 11, 10), (y + 18, 9), (y + 24, 5), (y + 26, 0))
    boot.band(ACCENT, (161, 0), (166, 6), (171, 6), (171, 0))
    boot.band(LINING, (136, 4), (139, 6), (142, 6), (145, 4))
    s.tube(ACCENT, [boot.at(140, a, 7) for a in range(0, 361, 15)], 2.1, 5)
    for angle in (50, 64):
        s.tube(LINING, [boot.at(140, angle, d) for d in (3, 12)], 5.8, 8)
    loop = [(140, 50, 10), (132, 51, 14), (119, 60, 15), (118, 72, 15), (128, 71, 13), (140, 64, 10)]
    s.tube(ACCENT, [boot.at(*p) for p in loop], 2.5, 6)

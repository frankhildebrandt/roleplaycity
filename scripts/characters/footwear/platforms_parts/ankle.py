"""Asymmetric leather, round cutwork and a ribbed stretch boot."""

from math import cos, sin

import numpy as np

from footwear import ACCENT, MAIN, METAL, SHADE, SOLE
from .heels import block, porthole as ring_heel
from .soles import platform
from .upper import Boot


def slant(s):
    """Pitch the heel forward to echo the oblique toe seam and the folded collar."""
    s.sole(height=15, heel=53, width=1.01, toe=18, style="custom", rim=SHADE)
    block(s, SOLE, (0, 57, 28, 24), (5, 56, 30, 25))
    block(s, ACCENT, (5, 56, 30, 25), (9, 55, 30, 25), (49, 40, 32, 30), (54, 41, 32, 33))
    block(s, METAL, (8, 55, 30.6, 25.8), (11, 54, 30.6, 26))
    boot = Boot(s, 125, 40, [(151, 3), (170, 4), (186, 6), (199, 9)], lambda a: 23 * sin(a) - 13 * cos(a))
    boot.band(ACCENT, (166, 0), (170, 3), (186, 5), (198, 5), (199, 0))
    seam = [(j, depth) for j, depth in enumerate((0.2, 1, 2.4, 3.2, 4, 4.6, 5, 5, 4.7, 4, 3, 1.8, 0.3), -5)]
    boot.panel_on_vamp(ACCENT, [(j, 0, depth) for j, depth in seam])
    s.tube(METAL, [boot.point(depth, j, 1.6) for j, depth in seam], 1.45, 5)
    line = [(134, 133), (151, 114), (170, 93), (186, 70), (197, 50)]
    boot.panel(SHADE, [(y, a - 10, a + 10) for y, a in line], 4, 6)
    s.tube(METAL, [boot.at(y, a, 7) for y, a in line], 2.2, 6)
    s.tube(METAL, [boot.at(190, 64, h) for h in (4, 12)], 4, 8)
    s.tube(METAL, [boot.at(y, a, 11) for y, a in ((190, 64), (181, 65), (173, 66))], 2.8, 5)


def porthole(s):
    """Repeat the pierced heel in a round clasp above a curved heel counter."""
    s.sole(height=22, heel=66, width=1.025, toe=4, style="custom", rim=SHADE)
    ring_heel(s)
    boot = Boot(s, 137, 45, [(165, 4), (185, 3), (202, 5)], lambda a: 8 * cos(2 * a))
    boot.band(SHADE, (193, 0), (196, 3), (202, 0))
    boot.panel_on_vamp(SHADE, [(j, 0, 7 - 0.38 * (j - 16) ** 2) for j in range(12, 21)])
    for a in (90, -90):
        boot.panel(ACCENT, [(148, a - 24, a + 24), (165, a - 27, a + 27),
                            (185, a - 19, a + 19), (197, a - 15, a + 15)], 6, 2)
    eye = np.linspace(0, 2 * np.pi, 17)
    s.tube(METAL, [boot.at(170 + 12 * cos(t), 90 + 14 * sin(t), 4.5) for t in eye], 2.8)
    s.tube(SHADE, [boot.at(170, 90, h) for h in (2, 5)], 7.3, 12)


def tide(s):
    """Cut a rolling wave under a rib-knit ankle and continue it up the sides."""
    wave = [(0, 10), (6, 4), (16, 0), (49, 0), (68, 3), (86, 13), (101, 24),
            (116, 28), (132, 25), (145, 17), (160, 6), (173, 1.5), (183, 0), (218, 0)]
    platform(s, 43, 24, 1.065, 4, wave,
             [(SOLE, 0.22, 1.02), (ACCENT, 0.47, 1.035), (MAIN, 0.91, 1.015)])
    boot = Boot(s, 125, 44, [(151, 4), (172, 2), (187, 3), (205, 4)], lambda a: 8 * cos(a))
    for a in np.arange(32) * 11.25:
        s.grid(SHADE, [[boot.at(y, a + da, lift) for da, lift in ((-4, 0.4), (0, 2.7), (4, 0.4))]
                       for y in (138, 151, 172, 187, 202)])
    boot.band(ACCENT, (194, 0), (197, 3), (203, 3), (205, 0))
    columns = np.linspace(2, 14, 25)
    center = 1.4 + 0.06 * columns + np.cos((columns - 4.1) * np.pi / 3.3)
    span = 0.1 + 0.55 * np.sin((columns - 2) * np.pi / 12) ** 0.45
    for side in (-1, 1):
        boot.panel_on_vamp(ACCENT, list(zip(side * columns, center - span, center + span)))

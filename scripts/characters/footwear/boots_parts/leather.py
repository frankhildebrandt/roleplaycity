"""Elastic gores, inlaid western leather, dressage cuffs and zipped ankle boots."""

from math import cos, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LINING, SHADE, THREAD

from .shaft import Shaft
from .trim import buckle, quarter, tab, toe_arc


def gore(boot, side):
    """Sink a U-shaped elastic insert past the ankle seam into the quarter."""
    s = boot.shoe
    u = np.linspace(-1, 1, 9)

    def rib(t, lift):
        a = side * (90 + 33 * t)
        z = boot.at(s.rise, a, 0)[2]
        y = 63 + 18 * t * t
        low = [s.side(z, y, side) + side * lift, y, z]
        return [low, *(boot.at(h, a, lift) for h in boot.levels)]

    s.grid(LINING, [rib(t, 1.7) for t in u])
    for t in u[1:-1]:
        role = ACCENT if abs(t) == 0.75 else SHADE
        s.grid(role, [rib(t - 0.045, 2.8), rib(t + 0.045, 2.8)])
    seam = rib(-1, 3)[:0:-1] + [rib(t, 3)[0] for t in u] + rib(1, 3)[1:]
    s.tube(THREAD, seam, 1.3, 4)


def chelsea(s):
    s.sole(height=14, heel=22, width=0.98, toe=10, style="block", rim=GUM)
    s.upper(collar=99, throat=115, toe=39)
    boot = Shaft(s, [(119, 1), (149, 2), (181, 3)], crown=lambda a: 5 * cos(a) ** 2)
    for side in (-1, 1):
        gore(boot, side)
    boot.panel(SHADE, [(y, 168, 192) for y in boot.levels], 3)
    tab(boot, 180)


def western(s):
    s.sole(height=12, heel=39, width=0.97, toe=31, style="block", rim=GUM)
    s.upper(collar=121, throat=118, toe=38)
    boot = Shaft(s, [(140, 3), (170, 6), (199, 11), (229, 13), (266, 12), (309, 13)],
                 crown=lambda a: -46 * abs(cos(a)) ** 3)
    boot.band(ACCENT, (278, 0), (282, 2), (307, 2), (309, 0))
    boot.band(THREAD, (284, 2.8), (288, 2.8))
    for side in (-1, 1):
        center = side * 90
        tab(boot, center)
        boot.panel(SHADE, [(y, center - w, center + w) for y, w in
                           ((129, 3), (168, 23), (194, 17), (215, 8), (242, 3))])
        boot.panel(GOLD, [(y, center - w, center + w) for y, w in
                          ((153, 1), (177, 10), (200, 1))], 3, 3)
        for direction in (-1, 1):
            leaf = [(157, 2, 5), (176, 12, 31), (201, 22, 46), (227, 33, 54),
                    (249, 30, 43), (267, 19, 22)]
            boot.panel(ACCENT, [(y, center + direction * a, center + direction * b)
                                for y, a, b in leaf], 4, 2.4)
            path = [boot.at(y, center + direction * (a + b) / 2, 3.8) for y, a, b in leaf]
            s.tube(THREAD, path, 1.4, 4)
        flourish = [(0, 179), (10, 198), (25, 207), (34, 204), (36, 193), (28, 189), (23, 194)]
        s.tube(THREAD, [(side * x, s.top(z, side * x) + 1.4, z) for x, z in flourish], 1.4, 5)


def riding(s):
    s.sole(height=13, heel=21, width=0.99, toe=9, style="block", rim=GUM)
    s.upper(collar=112, throat=115, toe=39)
    boot = Shaft(s, [(127, 2), (145, 2), (180, 3), (215, 4), (260, 6),
                     (310, 8), (353, 9), (388, 12), (400, 12)],
                 crown=lambda a: 12 * sin(a) + 4 * cos(a))
    boot.band(ACCENT, (351, 0), (355, 3), (396, 3), (400, 0))
    boot.band(GOLD, (358, 4), (361, 4))
    boot.panel(SHADE, [(y, 169, 191) for y in boot.levels], 3, 3.5)
    boot.panel(THREAD, [(y, 178, 182) for y in (149, *boot.levels[3:])], 2, 4.5)
    for a in (67, 72):
        s.tube(SHADE, [boot.at(y, a) for y in boot.levels[:-2]], 1.4, 4)
    button = boot.at(377, 90, 2)
    s.tube(GOLD, [button, button + [5, 0, 0]], 7.5, 10)
    buckle(boot, 141, GOLD)
    s.grid(SHADE, [toe_arc(s, z, 1.2) for z in (198, 202)])
    s.grid(THREAD, [toe_arc(s, z, 1.4) for z in (205, 206.5)])


def ankle(s):
    s.sole(height=9, heel=74, width=0.95, toe=23, style="stiletto", rim=SHADE)
    s.upper(collar=151, throat=121, toe=37)
    boot = Shaft(s, [(163, 3), (177, 4), (197, 6), (221, 8)],
                 crown=lambda a: -22 * cos(a) - 6 * sin(a))
    boot.band(ACCENT, (194, 0), (199, 5), (215, 6), (221, 0))
    boot.band(GOLD, (212, 7), (215, 7))
    zipline = [(151, 105), (163, 95), (177, 85), (197, 72), (218, 59)]
    boot.panel(SHADE, [(y, a - 10, a + 10) for y, a in zipline], 3, 5.5)
    s.tube(GOLD, [boot.at(y, a, 7) for y, a in zipline], 2, 5)
    pin = boot.at(211, 64, 10)
    s.tube(GOLD, [boot.at(211, 64, 6), pin + [4, 0, 0]], 3.6)
    hoop = [pin + [4, 11 * (cos(a) - 1), 8 * sin(a)] for a in np.linspace(0, 2 * np.pi, 11)]
    s.tube(GOLD, hoop, 1.9, 5)
    quarter(s, ACCENT, [(9, 3, 23), (20, 4, 33), (40, 13, 40), (58, 23, 38), (80, 32, 35)], 2)
    s.tube(THREAD, toe_arc(s, 175, 1.6, sweep=34), 1.3, 4)

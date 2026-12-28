"""Strapped work leather, field riding boots and soft sewn moccasins."""

from math import cos, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.boots_parts.trim import facing, quarter, toe_arc
from footwear.geometry import unit

from .shaft import TallShaft
from .trim import apron, heel, piping


def harness(s):
    """Run three straps into each open ring, including the keeper sewn into the welt."""
    s.sole(height=15, heel=37, width=1.055, toe=18, style="custom", rim=SOLE)
    heel(s, [(0, 27, 28, 51), (6, 28, 29, 51), (31, 31, 33, 45), (38, 32, 35, 44)], GUM)
    s.upper(collar=119, throat=123, toe=44)
    boot = TallShaft(s, [(138, 5), (159, 7), (185, 10), (222, 13), (266, 12),
                         (308, 11), (337, 11)], crown=lambda a: 12 * cos(a) - 7 * cos(a) ** 2)
    boot.band(SHADE, (319, 0), (323, 3), (334, 3), (337, 0))
    boot.panel(SHADE, [(y, 166, 194) for y in boot.levels[3:]], 5, 2)
    for angle, rise in ((0, -13), (180, 15)):
        belt = [(143 + rise * cos(np.pi * t / 2), angle + 71 * t) for t in np.linspace(-1, 1, 15)]
        outer = np.array([[boot.at(y + dy, a, 3.8) for y, a in belt] for dy in (-11, 0, 11)])
        inset = np.array([boot.at(y, a, -1) - boot.at(y, a, 3.8) for y, a in belt])
        facing(s, ACCENT, outer, inset)
    for side in (-1, 1):
        across = np.linspace(-1, 1, 5)
        keeper = [[(s.side(z, y, side) + side * 3, y, z) for z in 65 + 12 * across]
                  for y in (s.bed(62), 78, 93)]
        keeper.extend([boot.at(y, side * (90 - t * 11), 4) for t in across] for y in (108, 119, 127))
        facing(s, ACCENT, keeper, [-side * 5, 0, 0])
        ring = [boot.at(143 + 19 * sin(a), side * (90 + 20 * cos(a)), 6)
                for a in np.linspace(0, 2 * np.pi, 17)]
        s.tube(METAL, ring, 3.5)
        for a in (55, 125):
            s.tube(METAL, [boot.at(143, side * a, d) for d in (2, 6)], 3.6, 8)


def field(s):
    """Shape a tall riding bow above a medial grip panel and a low laced instep."""
    s.sole(height=11, heel=24, width=0.985, toe=15, style="block", rim=SHADE)
    s.upper(collar=111, throat=118, toe=38)
    boot = TallShaft(s, [(129, 3), (149, 3), (174, 4), (203, 5), (232, 6), (263, 6),
                         (306, 8), (350, 11), (393, 13), (424, 13), (457, 12), (482, 12)],
                     crown=lambda a: 19 * sin(a) + 10 * cos(a) - 6 * cos(2 * a))
    grip = [(140, 16), (174, 25), (203, 22), (232, 18), (263, 21), (306, 29),
            (350, 41), (393, 49), (424, 50), (457, 40), (482, 23)]
    boot.panel(SHADE, [(y, -98 - w, -98 + w) for y, w in grip], 10, 2)
    boot.panel(SHADE, [(y, 169, 191) for y in boot.levels], 4)
    boot.panel(ACCENT, [(y, 176, 184) for y in boot.levels[2:]], 3, 2.8)
    bow = [(392, 122, 128), (407, 109, 146), (424, 92, 161), (441, 63, 170),
           (454, 34, 178), (466, 8, 182), (482, -25, 187)]
    boot.panel(ACCENT, bow, 18, 2.6)
    piping(boot, SHADE, 480, 2, 2.4)
    s.tube(GOLD, [boot.at(460, 92, d) for d in (1, 6)], 5.4, 10)
    boot.panel(LINING, [(132, 156, 204), (140, 150, 210), (144, 153, 207)], 8, 8)
    lace(boot, (173, 156, 139), (130, 156, 182), SHADE, GOLD)
    quarter(s, SHADE, [(5, 0, 24), (9, 0, 34), (13, 0, 41), (21, 0, 46),
                       (36, 0, 50), (45, 0, 49), (60, 0, 43), (70, 0, 36), (100, 0, 6)])
    for z in (198, 202):
        s.tube(SHADE, toe_arc(s, z, 1.1, sweep=11), 1.3, 5)


def toggle(boot, y):
    """Wrap a cord around the middle of a tapered wooden toggle."""
    s = boot.shoe
    boot.panel(SHADE, [(y - 10, -63, -49), (y, -68, -36), (y + 10, -63, -49)], 5, 5)
    line = [(-51, -5), (-25, -5), (0, -6), (16, -7), (23, -4), (26, 0),
            (23, 4), (16, 7), (0, 6), (-25, 5), (-51, 5)]
    s.tube(THREAD, [boot.at(y + dy, a, 7) for a, dy in line], 2.6)
    center = boot.at(y, 17, 10)
    u = np.linspace(0, 2 * np.pi, 8, endpoint=False)
    arc = np.c_[np.sin(u), np.zeros_like(u), np.cos(u)]
    s.loft(GUM, [center + r * arc + [0.3 * h, h, 0] for h, r in
                 ((-21, 3), (-16, 6), (-10, 6), (0, 4), (10, 6), (16, 6), (21, 3))])
    s.tube(ACCENT, [boot.at(y, a, d) for a, d in ((16, 5), (17, 15), (30, 12), (47, 7), (61, 2))], 3.6)


def saddle_stitch(s):
    """Keep the stitch length constant even on the steep sides of the raised toe seam."""
    path = apron(s, LINING, 3.5)
    for (x, y, z), tangent in zip(path[1:-1], np.gradient(path, axis=0)[1:-1]):
        normal = unit(np.array([s.top(z, x - 1) - s.top(z, x + 1), 2, s.top(z - 1, x) - s.top(z + 1, x)]))
        across = unit(np.cross(tangent, normal))
        center = np.array([x, y - 2, z])
        stitch = [center + 7 * t * across + 5.7 * (1 - t * t) * normal for t in (-1, -0.5, 0, 0.5, 1)]
        s.tube(LIGHT, stitch, 1.4, 4)


def moccasin(s):
    """Bind the high blanket tongue to a wide moccasin with a rolled fleece edge."""
    s.sole(height=17, width=1.10, toe=2, role=GUM, rim=LINING)
    s.upper(collar=101, throat=121, toe=53)
    boot = TallShaft(s, [(119, 5), (144, 8), (181, 11), (213, 11), (249, 12),
                         (277, 14), (309, 16)], crown=lambda a: 25 * cos(a) ** 5)
    boot.band(LIGHT, (269, 0), (274, 7), (284, 11), (299, 11), (307, 7), (309, -3))
    boot.panel(ACCENT, [(y, -36, 36) for y in boot.levels], 9, 3)
    for side in (-1, 1):
        path = [boot.at(y, side * 36, 4) for y in boot.levels]
        s.tube(LINING, path, 3)
    for y in (166, 227):
        toggle(boot, y)
    saddle_stitch(s)

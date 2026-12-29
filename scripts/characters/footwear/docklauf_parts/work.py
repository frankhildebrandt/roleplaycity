"""Gusskai work footwear. Five different ways to cover the ankle and forefoot."""

from math import cos, sin, pi

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.boots_parts.trim import facing
from footwear.geometry import unit
from footwear.summer_parts.straps import band
from footwear.track_parts.sleeve import Sleeve
from footwear.track_parts.soles import lugs, sole

from .trim import heel_loop, rivet
from .upper import Upper


def trawler(s):
    """Cinch a soft gaiter above a tall rubber boot with a raised kick-off ledge."""
    sole(s, 22, 8, 1.075, 7, [(0, 4), (7, 0), (89, 0), (99, 9), (113, 9), (138, 0)],
         rubber=GUM, rim=LIGHT, belt=SHADE)
    u = Upper(s, 117, 123, 48)
    shaft = Sleeve(s, [(136, 6), (166, 9), (192, 12), (216, 12), (269, 12), (304, 13),
                       (323, 15), (335, 10), (350, 13), (362, 8)], lambda a: 8 * cos(a))
    u.cap(SHADE, 242, 57, thread=None)
    u.panel(SHADE, [(5, 28, 90), (13, 35, 90), (29, 47, 90), (85, 72, 90),
                    (153, 77, 90), (205, 64, 90)])
    s.box(SHADE, (1, 44, 1), (46, 11, 19))
    for y in (144, 158, 172):
        shaft.band(SHADE, (y - 4, -1), (y, 4), (y + 4, -1))
    shaft.band(ACCENT, (286, 0), (291, 3), (308, 3))
    shaft.band(LIGHT, (308, 3), (315, 3))
    shaft.band(ACCENT, (315, 3), (322, 3), (326, 0))
    shaft.band(SHADE, (347, 0), (358, 5), (362, 2))
    rivet(s, lambda h: shaft.at(353, 67, h), 8, ACCENT, 12)
    cord = [(353, 69, 7), (342, 72, 10), (321, 73, 9), (310, 69, 9),
            (309, 65, 9), (320, 63, 9), (342, 64, 10), (353, 65, 7)]
    s.tube(SOLE, [shaft.at(y, a, h) for y, a, h in cord], 2.5, 5)


def met_guard(s):
    """Overlap three pivoted plates on top of a low steelworker's boot."""
    sole(s, 29, 10, 1.115, 13, [(0, 8), (67, 8), (96, 19), (117, 19), (139, 8)],
         rim=SOLE, flare=3)
    lugs(s, (19, 45, 70, 145, 171, 197, 223, 249, 269), 19, 10, role=SHADE)
    u = Upper(s, 118, 122, 54)
    shaft = Sleeve(s, [(136, 7), (150, 12), (169, 14), (186, 12)], lambda a: 8 * cos(a))
    shaft.bolster(SHADE, (137, 0), (149, 6), (171, 7), (186, 1))
    heel_loop(shaft)
    u.cap(SOLE, 219, 35, thread=None)
    for z, half in ((203, 47), (174, 53), (145, 58)):
        def plate(a, d, h):
            reach = 1 - (a / half)**2
            return u.arch(z + d + reach * 5, a, h + reach * (6 + d * 0.17) - 0.6)

        band(s, ACCENT, plate, np.linspace(-half, half, 13), 34, 4.5, 4)
        for side in (-1, 1):
            rivet(s, lambda h: plate(side * (half - 8), 0, h), 4.6, METAL, 6.5)
        s.tube(SHADE, [plate(a, 10, 5) for a in range(-36, 37, 9)], 1.8, 5)
    shaft.panel(ACCENT, [(119, -54, 54), (134, -38, 38), (150, -26, 26)], lift=4)
    shaft.band(LINING, (143, 0), (146, 7), (161, 7), (164, 0))


def logger(s):
    """Leave a climbing notch ahead of the high heel and cut a fringed false tongue."""
    sole(s, 20, 27, 1.05, 11, [(0, 8), (74, 8), (82, 29), (97, 30), (136, 10), (156, 8)],
         rim=LINING, belt=GUM)
    lugs(s, (14, 37, 60, 147, 168, 189, 210, 231, 252, 270), 17, 11, rake=6)
    u = Upper(s, 119, 122, 46)
    shaft = Sleeve(s, [(138, 6), (166, 7), (194, 7), (222, 8), (250, 8), (276, 9)],
                   lambda a: 12 * cos(a))
    for i in range(-3, 4):
        rows = [[u.arch(z + (6 if z == 211 and t == 0 else 0), 9 * (i + t), h)
                 for t in (-0.48, 0, 0.48)] for z, h in ((169, -1), (185, 3.6), (201, 5), (211, 3.5))]
        facing(s, ACCENT, rows, [0, -4, 0])
    lace(shaft, [183, 162, 141], [119, 138, 162, 187, 212, 237, 262], THREAD, GOLD)
    shaft.panel(SHADE, [(y, 167, 193) for y in shaft.levels], columns=3)
    shaft.band(LINING, (264, 0), (268, 3), (276, 3))
    heel_loop(shaft, MAIN)


def wedge(s):
    """Pinch the apron into a raised U seam and seat the boot on a continuous pale wedge."""
    s.sole(height=24, heel=11, width=1.07, toe=1, style="wedge", role=LIGHT, rim=LIGHT)
    u = Upper(s, 115, 121, 51)
    shaft = Sleeve(s, [(131, 6), (151, 6), (176, 7), (202, 7), (222, 7)], lambda a: 7 * cos(a))
    shaft.band(LINING, (213, 0), (217, 3), (222, 2))
    u.counter(SHADE, [(14, 10, 90), (32, 18, 89), (58, 36, 90), (82, 82, 88)], 4)
    plug = [(159, 28), (180, 39), (199, 44), (221, 44), (234, 40), (244, 30), (251, 17), (253, 4)]
    rim = [[u.arch(z, a, 3.4) for a in np.linspace(-span, span, 9)] for z, span in plug]
    facing(s, MAIN, rim, [0, -7, 0])
    line = np.vstack(([row[0] for row in rim], [row[-1] for row in reversed(rim)]))
    s.tube(ACCENT, line, 3.2, 6)
    s.tube(THREAD, line + [0, 3, 0], 1.3, 4)
    lace(shaft, [167, 145], [115, 137, 158, 180, 202], LIGHT, METAL)


def dial(s):
    """Reel a single wire through three pairs of guides into a knurled rotary closure."""
    sole(s, 21, 7, 1.09, 6, [(0, 6), (12, 0), (70, 0), (86, 11), (119, 11), (141, 0),
                             (198, 0), (205, 7), (212, 0)], rubber=SOLE, rim=SHADE, flare=4)
    u = Upper(s, 104, 119, 47, back=8, scoop=13)
    u.roll(SHADE, 6)
    u.cap(SOLE, 238, 49, thread=None)
    u.panel(ACCENT, [(70, 80, 90), (95, 31, 86), (119, 16, 44), (150, 17, 33),
                     (185, 13, 35), (202, 32, 40)])
    for side in (-1, 1):
        for z in (131, 158, 184):
            s.tube(SOLE, [u.arch(z + d, side * 24, 4) for d in (-8, 8)], 4.5, 6)
        for z, end in ((131, 158), (158, 184)):
            cord = [u.arch(z + t * (end - z), side * (24 - 48*t), 5 + side * 1.6 * sin(t*pi))
                    for t in np.linspace(0, 1, 7)]
            s.tube(METAL, cord, 1.55, 5)
    s.tube(METAL, [u.arch(184, a, 4) for a in range(-24, 25, 8)], 1.55, 5)
    center = u.arch(134, 0, 2)
    normal = unit(np.cross([1, 0, 0], u.arch(130, 0) - u.arch(138, 0)))
    axis = np.cross(normal, [1, 0, 0])
    a = np.arange(20)[:, None] * pi / 10
    circle = np.cos(a) * [1, 0, 0] + np.sin(a) * axis
    teeth = circle * np.tile([15, 17], 10)[:, None]
    s.loft(SOLE, [center + r * circle + h * normal for r, h in ((20, -6), (19, 5), (15, 7))])
    s.loft(ACCENT, [center + h * normal + teeth for h in (6, 14)])
    s.tube(SOLE, [center + h * normal for h in (12, 15)], 9, 10)

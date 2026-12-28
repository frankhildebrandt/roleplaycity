"""Folded leather, relaxed pull-ons, dry sailing cuffs and walking gaiters."""

from math import cos, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.trim import quarter, tab, toe_arc, toe_cap, treads

from .shaft import TallShaft
from .trim import apron, contour, heel, piping


def turnover(s):
    """Fold a wide cuff back over itself with a low point over the outer calf."""
    s.sole(height=13, heel=31, toe=12, style="custom", rim=GUM)
    heel(s, [(0, 25, 28, 42), (5, 26, 29, 42), (25, 30, 34, 43), (32, 31, 36, 44)])
    s.upper(collar=114, throat=119, toe=40)
    boot = TallShaft(s, [(134, 4), (154, 4), (184, 6), (218, 8), (256, 9), (291, 9),
                         (322, 10), (346, 12), (356, 12)], crown=lambda a: 10 * cos(a) - 5 * sin(a))

    def fold(t, lift):
        return contour(boot, lambda a: 356 - t * (73 + 23 * sin(a) - 8 * cos(2 * a)), lift)

    s.loft(ACCENT, [fold(t, d) for t, d in ((1, -1), (1, 15), (0.97, 19), (0.90, 19),
                                           (0.56, 12), (0.16, 8), (0.04, 6), (0, 2), (0, -2))], caps=False)
    s.loft(SHADE, [fold(0.94, 19.5), fold(0.87, 19.5)], caps=False)
    boot.panel(ACCENT, [(196, 89, 92), (210, 78, 102), (234, 80, 100), (258, 81, 99)], 4, 3)
    s.tube(GOLD, [boot.at(218, 90, d) for d in (1, 6)], 5, 10)
    quarter(s, SHADE, [(5, 0, 20), (9, 0, 28), (13, 0, 34), (20, 0, 38), (32, 0, 41),
                       (45, 0, 40), (56, 0, 37), (65, 0, 32), (80, 0, 13), (94, 0, 2)])
    s.tube(THREAD, toe_arc(s, 196, 1.4, sweep=28), 1.4, 5)


def pull_on(s):
    """Let three soft leather folds sag between the two tall pull loops."""
    s.sole(height=19, heel=9, width=1.04, toe=6, style="wedge", role=GUM, rim=SHADE)
    s.upper(collar=102, throat=120, toe=45)
    boot = TallShaft(s, [(122, 4), (145, 5), (172, 7), (195, 8), (225, 9), (251, 10),
                         (279, 13), (297, 14)], crown=lambda a: -22 * cos(a) ** 2 + 5 * sin(a))
    folds = [(116, 0, -1), (132, 5, 3), (141, 9, 9), (147, 9, 9), (157, 8, 3), (164, 6, 2),
             (178, -5, 8), (184, -9, 12), (190, -10, 11), (205, -6, 3), (211, -2, 3),
             (225, 7, 9), (231, 9, 10), (241, 9, 7), (259, 4, 2), (271, 0, -1)]
    s.loft(MAIN, [contour(boot, lambda a: y + tilt * cos(a) - 5 * sin(2 * a), lift)
                  for y, tilt, lift in folds], caps=False)
    boot.band(SHADE, (266, 0), (272, 3), (294, 3), (297, 0))
    piping(boot, ACCENT, 290, 3, 2.6)
    for angle in (-90, 90):
        tab(boot, angle)
    apron(s)


def sailing(s):
    """Seal the tall deck boot with a gathered storm collar and a drawcord lock."""
    s.sole(height=22, width=1.06, toe=3, role=LIGHT, rim=SHADE)
    s.upper(collar=105, throat=124, toe=46, role=SHADE)
    boot = TallShaft(s, [(125, 5), (149, 6), (180, 7), (211, 9), (247, 12), (294, 14),
                         (333, 17), (355, 17), (378, 15), (390, 14), (406, 17), (415, 18)],
                     crown=lambda a: 10 * cos(a))
    boot.band(ACCENT, (329, 0), (336, 4), (353, 4), (359, 0))
    boot.band(LIGHT, (338, 4.5), (344, 4.5))
    boot.band(SHADE, (356, 0), (364, 3), (379, 2), (391, 2), (406, 3), (415, 0))
    piping(boot, ACCENT, 388, 4, 3)
    for angle in (47, 68):
        s.tube(METAL, [boot.at(388, angle, d) for d in (2, 8)], 6, 8)
    cord = [(388, 47, 6), (382, 51, 10), (369, 54, 14), (345, 49, 14), (338, 52, 14),
            (336, 58, 14), (339, 65, 14), (345, 67, 14), (369, 62, 14), (382, 64, 10), (388, 68, 6)]
    s.tube(ACCENT, [boot.at(*p) for p in cord], 2.5)
    s.tube(LINING, [boot.at(369, a, 13) for a in (49, 66)], 6, 8)
    panel = [(108, 128, 138), (121, 97, 143), (140, 74, 141), (151, 68, 136),
             (165, 73, 132), (186, 92, 128), (211, 103, 128), (247, 116, 138),
             (294, 132, 150), (334, 139, 158)]
    for side in (-1, 1):
        boot.panel(ACCENT, [(y, side * a, side * b) for y, a, b in panel], 8, 2.4)
    quarter(s, MAIN, [(5, 0, 14), (9, 0, 22), (13, 0, 26), (20, 0, 29), (34, 0, 32),
                      (45, 0, 31), (70, 0, 22), (107, 0, 10), (155, 0, 8), (187, 0, 11), (218, 0, 20)])
    toe_cap(s, 216, MAIN)


def trekking(s):
    """Cover the tongue with a curved shield and cross two tension straps over it."""
    s.sole(height=35, width=1.12, toe=8, rim=GUM)
    s.upper(collar=118, throat=129, toe=52, role=SHADE)
    boot = TallShaft(s, [(134, 5), (155, 7), (183, 7), (219, 9), (254, 10), (295, 10),
                         (322, 12), (345, 15), (373, 13)], crown=lambda a: 22 * cos(a) + 6 * cos(2 * a))
    boot.band(LINING, (321, 0), (326, 8), (332, 11), (340, 11), (349, 6), (352, 0))
    boot.band(ACCENT, (355, 0), (359, 4), (368, 4), (373, 0))
    tab(boot, 180, SHADE)
    shield = [(118, 43), (134, 54), (155, 64), (183, 70), (219, 64), (254, 52), (295, 45),
              (321, 32), (332, 12)]
    boot.panel(SHADE, [(y, -w, w) for y, w in shield], 13, 3.2)
    rows = [(150, 94), (168, 78), (191, 55), (219, 25), (248, 0),
            (275, -25), (295, -51), (314, -72), (338, -92)]
    for side in (-1, 1):
        boot.panel(ACCENT, [(y, side * (a - 11), side * (a + 11)) for y, a in rows], 4, 6.5 + 1.5 * side)
        boot.panel(SOLE, [(y, side * a, side * b) for y, a, b in
                          ((128, 88, 98), (148, 77, 111), (164, 76, 110), (183, 87, 100))], 6, 9)
        s.tube(METAL, [boot.at(154, side * 94, d) for d in (7, 12)], 4.5, 8)
    quarter(s, MAIN, [(5, 0, 26), (9, 0, 39), (13, 0, 46), (19, 0, 51), (30, 0, 55),
                      (39, 0, 56), (53, 0, 52), (71, 0, 37), (96, 0, 18), (111, 0, 15),
                      (127, 0, 18), (146, 0, 34), (158, 0, 38), (170, 0, 34), (186, 0, 21), (215, 0, 15)])
    toe_cap(s, 212)
    treads(s, (22, 49, 76, 105, 136, 166, 196, 224, 248), 20)

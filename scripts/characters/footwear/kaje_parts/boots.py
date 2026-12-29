"""Moulded rubber, riveted metalwork and broad straps pinned to the shin."""

from math import cos

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.trim import buckle, tab
from footwear.summer_parts.straps import band
from footwear.track_parts.sleeve import Sleeve
from footwear.track_parts.soles import lugs, sole
from footwear.track_parts.upper import Upper


def harness(u, z, angle, width, role, lift=0):
    """Wrap a heavy webbing strap across the vamp and turn the ends into the welt."""
    def point(a, d, h):
        return u.arch(z + d + a * angle / 90, a, h + lift)

    band(u.s, role, point, np.linspace(-90, 90, 21), width, 3.8, 4)
    for side in (-1, 1):
        u.s.tube(THREAD, [point(a, side * (width / 2 - 3), 4) for a in range(-85, 86, 10)], 1, 5)


def diver(s):
    """Roll a brass guard around a sprung work toe and peen the rivets through the return."""
    sole(s, 30, 7, 1.10, 10, [(0, 7), (80, 7), (97, 13), (114, 13), (132, 7)],
         flare=2.2, rim=SHADE, belt=GOLD)
    lugs(s, (17, 40, 63, 139, 162, 185, 208, 231, 254), 19, 9)
    u = Upper(s, 119, 122, 54)
    shaft = Sleeve(s, [(135, 5), (154, 7), (176, 9), (200, 8), (225, 11), (245, 12)],
                   lambda a: 6 * cos(a))
    u.panel(SHADE, [(4, 17, 89), (12, 12, 89), (36, 27, 89), (74, 46, 89), (102, 79, 89)])
    u.seam(GUM, [(6, 24), (12, 19), (36, 34), (74, 54), (95, 80)])
    u.cap(GOLD, 208, 36, thread=LINING)
    for a in range(-72, 73, 18):
        z = 220 - 36 * (a / 90)**2
        s.tube(METAL, [u.arch(z, a, h) for h in (1, 5)], 3.8, 8)
    harness(u, 157, 21, 26, ACCENT)
    shaft.panel(SHADE, [(y, -24, 24) for y in shaft.levels], lift=1.8)
    buckle(shaft, 156, GOLD, ACCENT)
    buckle(shaft, 208, GOLD, ACCENT)
    shaft.band(LINING, (228, -1), (231, 3), (240, 4), (245, 0))
    tab(shaft, 180, MAIN)


def rescue(s):
    """Dip the sides of a low deck boot between two rubber pull loops."""
    sole(s, 16, 5, 1.045, 4, [(0, 7), (7, 0), (78, 0), (115, 3), (150, 0)],
         rubber=LIGHT, rim=LIGHT, belt=ACCENT)
    u = Upper(s, 101, 121, 44)
    shaft = Sleeve(s, [(117, 5), (136, 6), (158, 9), (173, 10), (186, 11)],
                   lambda a: 16 * cos(a)**2)
    u.panel(SHADE, [(4, 9, 90), (13, 14, 90), (47, 42, 90), (82, 55, 90),
                    (118, 71, 90), (157, 67, 90), (187, 56, 90), (219, 47, 90)])
    u.cap(SHADE, 239, 50, thread=None)
    for a in (-90, 90):
        cuts = [(108, 8), (117, 17), (136, 27), (158, 37), (171, 40)]
        shaft.panel(LINING, [(y, a - w, a + w) for y, w in cuts], columns=7, lift=2)
        for offset in range(-20, 21, 10):
            path = [shaft.at(y, a + offset, 2.5) for y in (119 + abs(offset), 149, 166)]
            s.tube(SHADE, path, 1.9, 5)
    shaft.band(ACCENT, (166, 0), (169, 4), (183, 4), (186, 0))
    for a in (0, 180):
        shaft.panel(MAIN, [(y, a - 13, a + 13) for y in shaft.levels], lift=3)
        tab(shaft, a, ACCENT)
    s.box(ACCENT, (2, 34, 1), (43, 9, 15))


def voltage(s):
    """Cut deep channels under a flared platform and close the front with three belts."""
    sole(s, 46, 15, 1.055, 9, [(0, 14), (80, 14), (94, 31), (124, 31), (142, 14)],
         flare=5, rim=SOLE, belt=ACCENT)
    lugs(s, (17, 40, 63, 148, 171, 194, 217, 240, 263), 17, 18, rake=6)
    u = Upper(s, 134, 119, 44)
    shaft = Sleeve(s, [(148, 5), (172, 7), (197, 8), (224, 8), (244, 9), (258, 8)],
                   lambda a: 9 * cos(a))
    u.cap(SHADE, 202, 34, thread=METAL)
    u.panel(ACCENT, [(5, 33, 89), (13, 41, 89), (58, 64, 89), (76, 80, 89)])
    harness(u, 158, -19, 31, SHADE)
    shaft.panel(ACCENT, [(y, -19, 19) for y in shaft.levels], lift=2)
    for y in (155, 194, 232):
        buckle(shaft, y, METAL, SHADE)
        for a in (-43, -21, 1):
            s.tube(METAL, [shaft.at(y, a, d) for d in (3, 6)], 3.6, 6)
    shaft.band(SHADE, (248, 0), (251, 3), (258, 2))
    tab(shaft, 180)

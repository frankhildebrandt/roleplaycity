"""Stiff road plates, a laced boxing boot, a split dance sole and a lifting wedge."""

from math import cos, radians

import numpy as np

from footwear import ACCENT, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.geometry import unit
from footwear.street_parts.trim import arch, patch
from footwear.summer_parts.straps import band

from .sleeve import Sleeve
from .soles import sole
from .trim import tie, vents
from .upper import Upper


def reel(u, z):
    """Align the bevel and recessed button of each cable dial to the curved vamp."""
    across = unit(u.arch(z, 32) - u.arch(z, 28))
    forward = u.arch(z + 3, 30) - u.arch(z - 3, 30)
    axis = unit(np.cross(forward, across))
    along = np.cross(across, axis)
    center = u.arch(z, 30, 2)
    a = np.arange(12) * np.pi / 6
    circle = np.cos(a)[:, None] * across + np.sin(a)[:, None] * along

    def ring(r, h):
        return center + circle * r + axis * h

    u.s.loft(SOLE, [ring(14, -5), ring(14, 2), ring(11, 5)])
    u.s.loft(ACCENT, [ring(10, 4), ring(11, 8), ring(9, 10)])
    u.s.loft(METAL, [ring(4, 9.5), ring(4, 10.8)])
    for sign in (-1, 1):
        cable = [u.arch(z + sign * d, a, h) for d, a, h in
                 ((6, 25, 3), (9, 18, 3), (13, 8, 3), (16, -3, 3), (17, -14, 4), (18, -24, 3), (18, -27, 0))]
        u.s.tube(SOLE, cable, 1.65, 5)


def cycling(s):
    """Leave a rigid arch between the walking heel and the clipped pedal plate."""
    sole(s, 14, 9, 0.965, 6, [(0, 10), (28, 8), (52, 8), (105, 12), (142, 9), (168, 6),
                              (211, 6), (231, 4), (263, 3)], rubber=SOLE, rim=LINING)
    a = np.arange(12) * np.pi / 6
    circle = np.c_[np.sin(a), np.zeros_like(a), np.cos(a)]
    s.loft(SOLE, [circle * [w, 0, d] + [1, y, 35] for y, w, d in ((0, 23, 24), (2, 25, 26), (10, 28, 29))])
    plate = np.array([(-27, 0, 156), (28, 0, 156), (37, 0, 161), (35, 0, 180),
                      (21, 0, 211), (15, 0, 217), (-7, 0, 217), (-14, 0, 211), (-29, 0, 180)])
    s.loft(ACCENT, [plate, plate + [0, 4, 0], plate + [0, 8, 2]])
    u = Upper(s, 93, 121, 34, back=9, scoop=13)
    u.roll(LINING, 3.5)
    u.panel(ACCENT, [(6, 16, 86), (13, 12, 72), (27, 38, 64), (45, 54, 74),
                     (68, 61, 89), (91, 83, 90)])
    u.panel(SHADE, [(107, 12, 84), (124, 17, 81), (136, 13, 69), (154, 19, 53),
                    (181, 18, 54), (198, 29, 49), (211, 43, 52)], sides=(1,))
    for z in (141, 181):
        rows = [[u.arch(z + d, a, h) for a in range(-38, -7, 5)]
                for d, h in ((-21, 1), (-15, 2.8), (15, 2.8), (21, 1))]
        patch(s, ACCENT, rows, [0, -4, 0])
        reel(u, z)
    vents(s, 208, rows=4, count=6)


def boxing(s):
    """Lace a featherweight shaft nearly to the calf and close its top with a wrist-like wrap."""
    s.sole(height=10, heel=3, width=0.98, toe=-1, style="wedge", role=GUM, rim=GUM)
    u = Upper(s, 97, 119, 36)
    boot = Sleeve(s, [(117, 3), (143, 3), (169, 2), (194, 2), (221, 3), (246, 4)],
                  crown=lambda a: 6 * cos(a))
    boot.band(SHADE, (208, 0), (213, 3), (239, 4), (246, 0))
    boot.panel(ACCENT, [(214, -73, 99), (218, -78, 105), (235, -78, 105), (240, -73, 99)], 15, 6)
    boot.panel(LIGHT, [(219, 71, 94), (234, 71, 94)], 4, 7.5)
    boot.panel(SHADE, [(y, 163, 197) for y in boot.levels], 5)
    for side in (-1, 1):
        stay = [(97, 125, 155), (117, 109, 141), (143, 86, 126), (169, 74, 113),
                (194, 56, 95), (214, 49, 80)]
        boot.panel(ACCENT, [(y, a * side, b * side) for y, a, b in stay])
        s.tube(THREAD, [boot.at(y, a * side, 2.1) for y, a, _ in stay], 1.4, 5)
    lace(boot, (194, 177, 160, 143, 128), (103, 120, 137, 154, 171, 188, 205), LIGHT, METAL)
    u.panel(SHADE, [(7, 6, 90), (18, 4, 89), (39, 3, 88), (70, 32, 89),
                    (109, 66, 89), (135, 83, 89)])
    u.cap(ACCENT, 233, 61, bias=10)


def dance(s):
    """Pinch the flexible waist up between the two rocker pads and cross broad satin tapes."""
    sole(s, 22, 9, 0.99, -1, [(0, 7), (13, 0), (55, 0), (70, 4), (80, 14), (90, 22), (107, 24),
                             (121, 22), (130, 17), (138, 6), (149, 0), (211, 0), (264, 6)],
         rubber=SOLE, rim=SHADE)
    u = Upper(s, 102, 120, 39, back=7, scoop=17)
    u.roll(LINING, 5)
    u.panel(ACCENT, [(6, 29, 81), (14, 22, 88), (26, 34, 86), (46, 52, 88), (65, 83, 89)])
    for side in (-1, 1):
        def tape(a, d, h):
            lift = (side + 1) * 2.2 * cos(radians(a))**4
            return u.arch(157 + side * a * 0.45 + d, a, lift + h - 0.6)

        band(s, ACCENT, tape, range(-85, 86, 10), 17, 4.5)
        s.tube(THREAD, [tape(a, 4, 4.9) for a in range(-80, 81, 10)], 1, 4)
    u.panel(SHADE, [(171, 81, 89), (197, 58, 89), (218, 48, 89), (231, 57, 89), (248, 76, 89)])
    u.seam(ACCENT, [(170, 76), (190, 58), (205, 48), (218, 43), (233, 50), (244, 61)], 2, 2.2)


def weightlifting(s):
    """Brace a broad level forefoot against a laminated heel with two locking straps."""
    sole(s, 16, 26, 1.075, 5, [(0, 2), (3, 0), (214, 0)], rubber=SOLE, rim=GUM, belt=SHADE)
    u = Upper(s, 117, 115, 40, scoop=15)
    u.roll(LINING, 6)
    tie(s, [(124, 22), (138, 21), (153, 20), (171, 19), (189, 16)], LIGHT,
        radius=2.3, eye=MAIN, lining=SHADE)
    u.panel(SHADE, [(6, 15, 89), (14, 0, 89), (39, 6, 89), (63, 26, 89),
                    (81, 57, 89), (109, 83, 89)])
    u.seam(ACCENT, [(12, 40), (30, 64), (54, 70), (78, 74), (94, 70), (107, 54), (117, 30)], 3, 3.3)
    for z in (134, 175):
        def web(a, d, h):
            return np.array(arch(s, z + d, a, h - 0.5 + 9 * cos(radians(a))**5))

        band(s, ACCENT, web, range(-90, 91, 10), 23, 5)
        ends = [(29, -11), (32, -14), (43, -14), (46, -11), (46, 11),
                (43, 14), (32, 14), (29, 11), (29, -11)]
        s.tube(METAL, [web(a, d, 7) for a, d in ends], 2.3, 6)
        for a in (55, 62):
            s.tube(LINING, [web(a, d, 5.4) for d in (-8, 8)], 1.2, 5)
    u.cap(SHADE, 238, 35)

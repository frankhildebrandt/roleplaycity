"""Rinnensteg lasts for a kitchen, laundry and second-hand shop."""

from math import copysign, cos, pi, sin

import numpy as np

from footwear import ACCENT, GOLD, LIGHT, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.summer_parts.straps import band
from footwear.summer_parts.uppers import bind, quarters, vamp
from footwear.track_parts.sleeve import Sleeve
from footwear.track_parts.soles import lugs, sole
from footwear.track_parts.upper import Upper


def heel_strap(s):
    """Turn a rubber strap around the exposed heel and anchor both ends on round pivots."""
    def point(t, d, h):
        a = min(1, abs(t)) * pi / 2
        run = max(0, abs(t) - 1)
        side = copysign(1, t)
        z = 45 - (37 + h - 0.14 * d) * cos(a) + 68 * run
        x = 2 + side * (35 + h) * sin(a)
        x += run * (0.975 * s.edge(z, side) + side * h - x)
        return np.array([x, 92 + d - 23 * run, z])

    band(s, ACCENT, point, np.linspace(-2, 2, 33), 20, 4)
    for side in (-1, 1):
        pin = point(2 * side, 0, 0)
        axis = np.array([side, 0, 0])
        s.tube(SHADE, [pin - 12 * axis, pin + 6 * axis], 11, 14)
        s.tube(METAL, [pin + 5 * axis, pin + 8 * axis], 5.5, 12)


def clog(s):
    """Mould a closed toe, a low heel cup and two banks of fine, opposed tread blocks."""
    s.open = True
    sole(s, 22, 10, 1.10, 9, [(0, 8), (9, 5), (79, 5), (105, 10), (130, 5)], rim=MAIN, belt=ACCENT)
    lugs(s, (*range(16, 80, 14), *range(138, 265, 14)), 11, 5.5, rake=3)
    front, _ = vamp(s, 107, 130, 0.60, 2.2, wing=35)
    rim = quarters(s, front, [(0, 18), (31, 12), (56, 16)])
    bind(s, np.vstack((rim, front[-5:2:-1])), SHADE, 2.8)
    heel_strap(s)


def slip_on(s):
    """Inset two ribbed elastic gores between the full vamp and the padded counter."""
    sole(s, 17, 7, 1.015, 3, [(0, 6), (11, 0), (78, 0), (112, 6), (146, 0)],
         rim=LIGHT, belt=ACCENT)
    u = Upper(s, 100, 122, 44, back=8, scoop=10)
    u.roll(ACCENT, 4)
    u.panel(SHADE, [(4, 17, 89), (12, 24, 89), (31, 27, 89), (62, 54, 89), (88, 85, 89)])
    u.seam(THREAD, [(9, 27), (32, 34), (61, 61), (77, 85)])
    u.panel(ACCENT, [(89, 3, 10), (108, 2, 38), (119, 2, 61), (126, 16, 51), (134, 31, 38)])
    for z, start, end in ((102, 4, 24), (109, 4, 34), (116, 5, 47), (123, 13, 49), (129, 25, 41)):
        u.seam(SHADE, [(z, start), (z + 1, end)], 0.9, 2.3)
    u.cap(MAIN, 239, 35, thread=None)
    u.seam(ACCENT, [(179, 84), (205, 72), (224, 54), (237, 17), (239, 0)], 1.25, 2.8)


def block_heel(s):
    """Flare a waisted heel above a dark heel tip and set a brass fillet into the stack."""
    angle = np.linspace(0, 2 * pi, 16, endpoint=False)
    outline = np.column_stack((np.sin(angle), np.zeros_like(angle), np.cos(angle)))
    corners = np.sign(outline) * abs(outline)**0.62

    def ring(y, width, length):
        return corners * [width, 1, length] + [1, y, 44]

    edge = ring(5, 29, 32)
    s.loft(SOLE, [ring(0, 28, 31), edge])
    s.loft(GOLD, [edge, ring(7, 29, 32)], caps=False)
    s.loft(ACCENT, [ring(7, 29, 32), ring(28, 25, 28), ring(s.heel + 2, 33, 38)], caps=False)


def ankle_boot(s):
    """Sweep two curved panels up the shaft and pull the centre zip with a brass ring."""
    s.shaft = True
    s.sole(height=11, heel=49, width=0.99, toe=11, style="custom", rim=SHADE)
    block_heel(s)
    u = Upper(s, 116, 121, 37)
    shaft = Sleeve(s, [(132, 3), (151, 4), (172, 5), (193, 6), (216, 8), (234, 9)], lambda a: 4 * cos(a))
    u.cap(ACCENT, 214, 37, thread=THREAD)
    u.panel(ACCENT, [(5, 12, 88), (14, 0, 88), (49, 0, 88), (79, 0, 70), (102, 47, 51)])
    u.seam(THREAD, [(79, 0), (93, 24), (102, 48), (83, 68), (61, 88)])
    shaft.band(SHADE, (226, 0), (229, 2), (234, 2))
    for sign in (-1, 1):
        sweep = [(116, 77, 165), (132, 69, 149), (151, 55, 121), (172, 44, 94),
                 (193, 46, 78), (216, 54, 80), (228, 64, 86)]
        shaft.panel(ACCENT, [(y, sign * a, sign * b) for y, a, b in sweep], columns=7, lift=2)
        s.tube(THREAD, [shaft.at(y, sign * a, 2.5) for y, a, _ in sweep], 1, 5)
    shaft.panel(SHADE, [(y, -10, 10) for y in shaft.levels], columns=3, lift=2.3)
    s.tube(GOLD, [shaft.at(y, 0, 3) for y in shaft.levels], 1.9)
    hub = shaft.at(220, 0, 5)
    s.box(GOLD, hub, (9, 12, 8))
    ring = [hub + [13 * sin(a), 13 * (cos(a) - 1), 5] for a in np.linspace(0, 2 * pi, 17)]
    s.tube(GOLD, ring, 2.3, 7)


CUTS = {155: clog, 156: slip_on, 157: ankle_boot}


def build(s, cut):
    CUTS[cut](s)

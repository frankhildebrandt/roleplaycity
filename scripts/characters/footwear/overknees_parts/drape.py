"""Gathered suede, folded lapels, diagonal quilting and a flared gaiter."""

from math import cos, exp, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.trim import toe_arc, toe_cap
from footwear.extra_parts.heels import stack

from .shaft import Overknee, button, seam
from .upper import counter


def crease(y, angle, height, side, slope, width):
    """Pinch the cloth on one side and turn the free edge out just above it."""
    distance = angle - side
    along = (y - height - slope * sin(distance) - 6 * cos(2 * distance)) / width
    strength = max(0, 0.39 + 0.61 * cos(distance)) ** 1.4
    return strength * (0.50 * exp(-((along - 1.3) / 1.1) ** 2) - exp(-along ** 2))


def schlickfalte(s):
    """Gather a loose soft shaft into uneven folds beneath a drawstring and tassels."""
    s.sole(height=11, heel=35, width=0.98, toe=18, style="block", rim=GUM)

    def slouch(y, a, extra):
        if y < 235:
            return y, extra
        depth = 14 * crease(y, a, 262, 1.8, 24, 12) + 17 * crease(y, a, 299, 0.2, -18, 12)
        depth += 14 * crease(y, a, 353, 1.2, -29, 13) + 12 * crease(y, a, 377, 3.2, -16, 11)
        depth += 12 * crease(y, a, 435, 0.3, 37, 15) + 13 * crease(y, a, 487, 2.4, 22, 14)
        depth += 9 * crease(y, a, 543, 1.5, 23, 12) + 10 * crease(y, a, 584, -0.5, -31, 16)
        wrinkle = 2.7 * sin(5 * a + y / 78) + 1.4 * cos(7 * a - y / 49)
        return y, max(1, extra + depth + wrinkle * min(1, (702 - y) / 86))

    profile = [(138, 6), (161, 11), (174, 9), (185, 15), (201, 17), (218, 12)]
    profile.extend((y, np.interp(y, [240, 300, 385, 530, 630], [20, 19, 13, 9, 11]))
                   for y in range(240, 642, 10))
    profile.extend([(658, 8), (684, 3), (692, 3), (702, 4)])
    boot = Overknee(s, profile, lambda a: 12 * cos(a) - 6 * sin(2 * a), slouch,
                    collar=119, throat=120, toe=36)
    seam(boot, SHADE, 129, 684, lambda y: 112, 1.5)
    boot.band(SHADE, (683, 0), (686, 2), (692, 2), (695, 0))
    boot.band(ACCENT, (685, 2), (688, 5), (691, 2))
    button(boot, 688, 95, 6, GOLD, 5)
    for angle, drop in ((86, 69), (106, 92)):
        knot = boot.at(688, 95, 9)
        end = boot.at(688 - drop, angle, 21)
        s.tube(ACCENT, [knot, boot.at(664, angle, 22), end], 2.4, 5)
        s.tube(GOLD, [end - [0, 7, 0], end + [0, 1, 0]], 5, 8)
        s.tube(ACCENT, [end - [0, 7, 0], end - [0, 31, 0]], 6.5, 8)


def schothorn(s):
    """Fold a deep asymmetric lapel toward the outside like the corner of a sail."""
    s.sole(height=10, heel=46, width=0.975, toe=26, style="custom", rim=GUM)
    stack(s, SOLE, (0, 21, 22), (5, 21, 23))
    stack(s, SHADE, (5, 21, 23), (22, 18, 19), (37, 22, 25), (47, 31, 35))
    boot = Overknee(s, [(145, 3), (167, 4), (205, 6), (246, 5), (358, 1), (525, 2),
                        (625, 2), (658, 3), (677, 5), (694, 9)],
                    lambda a: 18 * cos(a) + 22 * sin(a) - 9 * sin(2 * a),
                    collar=126, throat=120, toe=37)
    angles = np.linspace(-90, 270, 25)
    fold = 642 - 56 * np.maximum(0, np.cos(np.radians(angles - 99))) ** 5
    rows = []
    for t, lift in ((0, 1), (0.06, 7), (0.45, 12), (0.94, 18), (1, 16), (1, 10), (0.94, 1)):
        rows.append([boot.at(boot.top + t * (y - boot.top), a, lift) for y, a in zip(fold, angles)])
    s.grid(ACCENT, rows)
    s.tube(GOLD, rows[4], 2, 5)
    button(boot, 618, 100, 15, GOLD, 8)
    seam(boot, SHADE, 129, 609, lambda y: 120 - 28 * cos(y / 99), 2)
    counter(boot, ACCENT, [0.32, 0.33, 0.36, 0.41, 0.49, 0.58, 0.69, 0.51, 0.29, 0.08])
    s.grid(SHADE, [toe_arc(s, z, 1.8, 42) for z in (199, 215)])


def brandungsrand(s):
    """Quilt diagonal down baffles between a rubber galosh and a fleece roll."""
    s.sole(height=38, width=1.145, toe=5, role=SOLE, rim=LIGHT)

    def wave(y, a, extra):
        rise = max(0, min(1, (y - 235) / 50, (695 - y) / 90))
        return y + rise * (29 * sin(a) + 9 * cos(2 * a + y / 88)), extra

    profile = [(137, 8), (158, 14), (175, 15), (199, 19), (220, 22), (240, 21), (251, 13)]
    for base in (251, 345, 439, 533):
        puff = 24 if base == 251 else 17
        profile.extend([(base + 10, puff), (base + 35, puff + 3),
                        (base + 73, puff + 2), (base + 84, puff), (base + 94, 9)])
    profile.extend([(649, 11), (678, 12), (694, 6)])
    boot = Overknee(s, profile, lambda a: -11 * cos(a), wave,
                    collar=120, throat=128, toe=49, role=SHADE)
    boot.band(LIGHT, (627, 1), (635, 9), (649, 11), (678, 9), (691, 6), (694, 0))
    for y in (251, 345, 439, 533):
        boot.band(SHADE, (y - 2, 1), (y, 2), (y + 2, 1))
    boot.band(SHADE, (120, 1), (137, 2), (158, 2), (175, 2), (199, 2), (220, 2), (240, 3), (251, 0))
    boot.band(ACCENT, (217, 2), (222, 6), (238, 6), (243, 2))
    toe_cap(s, 189, ACCENT)
    counter(boot, ACCENT, [0.47, 0.47, 0.46, 0.46, 0.44, 0.40, 0.36, 0.31, 0.25, 0.22,
                           0.20, 0.17, 0.16, 0.18, 0.27, 0.41, 0.54, 0.65])
    for y in (345, 439, 533):
        button(boot, y, 90, 4, METAL)


def flutknick(s):
    """Drape one long leather gaiter over a swept heel with a sharp folded edge."""
    s.sole(height=15, heel=64, width=0.98, toe=23, style="custom", rim=ACCENT)
    a = np.arange(16) * np.pi / 8
    arc = np.c_[np.sin(a), np.zeros_like(a), np.cos(a)]

    def ring(y, rx, rz, z):
        return arc * [rx, 1, rz] + [1, y, z]

    base = ring(5, 24, 16, 38)
    s.loft(SOLE, [ring(0, 22, 15, 38), base])
    s.loft(ACCENT, [base, ring(18, 19, 13, 51), ring(39, 18, 15, 63), ring(54, 24, 23, 55),
                    ring(65, 30, 34, 44)])

    def fan(y, a, extra):
        flare = max(0, min(1, (y - 139) / 44, (275 - y) / 65))
        skew = 19 * cos(a) - 13 * sin(a)
        lap = 15 * crease(y, a, 316, 1.9, 61, 17)
        lap += 12 * crease(y, a, 406, 0.4, -43, 16)
        lap += 9 * crease(y, a, 477, 2.3, 21, 12)
        return y + flare * skew, max(2, extra + lap)

    profile = [(155, 3), (176, 6), (183, 21), (194, 25), (222, 24)]
    profile.extend((y, np.interp(y, [240, 310, 380, 520], [24, 17, 12, 7]))
                   for y in range(240, 521, 14))
    profile.extend([(555, 3), (635, 3), (665, 5), (684, 9)])
    boot = Overknee(s, profile, lambda a: 43 * max(0, sin(a)) ** 4 - 23 * cos(a) ** 2, fan,
                    collar=139, throat=119, toe=39)
    boot.band(ACCENT, (662, 0), (669, 3), (682, 3), (684, 0))
    boot.band(SHADE, (179, 0), (183, 4), (194, 3), (207, 0))
    seam(boot, SHADE, 187, 665, lambda y: 98, 3)
    for y in (197, 657):
        button(boot, y, 98, 5, GOLD, 5)
    s.tube(THREAD, toe_arc(s, 194, 2, 22), 1.5, 5)

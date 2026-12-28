"""Folded cloth, moulded foam, woven strips and wing-shaped side panels."""

from math import cos, pi, sin

import numpy as np

from footwear import ACCENT, GUM, LIGHT, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.extra_parts.trim import stripe
from footwear.geometry import strips
from footwear.summer_parts.sandals import stays
from footwear.summer_parts.straps import ankle, band, buckle

from .bands import instep, padded, saddle


def knot(s):
    """Gather two pleated cloth panels into a softly pinched roll."""
    s.sole(height=15, heel=17, width=1.04, style="wedge", rim=GUM)
    for side in (-1, 1):
        def scarf(t, d, h):
            z = 174 + side * 19 * t + d * (0.24 + 0.76 * t)
            fold = (1 + cos(d * pi / 11)) * (1.3 + sin(pi * t))
            return instep(s, side * t, z, 1 + h + fold + 4 * (1 - t) ** 4)

        band(s, MAIN, scarf, np.linspace(0, 1, 14), 66, 5, 13)
        stripe(s, side, ACCENT, 6, 1.4)
    center = [6, s.skin(174, 6) + 10, 174]
    a = np.arange(16) * pi / 8
    loop = np.c_[np.zeros_like(a), 10 * np.cos(a) - 9 * np.sin(a), 5 * np.cos(a) + 18 * np.sin(a)]
    shape = ((-14, 0.76), (-12, 1), (-8, 1.06), (-3, 0.97), (5, 0.92), (11, 1.02), (14, 0.84))
    s.loft(ACCENT, [center + r * loop + [x, 0, 0] for x, r in shape])


def foam(s):
    """Mould a puffy pool slide with five through-slots and rounded lips."""
    s.sole(height=30, heel=6, width=1.095, toe=4, style="wedge", role=SHADE, rim=MAIN)

    def apron(t, d, h):
        return instep(s, t, 172 - 12 * t * t + 38 * d, 1.5 + h)

    a = np.arange(24) * pi / 12
    circle = np.c_[np.cos(a), np.sin(a)]
    square = circle / np.max(abs(circle), axis=1, keepdims=True)
    oval = np.sign(circle) * abs(circle) ** 0.78 * [0.45, 0.64]
    profile = ((square, 8), (0.35 * square + 0.65 * oval, 10), (oval, 8),
               (0.89 * oval, 5), (oval, 1), (square, 0))
    for center in np.linspace(-0.8, 0.8, 5):
        rings = [[apron(center + 0.2 * u, v, h) for u, v in row] for row, h in profile]
        s.mesh(MAIN, rings, strips(len(rings), len(a), True)[:, ::-1])
    for d in (-1, 1):
        edge = [apron(t, d, 4.5) for t in np.linspace(-1, 1, 31)]
        s.tube(ACCENT, edge, 5, 8)
        stripe(s, d, ACCENT, 9, 2.2)


def basket(s):
    """Alternate the warp and weft over an open forefoot, with a bound selvedge."""
    s.sole(height=17, heel=3, width=1.045, style="wedge", role=GUM, rim=LIGHT)
    for i in range(4):
        def weft(t, d, h):
            lift = 3.3 + 2.5 * cos(pi * (5 * t + i))
            return instep(s, t, 144 + 22 * i + d, lift + h)

        padded(s, MAIN, weft, np.linspace(-1, 1, 41), 15, 4, 2)
    for j in range(-4, 5):
        def warp(z, d, h):
            lift = 3.3 - 2.5 * cos(pi * ((z - 144) / 22 + j))
            return instep(s, (j + d) / 5, z, lift + h)

        band(s, ACCENT, warp, np.linspace(138, 216, 17), 0.65, 4)
    for z in (138, 216):
        s.tube(MAIN, [instep(s, t, z, 5) for t in np.linspace(-1, 1, 27)], 4.5, 7)


def wings(s):
    """Sweep wide side wings from a low toe strap to a buckled ankle cuff."""
    s.sole(height=13, heel=21, width=1.04, style="wedge", role=SOLE, rim=SHADE)
    cuff = ankle(s, 154, 31, MAIN)
    buckle(s, cuff, 1.48, 0.34, 34, METAL)
    stays(s, 154, 45, 21, MAIN)
    front = saddle(s, 194, 38, thickness=5)
    for side in (-1, 1):
        def wing(t, d, h):
            base = front(side * 0.76, 0.75 * d, 2 + h)
            top = cuff(side * (1.16 - d / 65), -6, h)
            bend = sin(pi * t)
            point = (1 - t) * base + t * top
            point[0] -= side * 4 * bend
            point[1] += (0.56 * d - 7) * bend
            return point

        run = np.linspace(0, 1, 15)
        padded(s, ACCENT, wing, run, 43, 4.5, 5)
        s.tube(THREAD, [wing(t, -16, 4.3) for t in run], 1.25, 5)

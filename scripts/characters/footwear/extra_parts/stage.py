"""Pleated fans, lace-up platforms and sculpted floral mules."""

import numpy as np

from footwear import ACCENT, GOLD, MAIN, METAL, SHADE, SOLE
from footwear.summer_parts.dress import binding
from footwear.summer_parts.sandals import stays
from footwear.summer_parts.straps import ankle, arch, band, buckle
from footwear.summer_parts.uppers import vamp

from .heels import stack, waisted
from .trim import instep, stripe


def fan(s):
    """Pleat an asymmetric shell around one hinge on the outside of the counter."""
    s.sole(height=9, heel=73, width=0.965, toe=23, style="custom", rim=SHADE)
    waisted(s, 19, 12, ACCENT, 0.18)
    front, _ = vamp(s, 149, 194, 0.82, 2.4, 29, cap=ACCENT, wing=28)
    binding(s, front, [(0, 68), (47, 64), (73, 52), (110, 29)], SHADE)
    pivot = np.array([38, 108, 54])

    def ray(i, t):
        a = np.deg2rad(40 - i * 5.8)
        r = (59 + 14 * np.cos(a * 2) + 4 * (i % 2)) * t
        return pivot + [t * (1 + 7 * (i % 2)), r * np.cos(a), r * np.sin(a)]

    for i in range(14):
        s.grid(ACCENT if i % 2 else MAIN, [[ray(j, t) for j in (i, i + 1)] for t in (0.06, 0.37, 0.68, 1)])
    for i in range(0, 15, 2):
        s.tube(GOLD, [ray(i, t) for t in (0.02, 0.37, 0.68, 1)], 1.35, 5)
    s.tube(GOLD, [pivot + [x, 0, 0] for x in (-5, 6)], 10, 12)
    s.tube(ACCENT, [pivot + [x, 0, 0] for x in (5, 9)], 7, 10)


def laced(s):
    """Lace two open facings from the platform toe to a buckled ankle band."""
    s.sole(height=37, heel=62, width=1.06, toe=6, style="custom", rim=SHADE)
    stack(s, SOLE, (0, 32, 32), (6, 33, 33))
    stack(s, MAIN, (6, 33, 33), (28, 25, 23), (49, 26, 26), (63, 34, 38))
    stack(s, ACCENT, (8, 34, 33), (15, 32, 31))
    front, _ = vamp(s, 153, 183, 0.6, 2.6)
    binding(s, front, [(0, 59), (39, 43), (73, 31), (104, 22), (148, 19)], SHADE)
    cuff = ankle(s, 165, 26, MAIN)
    buckle(s, cuff, 1.21, 0.27, 30, METAL)
    stays(s, 165, 49, 27, SHADE)
    for side in (-1, 1):
        def facing(t, d, h):
            return instep(s, side * t, 141 + d, 2 + h)

        band(s, MAIN, facing, np.linspace(0.39, 1, 8), 66, 4.5, 12)
        for depth in (11, 24):
            stripe(s, side, ACCENT, depth, 2.5)
    rows = [[instep(s, t, z, 2.8 + 8.6 * abs(t)) for t in np.linspace(-0.49, 0.49, 9)]
            for z in (166, 149, 132, 115)]
    rows.append([cuff(a, 0, 5) for a in np.linspace(-0.66, 0.66, 9)])
    for row in rows:
        for i in (0, -1):
            s.tube(METAL, [row[i] + [0, h, h] for h in (-3, 1)], 5, 9)
    for low, high in zip(rows, rows[1:]):
        for reverse in (False, True):
            path = []
            for i, t in enumerate(np.linspace(0, 1, 9)):
                j = 8 - i if reverse else i
                lift = 5 * np.sin(np.pi * t) if reverse else 0
                path.append(low[j] * (1 - t) + high[j] * t + [0, lift, 0.65 * lift])
            s.tube(ACCENT, path, 3.2, 5)


def flower(s):
    """Cup eight petals above a wide peep-toe band and echo them in a beaded heel."""
    s.sole(height=19, heel=48, width=1.02, style="custom", rim=SHADE)
    stack(s, SOLE, (0, 16, 18), (4, 17, 19))
    stack(s, GOLD, (4, 17, 19), (9, 13, 14), (41, 12, 14), (49, 27, 31))
    stack(s, MAIN, (7, 15, 15), (13, 23, 23), (24, 27, 27), (35, 23, 23), (42, 14, 14), flutes=0.16)

    def apron(t, d, h):
        return arch(s, t, 184 + d - 24 * t, h + 1)

    steps = np.linspace(-1, 1, 21)
    band(s, MAIN, apron, steps, 58, 5, 8)
    for d in (-26, 26):
        s.tube(ACCENT, [apron(t, d, 5.2) for t in steps], 2.2, 5)
    center = apron(0, 0, 6)
    out = np.array([0, 0.8, 0.6])
    circle = np.arange(8) * (np.pi / 4)
    for a in circle:
        axis = np.array([np.sin(a), 0.6 * np.cos(a), -0.8 * np.cos(a)])
        across = np.cross(out, axis)
        petal = np.outer(np.cos(circle), across) + np.outer(np.sin(circle) * 0.43, out)
        s.loft(ACCENT, [center + axis * r + out * h + petal * w for r, h, w in
                        ((2, 5, 4), (13, 7, 9), (24, 8, 13), (33, 12, 10), (37, 17, 4))])
    s.tube(GOLD, [center + h * out for h in (1, 13)], 12, 12)
    s.tube(MAIN, [center + h * out for h in (12, 16)], 8, 10)

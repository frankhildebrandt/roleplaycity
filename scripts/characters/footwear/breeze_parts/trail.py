"""Coastal walking sandals with webbing, leather cages and drawcords."""

from math import pi, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.extra_parts.trim import stripe
from footwear.summer_parts.straps import band, buckle, sling, stud
from footwear.summer_parts.uppers import toe

from .bands import instep, padded, post, saddle


def lugs(s):
    """Run chamfered rubber blocks up the flanks without changing the rolling surface."""
    for side in (-1, 1):
        for z in (21, 44, 67, 94, 125, 150, 175, 200, 223, 244):
            rings = []
            for h, dx, span in ((1, 0, 7), (4, 3.5, 9), (11, 3.5, 8), (14, 1, 6)):
                ring = []
                for x, dz in ((-9, -1), (0, -1), (1, -0.75), (1, 0.75), (0, 1), (-9, 1)):
                    d = z + dz * span + (h - 6) * (0.28 if z < 114 else -0.28)
                    y = h + max(0, s.bed(d) - s.height) * (d > 218)
                    ring.append((s.edge(d, side) + side * (x + dx), y, d))
                rings.append(ring)
            s.loft(SOLE, rings)


def trek(s):
    """Join two padded anchors with a diagonal return and a high Achilles pad."""
    s.sole(height=24, heel=8, width=1.09, toe=4, style="wedge", rim=LIGHT)
    lugs(s)
    rear = sling(s, 64, 134, 30, SHADE)
    padded(s, MAIN, lambda t, d, h: rear(t, d, 3.5 + h), np.linspace(-1.3, 1.3, 19), 20, 5)
    ankle = saddle(s, 143, 28, 12, thickness=7)
    front = saddle(s, 204, 29, 5, thickness=7)

    def diagonal(t, d, h):
        return instep(s, t, 174 - 33 * t + d, 2 + 6 * abs(t) + h)

    run = np.linspace(-0.88, 0.88, 21)
    padded(s, ACCENT, diagonal, run, 17, 4)
    s.tube(THREAD, [diagonal(t, -5, 3.9) for t in run], 1, 5)
    for strap in (ankle, front):
        def tab(t, d, h):
            return strap(t, d, 6.6 + h)

        padded(s, SHADE, tab, np.linspace(0.06, 0.61, 8), 23, 3.8)
        for t in (0.15, 0.23):
            s.tube(ACCENT, [tab(t, d, 4) for d in (-8, 0, 8)], 1.6, 6)


def guard(s, start, role):
    """Wrap the tip in a closed cap with a turned edge facing the open cage."""
    depths = np.r_[np.linspace(start, s.length - 7, 9), s.length - 3.2, s.length - 1.3]
    rows = np.array([[toe(s, t, z, 0.77) for t in np.linspace(1, -1, 19)] for z in depths])
    s.grid(role, rows)
    last = rows[-1]
    end = last[[0, -1]].mean(axis=0) + [0, 0, 0.8]
    edge = np.arange(len(last) - 1)
    s.mesh(role, [*last, end], np.c_[edge, edge + 1, np.full_like(edge, len(last))])
    s.tube(role, rows[0], 2.4, 6)


def fisherman(s):
    """Thread a central leather tongue under and over the ribs of a closed toe cage."""
    s.sole(height=14, heel=9, width=1.035, toe=5, style="wedge", rim=GUM)
    guard(s, 237, MAIN)
    back = sling(s, 61, 139, 23)
    buckle(s, back, 1.25, 0.17, 27, GOLD)
    for i, z in enumerate((134, 163, 191, 219)):
        def rib(t, d, h):
            lift = 5 * max(0, 1 - (t / 0.42) ** 2) if i % 2 else 0
            return instep(s, t, z + d - 15 * t * t, 1 + h + lift)

        padded(s, MAIN, rib, np.linspace(-1, 1, 23), 19, 4.5)

    def tongue(z, d, h):
        lift = np.interp(z, (134, 163, 191, 219, 238, 250), (5, 1, 5, 1, 5, 3))
        x = np.interp(z, (134, 205, 250), (6, 1, -10)) + d
        return np.array([x, s.skin(z, x) + lift + h, z])

    band(s, ACCENT, tongue, np.linspace(128, 249, 19), 19, 4, 4)
    stud(s, tongue, 135, GOLD, 4)


def water(s):
    """Lace three pairs of open webbing loops between a rubber bumper and a heel sling."""
    s.sole(height=19, heel=5, width=1.08, toe=6, style="wedge", rim=SHADE)
    guard(s, 217, SOLE)
    sling(s, 66, 131, 32, MAIN)
    rows = []
    for z in (213, 176, 138):
        row = []
        for side in (-1, 1):
            def wing(t, d, h):
                return instep(s, side * t, z + d * (0.53 + 0.6 * t) - 19 * t, 1 + h)

            padded(s, MAIN, wing, np.linspace(0.2, 1, 12), 26, 6)
            row.append(wing(0.26, 0, 8))
            s.tube(ACCENT, [wing(t, 0, 6) for t in (0.2, 0.28, 0.36, 0.44)], 4.2, 7)
        rows.append(row)
    for side in (0, 1):
        cord = []
        for i, (start, end) in enumerate(zip(rows, rows[1:])):
            a, b = start[(side + i) % 2], end[(side + i + 1) % 2]
            for t in np.linspace(0, 1, 8, endpoint=False):
                x, _, z = (1 - t) * a + t * b
                y = s.skin(z, x) + 7 + (1 + 4 * side) * sin(pi * t)
                cord.append([x, y, z])
        s.tube(ACCENT, [*cord, rows[-1][side]], 2.55, 7)
        stripe(s, 2 * side - 1, ACCENT, 6, 2)
    a, b = rows[-1]
    lock = (a + b) / 2 + [0, 6, 1]
    s.tube(LINING, [a, lock, b], 6, 9)
    s.tube(ACCENT, [lock + [0, h, h] for h in (2, 6)], 6, 10)


def runner(s):
    """Knot a diagonal return onto the single cord running to the outer heel anchor."""
    s.sole(height=7, width=1.01, role=GUM, rim=LINING)
    top = post(s)
    rear = sling(s, 50, 121, 13, MAIN)
    run = np.linspace(0, 1, 25)[1:-1]
    line = [instep(s, -0.18 + 1.18 * t, 227 - 106 * t, 4) for t in run]
    s.tube(MAIN, [top, *line, rear(2, 0, 1)], 3.8, 8)
    branch = [instep(s, -1 + 1.41 * t, 121 + 53 * t, 4.5) for t in run]
    s.tube(MAIN, [rear(-2, 0, 1), *branch, line[11]], 3.8, 8)
    s.tube(ACCENT, line[9:14], 5.2, 8)
    s.tube(ACCENT, branch[7:12], 4.5, 8)
    for side in (-1, 1):
        stud(s, rear, 1.44 * side, METAL, 4)
    s.tube(ACCENT, [top - [0, 2, 0], top + [0, 5, 0]], 6.5, 10)

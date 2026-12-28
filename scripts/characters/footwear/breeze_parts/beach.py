"""Four backless cuts, from a flat toe loop to a carved wooden heel."""

from math import cos, pi, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LINING, MAIN, SHADE, SOLE, THREAD
from footwear.extra_parts.heels import stack
from footwear.extra_parts.trim import stripe
from footwear.summer_parts.straps import band, stud

from .bands import instep, padded, saddle


def plait(s):
    """Braid three flattened cords, trading places above and below each crossing."""
    s.sole(height=13, heel=5, width=1.03, style="wedge", rim=GUM)
    for i, role in enumerate((MAIN, ACCENT, MAIN)):
        def strand(t, d, h):
            phase = t * 2 * pi + i * 2 * pi / 3
            z = 178 - 11 * t + 15.5 * cos(phase) + d * (1 + 0.45 * sin(phase) ** 2)
            lift = (3.5 + 3.1 * sin(2 * phase)) * (1 - t ** 8)
            return instep(s, t, z, 0.9 + lift + h)

        padded(s, role, strand, np.linspace(-1, 1, 49), 18, 5.2)
    for side in (-1, 1):
        stripe(s, side, THREAD, 4.5, 0.85)


def toe_ring(s):
    """Wrap the great toe separately and sweep a tapered strap across the instep."""
    s.sole(height=8, width=1.015, rim=LINING)

    def loop(t, d, h):
        x = -27.7 - (14 + h * (1 - 0.67 * t)) * cos(pi * t) + 0.08 * t ** 4 * d
        y = (32.5 + h) * sin(pi * t) ** 0.58 - 1
        z = 224.5 + 2.5 * t + d * (1 - 0.76 * t)
        return np.array([x, s.bed(z) + y, z])

    padded(s, ACCENT, loop, np.linspace(0, 1, 15), 20, 4)

    def leaf(t, d, h):
        z = 159 - 37 * t + (1 - 0.46 * t) * d + 8 * cos(pi * t)
        return instep(s, t, z, 1 + h)

    run = np.linspace(-1, 1, 25)
    padded(s, MAIN, leaf, run, 31, 4.5)
    s.tube(ACCENT, [leaf(t, -11, 4.45) for t in run[1:-1]], 1.3, 5)
    stud(s, leaf, 0.53, GOLD, 5)


def bias_mule(s):
    """Split the diagonal vamp around a tapered window over the outer instep."""
    s.sole(height=12, heel=24, width=1.025, style="wedge", rim=SHADE)

    def vamp(t, d, h):
        back = 120 + 52 * (t + 1) / 2 - 20 * sin(pi * t)
        front = 218 + 15 * t - 13 * cos(pi * t / 2)
        z = back + (front - back) * (d + 0.5)
        point = instep(s, t, z, 1 + h)
        point[1] -= 4.5 * (0.5 - d) * max(0, sin(pi * t))
        return point

    steps = np.linspace(-1, 1, 33)
    for side, role in ((-1, ACCENT), (1, MAIN)):
        def panel(t, d, h):
            gap = max(0, 1 - ((t - 0.25) / 0.625) ** 2) ** 0.6
            edge = -0.06 + 0.1 * sin(pi * t) + side * 0.2 * gap
            v = (0.5 - d) * edge + (0.5 + d) * side * 0.5
            return vamp(t, v, h)

        band(s, role, panel, steps, 1, 4.8, 6)
    for d, role, radius in ((-0.5, MAIN, 2.8), (0.5, SHADE, 2)):
        line = [vamp(t, d, 3.5) for t in steps]
        line[0][1] += 1
        line[-1][1] += 1
        s.tube(role, line, radius, 7)
    for side in (-1, 1):
        stripe(s, side, ACCENT, 5, 1.2)


def wood(s):
    """Rivet a rolled apron to a wooden bed with a separate flared heel."""
    s.sole(height=23, heel=22, width=1.075, toe=3, style="custom", role=SOLE, rim=GUM)
    stack(s, SOLE, (0, 27, 33), (4, 29, 34))
    stack(s, GUM, (4, 29, 34), (11, 28, 33), (18, 30, 36), (23, 33, 38))
    apron = saddle(s, 172, 69, -4, thickness=6)
    tab = np.linspace(-0.74, 0.74, 17)

    def belt(t, d, h):
        return apron(t, d - 9, 6.3 + h)

    padded(s, ACCENT, belt, tab, 22, 4.5)
    for side in (-1, 1):
        stud(s, belt, side * 0.675, GOLD, 6)
        for d in (-26, -9, 8, 25):
            s.tube(GOLD, [apron(side * 0.92, d, h) for h in (4, 7.3)], 3.2, 8)
        stripe(s, side, LINING, 6, 0.9)

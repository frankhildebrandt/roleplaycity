"""A tied slingback for the pavilion and a flexible T-strap for the theatre."""

import numpy as np

from footwear import ACCENT, GOLD, MAIN, SHADE
from footwear.elegance_parts.heels import carved
from footwear.elegance_parts.panels import instep, sash, turn, vamp
from footwear.summer_parts.dress import binding
from footwear.summer_parts.straps import band, buckle, sling, stud


def bow(s, knot):
    """Fold two ribbon loops behind the heel with an asymmetric pair of trailing ends."""
    for side in (-1, 1):
        def loop(t, d, h):
            spread = (1 - np.cos(t)) / 2
            x = side * (3 + 32 * spread + h * np.cos(t))
            y = d * (0.50 + spread) + (9 + side * 4) * spread
            z = -3 - 7 * spread + (6 - h) * np.sin(t) + 0.16 * d
            return knot + [x, y, z]

        def tail(t, d, h):
            x = side * (2 + 19 * t + d + 6 * np.sin(t * np.pi))
            y = -t * (46 - 6 * side) + d * t * 0.37
            z = -5 - 8 * np.sin(t * np.pi) - h + side * d * 0.26
            return knot + [x, y, z]

        band(s, ACCENT, loop, np.linspace(0, 2 * np.pi, 17), 15, 1.8, 4)
        band(s, MAIN, tail, np.linspace(0, 1, 9), 14, 1.8, 3)
    s.tube(ACCENT, [knot + [0, y, -5] for y in (-7, 7)], 7.5, 10)
    s.tube(GOLD, [knot + [0, 0, z] for z in (-11, -14)], 3.4, 8)


def bride(s):
    """Cut the vamp on the bias and sweep the narrow heel forward beneath the sling."""
    s.sole(height=6.5, heel=48, width=0.975, toe=24, style="custom", rim=SHADE)
    carved(s, (0, 56, 7, 8), (0.21, 52, 6, 7), (0.56, 42, 6, 8),
           (0.79, 38, 11, 16), (0.92, 40, 20, 25), power=0.85)
    front, _ = vamp(s, 147, 192, 0.78, 1.45, -49, wing=22)
    turn(s, front, ACCENT, 1.8)
    strap = sling(s, 56, 157, 13)
    buckle(s, strap, 1.31, 0.105, 16)
    bow(s, strap(0, 0, 4))


def stage(s):
    """Seat the T-bar on a two-tone round vamp and a flared, bevelled Cuban heel."""
    s.sole(height=8, heel=62, width=1, toe=6, style="custom", rim=SHADE)
    carved(s, (0, 48, 23, 18), (0.14, 48, 21, 16), (0.48, 43, 15, 14),
           (0.71, 41, 16, 18), (0.89, 42, 23, 26), role=ACCENT, power=0.63)
    front, seam = vamp(s, 152, 188, 0.65, 2.5, cap=ACCENT)
    s.tube(GOLD, seam, 1, 5)
    binding(s, front, [(0, 70), (26, 68), (64, 47), (96, 21), (130, 14), (145, 21)], ACCENT)
    strap = sash(s, 129, 16, 7, ACCENT, inset=True)
    buckle(s, strap, 0.54, 0.11, 18)

    def bar(z, d, h):
        wing = np.interp(z, (125, 140, 165, 190, 197), (1.2, 0.76, 0.8, 1.5, 1.7))
        lift = np.interp(z, (125, 139, 176, 188, 197), (4.4, 0, 0, 4.2, 1))
        return instep(s, d * wing / 86, z, h + lift + 1)

    band(s, ACCENT, bar, np.linspace(125, 197, 15), 14, 3, 4)
    for z in (131, 188):
        stud(s, bar, z, GOLD, 4.1)

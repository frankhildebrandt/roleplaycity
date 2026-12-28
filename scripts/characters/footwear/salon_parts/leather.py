"""Wraparound riding straps, elastic slip-ons and broad latchets."""

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE
from footwear.shoe import ease
from footwear.street_parts.trim import arch, binding, flank, instep, panel, patch
from footwear.summer_parts.straps import band, buckle, stud

from .finish import broaden, stacked, welt


def jodhpur(s):
    """Wind a riding strap around the heel and back across the front of the ankle."""
    stacked(s, 10, 15, 0.99, 18)
    s.upper(collar=119, throat=111, toe=37)
    binding(s, LINING, 2.4)

    def wrap(t, d, h):
        y = 83 + 5 * t - 18 * t * t + d
        h -= 4.5 * ease((abs(t) - 0.945) / 0.055)
        side = 1 if t > 0 else -1
        a = min(1, abs(t) / 0.44) * np.pi / 2
        z = 44 + (93 - 14 * side) * max(0, abs(t) - 0.44) / 0.56
        x = (s.side(z, y, side) + side * h) * np.sin(a)
        return np.array([x, y, z - (41 - d * 0.22 + h) * np.cos(a)])

    def cross(a, d, h):
        z = 135 - 15 * np.sin(np.radians(a)) + d
        return np.array(arch(s, z, a, h + 0.4))

    band(s, ACCENT, wrap, np.linspace(-1, 1, 51), 16, 3.8)
    band(s, ACCENT, cross, np.linspace(-80, 80, 25), 16, 3.8)
    buckle(s, wrap, 0.65, 0.076, 20)
    for t in (0.32, 0.39, 0.46):
        stud(s, wrap, t, LINING, 1.85)
    for side in (-1, 1):
        line = [(14, 105), (27, 85), (41, 58), (48, 36), (49, 25)]
        s.tube(SHADE, [flank(s, side, z, y, 1.1) for z, y in line], 1.3, 5)
        tab = [(49, 77, 102), (53, 74, 103), (59, 73, 103), (63, 74, 101)]
        panel(s, side, MAIN, tab, 5.5)
    broaden(s, -0.13)


def gores(s):
    """Taper two ribbed elastic wedges from the rolled throat toward the rubber sole."""
    s.sole(height=17, heel=5, width=1.04, toe=1, role=GUM, rim=LIGHT, style="wedge")
    s.upper(collar=96, throat=123, toe=41)
    binding(s, MAIN, 4)
    welt(s, SHADE, 1.6)
    for side in (-1, 1):
        def rib(t, lift):
            low = 44 + 12 * t
            high = 83 + 8 * t
            return [flank(s, side, (1 - u) * (110 + t * 9) + u * (85 + t * 44),
                          low + u * (high - low), lift) for u in np.linspace(0, 1, 6)]

        steps = np.linspace(0, 1, 9)
        patch(s, LINING, [rib(t, 2) for t in steps], [-side * 3, 0, 0])
        for t in steps[1:-1]:
            s.grid(ACCENT, [rib(t - 0.032, 2.9), rib(t + 0.032, 2.9)])
        s.tube(SHADE, rib(0, 3)[::-1] + rib(1, 3), 2)
        edge = [(10, 22, 63), (23, 22, 58), (42, 22, 41), (64, 22, 32), (75, 22, 25)]
        panel(s, side, ACCENT, edge)
    broaden(s, 0.18)


def latchet(s):
    """Curve a high shield tongue above two wide tabs and a rounded dress buckle."""
    stacked(s, 8, 18, 0.965, 25, SHADE)
    s.upper(collar=102, throat=123, toe=33)
    binding(s, LINING, 2.2)
    rows = []
    for z, width, rise in ((111, 18, 10), (115, 27, 9), (123, 32, 7), (134, 31, 5),
                           (150, 30, 2), (165, 28, 1), (181, 24, 0)):
        row = []
        for t in np.linspace(-1, 1, 9):
            x, y, _ = instep(s, max(z, 123), width * t, 2 + rise * (1 - 0.3 * t * t))
            row.append((x, y, z))
        rows.append(row)
    patch(s, ACCENT, rows, [0, -4, 0])
    s.tube(GOLD, rows[0], 1.4)

    def tab(a, d, h):
        z = 158 + d - 16 * (a / 85) ** 2
        lift = 1 + (3.4 + 0.12 * (158 - z)) * ease((54 - abs(a)) / 22)
        return np.array(arch(s, z, a, lift + h))

    angles = np.linspace(-84, 84, 25)
    band(s, MAIN, tab, angles, 33, 3.7, 5)
    for d in (-13, 13):
        s.tube(SHADE, [tab(a, d, 4.1) for a in angles], 1.1, 5)
    buckle(s, tab, 0, 24, 40)
    for a in (-36, 36):
        stud(s, tab, a, METAL, 3.3)
    for side in (-1, 1):
        run = [(24, 94), (30, 77), (36, 60), (39, 43), (40, 26)]
        s.tube(SHADE, [flank(s, side, z, y, 0.9) for z, y in run], 1.4, 5)
    broaden(s, 0.28)

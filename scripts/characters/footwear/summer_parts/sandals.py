"""Open cuts, from a single toe post to a laced Roman sandal."""

from math import pi, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE, THREAD

from .straps import ankle, arch, band, bridge, buckle, cuff_point, sling, stud


def stays(s, y, z, width, role=MAIN):
    """Raise a pair of curved stays from the welt to the sides of a cuff."""
    for side in (-1, 1):
        def point(t, d, h):
            base = [0.89 * s.edge(z + d, side) + side * h, s.bed(z + d) - 1, z + d]
            top = cuff_point(s, y, side * (pi / 2 - d / 48), h)
            return np.array(base) * (1 - t) + top * t

        band(s, role, point, np.linspace(0, 1, 6), width)


def sandal(s):
    """A padded sling and two opposing webbing straps with metal adjusters."""
    s.sole(height=17, heel=5, width=1.03, style="wedge", rim=LINING)
    back = sling(s, 64, 117, 24, SHADE)
    for side in (-1, 1):
        stud(s, back, side * 1.21, METAL, 4)
    for z, width, bias in ((138, 23, 12), (195, 27, -16)):
        point = bridge(s, z, width, bias=bias)
        buckle(s, point, 0.53, 0.12, width + 4, METAL)
        run = np.linspace(-0.74, 0.4, 12)
        s.grid(ACCENT, [[point(t, d, 4.7) for t in run] for d in (-4, 4)])
        s.tube(THREAD, [point(t, -width / 2 + 3, 4.3) for t in run], 1, 5)


def flipflop(s):
    """Seat a narrow oval toe post in the gap between the first two toes."""
    s.sole(height=12, width=1.015, role=MAIN, rim=LIGHT)
    pin = np.array([-13.35, s.bed(227) - 1, 227])
    a = np.arange(10) * pi / 5
    cross = np.c_[0.8 * np.sin(a) + 0.8 * np.cos(a), np.zeros_like(a), 2.4 * np.cos(a)]
    join = np.array([-13.35, s.skin(227, -13.35) + 4.5, 227])
    s.loft(SHADE, [pin + cross, join + cross])
    for side in (-1, 1):
        def thong(t, d, h):
            z = 103 + 124 * t + d * (1 - 0.38 * t)
            angle = side * (1 - t) - 0.17 * t
            return arch(s, angle, z, 0.5 + h + 1.1 * t)

        steps = np.linspace(0, 1, 19)
        band(s, MAIN, thong, steps, 21, 5)
        for d in (-6, 6):
            s.tube(ACCENT, [thong(t, d, 5.3) for t in steps], 1.2, 5)
    a = np.arange(30) * pi / 15
    radius = 9 + 2.7 * np.cos(5 * a)
    petals = np.c_[radius * np.sin(a), np.zeros_like(a), radius * np.cos(a)]
    s.loft(ACCENT, [join + petals, join + petals * 0.92 + [0, 3, 0]])
    s.tube(GOLD, [join + [0, h, 0] for h in (2, 5)], 3.8, 10)


def slide(s):
    """Twin saddle straps with large buckles, perforations and raised keepers."""
    s.sole(height=20, heel=7, width=1.04, style="wedge", rim=GUM)
    for z, width, bias in ((145, 39, 9), (200, 34, -9)):
        point = bridge(s, z, width, bias=bias)
        buckle(s, point, 0.34, 0.15, width + 4)
        for t in (0.03, -0.07, -0.17):
            stud(s, point, t, LINING, 1.8)
        s.grid(ACCENT, [[point(t, d, 5) for t in (0.52, 0.66)]
                       for d in np.linspace(-width / 2, width / 2, 5)])
        for d in (-width / 2 + 3, width / 2 - 3):
            s.tube(THREAD, [point(t, d, 4) for t in np.linspace(-0.91, 0.9, 17)], 0.95, 4)
    run = (4, 9, 17, 26, 43, 61, 80, 101, 109)
    rim = [[s.edge(z) * 0.87, s.bed(z) + 1, z] for z in reversed(run)]
    rim.append([0, s.bed(3) + 1, 3])
    rim.extend([s.edge(z, -1) * 0.87, s.bed(z) + 1, z] for z in run)
    rim[0][1] -= 5
    rim[-1][1] -= 5
    s.tube(GUM, rim, 3.8, 7)


def roman(s):
    """A studded T-bar, long side stays and crossed ties above the ankle."""
    s.sole(height=10, heel=4, style="wedge", rim=GUM)
    for z in (133, 166, 199):
        bridge(s, z, 15, bias=(z - 166) * 0.3)
    ankle(s, 121, 15)
    top = ankle(s, 176, 16, SHADE)
    buckle(s, top, 1.22, 0.24, 20)
    stays(s, 176, 41, 18)
    for side in (-1, 1):
        def tie(t, d, h):
            lift = 3 + side * 1.7 + 1.5 * sin(pi * t)
            return cuff_point(s, 121 + t * 55 + d, side * (1.55 - 3.1 * t), h + lift)

        band(s, ACCENT, tie, np.linspace(0, 1, 15), 10, 3)

    def spine(z, d, h):
        return np.array([5 + d, s.skin(z, 5 + d) + 4 + h, z])

    band(s, SHADE, spine, np.linspace(117, 205, 12), 17)
    for z in (133, 166, 199):
        stud(s, spine, z, radius=4.2)

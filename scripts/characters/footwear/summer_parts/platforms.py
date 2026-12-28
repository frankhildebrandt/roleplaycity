"""Raised sandals with a pitched wedge or a separate platform and block heel."""

from math import pi

import numpy as np

from footwear import ACCENT, GOLD, GUM, MAIN, METAL, SHADE, SOLE

from .dress import heel_band
from .sandals import stays
from .straps import ankle, arch, band, bridge, buckle, cuff_point


def inlay(s, side, role, run, height):
    """Sink both margins of a raised stripe into the side of the sole."""
    profile = ((-1.1, 0.96), (-1, 1.016), (1, 1.016), (1.1, 0.96))
    s.grid(role, [[(scale * s.edge(z, side), height(z, t), z) for z in run] for t, scale in profile])


def wedge(s):
    """Wrap crossed leather over a cork wedge with an inset chevron."""
    s.sole(height=19, heel=53, style="wedge", rim=GUM)
    bridge(s, 185, 29, SHADE, -38)
    bridge(s, 185, 28, MAIN, 38, lift=5)
    point = ankle(s, 156, 16, MAIN)
    buckle(s, point, 1.15, 0.22, 20)

    def back(t, d, h):
        angle = pi + d * (1.75 - 0.9 * t) / 42
        base = np.array([1 + (34 + h) * np.sin(angle), s.bed(25) - 1, 40 + (34 + h) * np.cos(angle)])
        return (1 - t) * base + t * cuff_point(s, 156, angle, h)

    band(s, MAIN, back, np.linspace(0, 1, 7), 84, 4, columns=15)
    run = (4, 10, 25, 50, 80, 105, 127, 150, 169, 190)
    for side in (-1, 1):
        for rise, role in ((0.34, SHADE), (0.6, ACCENT)):
            inlay(s, side, role, run, lambda z, t: 6 + (s.bed(z) - 6) * (rise + 0.075 * t))


def platform(s):
    """Gather two peep-toe panels around a cast ring, above a deep platform sole."""
    s.sole(height=39, heel=55, width=1.045, style="block", role=SOLE, rim=SHADE)
    point = ankle(s, 162, 32, SHADE)
    buckle(s, point, 1.2, 0.33, 36, METAL)
    stays(s, 162, 53, 32)
    for side in (-1, 1):
        def panel(t, d, h):
            spread = 0.31 + 0.69 * t
            return arch(s, side * (0.105 + 0.895 * t), 193 - 17 * t + d * spread, 1 + h)

        steps = np.linspace(0, 1, 13)
        band(s, MAIN, panel, steps, 69, 5)
        for d in (-26, 26):
            s.tube(ACCENT, [panel(t, d, 5.3) for t in steps], 1.7, 5)
        run = (15, 25, 43, 61, 80, 105, 127, 150, 169, 190, 213, 230, 254)
        inlay(s, side, ACCENT, run, lambda z, t: s.bed(z) - 25 + 3 * t)
    frame = []
    for a in np.linspace(0, 2 * pi, 23):
        x, z = 5 + 13.5 * np.sin(a), 193 + 14 * np.cos(a)
        frame.append((x, s.skin(z, x) + 6, z))
    s.tube(GOLD, frame, 3.8, 8)
    heel_band(s, ACCENT, 8, 7, 30.5, 35.8)

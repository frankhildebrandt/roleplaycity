"""Interlaced leather strips between a solid heel and enclosed toe."""

import numpy as np

from footwear import ACCENT, GUM, MAIN, SHADE
from footwear.shoe import ease
from footwear.summer_parts.straps import band
from footwear.summer_parts.uppers import bind

from .flats import counter
from .openings import fitted, vamp


def huarache(s):
    """Alternate the two layers at each crossing, then tuck the ends under the toe."""
    s.sole(height=11, width=1.02, toe=6, role=GUM, rim=SHADE)
    front = vamp(s, lambda t: 212 - 27 * t**2, 0.7)
    bind(s, front, ACCENT, 2.1)
    counter(s, [(1.6, 68), (3, 68), (9, 68), (18, 66), (30, 60), (49, 48),
                (73, 35), (86, 28), (100, 19), (113, 2)], MAIN)
    for side in (-1, 1):
        def link(z, d, h):
            y = s.bed(z) + 30 - 0.11 * (z - 76) + d
            x = s.skin_side(z, y, side)
            return np.array([x + side * (h + 1), y, z])

        band(s, MAIN, link, np.linspace(65, 155, 12), 14, 3.5)

    for i, z in enumerate(range(129, 200, 17)):
        def weft(t, d, h):
            wave = (-1) ** i * np.cos(t * np.pi * 5)
            return fitted(s, t, z + d, 2.8 + 1.65 * wave + h)

        band(s, ACCENT if i % 2 == 0 else MAIN, weft, np.linspace(-1, 1, 41), 12, 2.5)

    for i in range(-4, 5):
        def warp(z, d, h):
            wave = (-1) ** i * np.cos((z - 129) * np.pi / 17)
            lift = (2.8 - 1.65 * wave) * ease((216 - z) / 12) * ease((z - 126) / 7)
            return fitted(s, 0.2 * i + d / 86, z, h + lift)

        band(s, MAIN, warp, np.linspace(127, 216, 23), 11, 2.5)
    s.tube(SHADE, [fitted(s, t, 126, 4.3) for t in np.linspace(-0.91, 0.91, 27)], 2.4)

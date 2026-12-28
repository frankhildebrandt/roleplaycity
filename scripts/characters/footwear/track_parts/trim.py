"""Cords, pull loops and vents fitted over the upper."""

import numpy as np

from footwear import ACCENT, LIGHT, LINING, METAL, SHADE
from footwear.geometry import unit
from footwear.street_parts.trim import instep, lace, tongue


def tie(s, pairs, role=LIGHT, *, lining=SHADE, eye=METAL, radius=2.2, offset=0, crossed=True):
    """Pad the open tongue and thread the lace between its facing strips."""
    first, last = pairs[0][0], pairs[-1][0]
    tongue(s, lining, [(s.throat, 28, 8), (first, 30, 5), ((first + last) / 2, 28, 4),
                       (last, 24, 2), (last + 8, 20, 1)])
    lace(s, pairs, role, radius, eye, offset=offset, crossed=crossed, rise=5, lift=1.3)


def pull(s, height, role=ACCENT, width=14, back=0):
    """Fold a strip back over the rear seam with a finger gap above the collar."""
    profile = np.array([(-31, 5), (-18, 2), (-4, 0), (12, -5), (18, -3), (20, 4), (15, 10), (0, 16), (-12, 19)])
    profile += [height, back]
    normal = unit(np.gradient(profile, axis=0))[:, ::-1] * [-1, 1]
    rings = [[(x * width / 2, *(p + d * n)) for x, d in ((-1, -1.5), (1, -1.5), (1, 1.5), (-1, 1.5))]
             for p, n in zip(profile, normal)]
    s.loft(role, rings)


def vents(s, start, rows=3, count=5, radius=2):
    """Set staggered perforations into the crown of the toe box."""
    angle = np.arange(8) * (np.pi / 4)
    hole = radius * np.c_[np.cos(angle), np.sin(angle)]
    for i in range(rows):
        for x in (np.arange(count - i) - (count - i - 1) / 2) * 10:
            z = start + i * 10 + 0.012 * x**2
            ring = np.array([instep(s, z + dz, x + dx, 0.85) for dx, dz in hole])
            s.loft(LINING, [ring - [0, 2, 0], ring])

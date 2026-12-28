"""Rolled fabric, leather and toe posts for the exposed foot."""

from math import pi

import numpy as np

from footwear import MAIN, SHADE
from footwear.extra_parts.trim import instep as surface


def instep(s, t, z, extra):
    """Press thick strap ends into the footbed just inside its bevel."""
    point = surface(s, t, z, extra)
    if abs(t) > 0.9:
        anchor = 0.815 * s.edge(z, t) + 0.5 * t * extra
        point[0] += (anchor - point[0]) * ((abs(t) - 0.9) / 0.1) ** 2
    return point


def padded(s, role, point, steps, width, thickness, columns=3):
    """Turn the two long edges of a soft strap around to its underside."""
    edge = width / 2
    radius = min(thickness * 0.45, width * 0.22)
    row = np.linspace(radius - edge, edge - radius, columns)
    profile = ([(d, thickness) for d in row] + [(edge, thickness / 2)]
               + [(d, 0) for d in reversed(row)] + [(-edge, thickness / 2)])
    s.loft(role, [[point(t, d, h) for d, h in profile] for t in steps])


def saddle(s, z, width, bias=0, thickness=5):
    """Return the curved surface so hardware and binding follow the same last."""
    def point(t, d, h):
        return instep(s, t, z + d + t * bias, 1 + h)

    padded(s, MAIN, point, np.linspace(-1, 1, 21), width, thickness, 5 if width > 36 else 3)
    return point


def post(s):
    """Set an oval post between toes one and two and return the strap junction."""
    angle = np.arange(10) * pi / 5
    section = np.c_[0.8 * (np.sin(angle) + np.cos(angle)), np.zeros_like(angle), 2.4 * np.cos(angle)]
    base = np.array([-13.35, s.bed(227) - 1, 227])
    top = np.array([-13.35, s.skin(227, -13.35) + 4, 227])
    s.loft(SHADE, [base + section, top - [0, 7, 0] + section, top + section * [3, 1, 1.5]])
    return top

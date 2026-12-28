"""Shared instep straps and sole stripes."""

import numpy as np

from footwear.summer_parts.platforms import inlay
from footwear.summer_parts.straps import arch, band


def stripe(s, side, role, depth, width):
    """Follow the pitch of the bed with a narrow stripe embedded in the rim."""
    run = (9, 25, 43, 61, 80, 105, 127, 150, 169, 190, 213, 230, 254)
    inlay(s, side, role, run, lambda z, t: s.bed(z) - depth + width * t)


def instep(s, t, z, extra):
    """Take up slack over the smaller toes while preserving the sock envelope."""
    point = arch(s, t, z, extra)
    pressure = np.interp(z, (108, 121, 145, 164, 183), (0, 0.9, 1, 0.6, 0))
    point[1] -= pressure * np.interp(t, (-1, -0.3, 0, 0.34, 0.65, 1), (0, 0, 2.8, 8, 7, 0))
    return point


def strap(s, z, bias, role, lift=0):
    """Bury both ends in the quarters and allow room for a second strap to cross."""
    def point(t, d, h):
        p = instep(s, t, z + bias * t + d, 0.9 + h + lift * (1 - t * t))
        p[0] *= 1 - max(0, abs(t) - 0.71) * 0.6
        return p

    band(s, role, point, np.linspace(-0.94, 0.94, 21), 13)
    return point

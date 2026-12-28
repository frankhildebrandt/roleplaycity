"""Fit the open patterns to the compressed instep on a high platform."""

import numpy as np

from footwear.extra_parts.trim import instep as strap
from footwear.shoe import ease


def pressure(z):
    """Vary the fit along the arch, tapering to zero at the ankle and toe joints."""
    return np.interp(z, (112, 134, 154, 171, 190), (0, 1, 4, 3.2, 0))


def anchor(shoe, side, z, extra):
    """Seat both faces of the strap inside the bevel, including the piping."""
    x = 0.78 * shoe.edge(z, side) + side * extra * 0.68
    return np.array([x, shoe.bed(z) - 3.5, z])


def instep(shoe, t, z, extra):
    """Follow the lift of the big toe and press the strap over the smaller toes."""
    if abs(t) == 1:
        return anchor(shoe, t, z, extra)
    point = strap(shoe, t, z, extra)
    point[1] -= pressure(z) * np.interp(t, (-1, -0.3, 0, 0.4, 0.75, 1), (0, 0.12, 0.5, 1.65, 0.9, 0))
    point[1] += 1.8 * ease((z - 205) / 14) * ease((0.2 - t) / 0.6) * (1 - t * t)
    return point


def settle(shoe):
    """Lower the leather and its fittings together, keeping the welt and shin fixed."""
    for i, (role, points, faces) in enumerate(shoe.patches):
        x, y, z = points.T
        center, width, depth = shoe.skin_section(z)
        side = (x - center) / width
        arch = ease((y - shoe.bed(z)) / (0.7 * depth))
        slack = pressure(z) * np.interp(side, (-1, -0.5, 0, 0.6, 1.15), (0, 0.35, 0.85, 1.45, 0.6))
        slack += np.interp(z, (114, 139, 168, 205, 235), (0, 4.5, 4.4, 2, 0))
        slack += np.interp(z, (115, 146, 183, 230), (0, 5, 3, 0)) * ease(side)
        fitted = points.copy()
        fitted[:, 1] -= arch * slack
        shoe.patches[i] = role, fitted, faces

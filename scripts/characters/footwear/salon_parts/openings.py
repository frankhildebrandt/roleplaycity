"""Fit straps and low-cut vamps to the same exposed instep on both rigs."""

import numpy as np

from footwear import ACCENT, MAIN
from footwear.extra_parts.trim import instep
from footwear.geometry import strips
from footwear.shoe import ease
from footwear.summer_parts.straps import band
from footwear.summer_parts.uppers import toe


def fitted(s, t, z, extra):
    """Take up slack above the smaller toes and leave room for the sock at the crown."""
    point = instep(s, t, z, extra)
    slack = np.interp(t, [0, 0.21, 0.4, 0.58, 0.78, 1], [0, 5, 6.7, 5.4, 0.8, 0])
    pull = slack * ease((159 - z) / 42)
    point[0] -= 0.68 * pull
    point[1] -= 0.82 * pull
    return point


def ribbon(s, z, bias, lift=0):
    """Raise the overpass of crossing straps only where the two strips overlap."""
    def point(t, d, h):
        rise = lift * ease((0.39 - abs(t)) / 0.29)
        p = fitted(s, t, z + bias * t + d, 0.9 + h + rise)
        height = p[1] - s.bed(p[2])
        inset = 0.79 + 0.11 * ease((height - 9) / 10)
        edge = inset * s.edge(p[2], t) + t * h * 0.7
        p[0] += (edge - p[0]) * ease((abs(t) - 0.7) / 0.22)
        return p

    band(s, ACCENT, point, np.linspace(-1, 1, 31), 13, 3.8, 3)
    return point


def leather(s, t, z, power):
    """Blend the shaped toe into a closer fit along the throat of the shoe."""
    point = toe(s, t, z, power)
    weight = ease((202 - z) / 46) * ease((1 - abs(t)) / 0.25)
    if weight:
        point += weight * (fitted(s, t, z, 4.5) - point)
    return point


def vamp(s, opening, power):
    """Cut a continuous neckline and round the tip without a separate cap seam."""
    angles = np.linspace(1, -1, 25)
    start = opening(angles)
    depths = np.vstack((np.linspace(start, 233, 9, endpoint=False),
                        np.linspace(np.full_like(angles, 233), s.length - 5, 8),
                        np.full_like(angles, s.length - 1.8)))
    rows = np.array([[leather(s, t, z, power) for t, z in zip(angles, row)] for row in depths])
    tip = rows[-2:, :, 0]
    inside, outside = tip[:, -1:], tip[:, :1]
    curve = np.sign(angles) * np.abs(np.sin(angles * np.pi / 2)) ** power
    tip[:] = (inside + outside + (outside - inside) * curve) / 2
    end = rows[-1, [0, -1]].mean(axis=0) + [0, 0, 0.75]
    points = rows.reshape(-1, 3)
    ids = np.arange(len(points) - len(angles), len(points) - 1)
    cap = np.c_[ids, ids + 1, np.full_like(ids, len(points))]
    s.mesh(MAIN, np.vstack((points, end)), np.vstack((strips(*rows.shape[:2], False), cap)))
    return rows[0]

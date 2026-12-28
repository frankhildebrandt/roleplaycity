"""Folded collars, a hanging hood and a fluted peplum."""

import numpy as np

from complexion import fade
from dresses.bindings import roll_neck, shifted
from dresses.shell import loops, unit
from underwear.panels import BAND, CLOTH, STITCH


def section(shell, height, angles):
    """Interpolate along a horizontal seam, carrying every joint and morph into the folds."""
    values = shell.rows[0]
    a = shell.faces[0]
    b = np.roll(a, -1, axis=1)
    y = values[:, 1]
    crossing = (y[a] < height) & (y[b] >= height)
    left, right = values[a[crossing]], values[b[crossing]]
    t = (height - left[:, 1]) / (right[:, 1] - left[:, 1])
    seam = left + t[:, None] * (right - left)
    around = np.arctan2(seam[:, 0], -seam[:, 2] - 0.032)
    return np.column_stack([np.interp(angles, around, v, period=2 * np.pi) for v in seam.T])


def peplum(shell, shoulder):
    """Fan twelve rounded box pleats out from the waistband to a double hem."""
    angle = np.linspace(0, 2 * np.pi, 96, endpoint=False)
    top = section(shell, shoulder - 0.307, angle)
    lower = section(shell, shoulder - 0.390, angle)
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    folds = 0.018 * np.cos(12 * angle)
    rows = []
    for t in (0, 0.12, 0.48, 0.84, 0.93, 1):
        radius = 0.006 + 0.064 * t + folds * t**1.4
        edge = shifted(top + t * (lower - top), radius[:, None] * radial)
        edge[:, 1] -= t * (0.057 + 0.027 * np.sin(angle)**2 + folds * 0.19)
        rows.append(edge)
    lining = [shifted(row, -0.005 * radial) for row in rows[::-1]]
    shell.facing(rows + lining[:-1], [BAND, CLOTH, CLOTH, STITCH, BAND, STITCH,
                                     BAND, STITCH, CLOTH, CLOTH], lining[-1])


def collar(shell, style, shoulder):
    """Extend the highest opening and keep the folded edges clear of the shared neck seam."""
    points = shell.rows[0]
    neck = max(loops(shell.faces[0]), key=lambda edge: points[edge, 1].mean())
    edge = points[neck].copy()
    for _ in range(3):
        edge = (np.roll(edge, 1, axis=0) + 2 * edge + np.roll(edge, -1, axis=0)) / 4
    if style == "bell":
        roll_neck(shell, edge, shoulder)
        return
    x, y, z = edge[:, :3].T
    radial = unit(np.column_stack((x, np.zeros_like(y), z + 0.025)))
    if style in ("fisher", "track"):
        stand = shifted(edge, 0.004 * radial)
        stand[:, 1] = shoulder + (0.075 if style == "fisher" else 0.099) + 0.13 * (y - shoulder)
        turn = shifted(stand, 0.006 * radial + [0, -0.004, 0])
        base = shifted(edge, 0.013 * radial + [0, -0.009, 0])
        inside = shifted(edge, -0.005 * radial)
        shell.facing([stand, turn, base], [STITCH, BAND], inside)
        return
    rear = fade(-0.09, 0.042, z)
    shoulders = fade(0.038, 0.104, y - shoulder)
    drape = np.column_stack((0.28 * x, np.zeros_like(x), 0.055 + 0.012 * np.cos(x * 65)))
    rows = []
    for step, spread, drop in ((0, 0, 0), (0.13, 0.57, -0.015), (0.31, 1, -0.005),
                               (0.69, 0.91, 0.081), (0.93, 0.48, 0.153), (1, 0.23, 0.165)):
        offset = (0.014 + 0.016 * step) * radial + spread * rear[:, None] * drape
        offset[:, 1] = 0.012 - 0.044 * step - drop * rear - 0.047 * shoulders * spread
        rows.append(shifted(edge, offset))
    inside = shifted(edge, -0.014 * radial + [0, -0.021, 0])
    shell.facing(rows, [BAND, STITCH, CLOTH, CLOTH, BAND], inside)

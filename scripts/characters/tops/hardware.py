"""Lacing, clasps and embroidered motifs on the opaque front panel."""

import numpy as np

from dresses.details import line
from layers_trim import Facing
from underwear.panels import BAND, BUTTON, STITCH


def eyelet(front, x, y, radius=0.005, lift=0.007):
    """Turn a tubular metal rim around one pin. The fabric underneath stays intact."""
    origin = front.pin([[x, y]], lift)
    angle = np.linspace(0, 2 * np.pi, 12, endpoint=False)
    direction = np.column_stack((np.cos(angle), np.sin(angle), np.zeros_like(angle)))
    wire, inward = 0.002, np.array([0, 0, 1])
    if isinstance(front, Facing):
        origin = front.pin([[x, y]], 0)
        along, across, normal = front.axes_at(origin)
        origin[:, :3] += (0.001 + lift * front.relief) * normal
        direction = direction[:, :2] @ np.array([along, across])
        wire, inward = min(0.0017, radius * 0.2), -normal
    rows = []
    for roll in np.linspace(0, 2 * np.pi, 6, endpoint=False):
        ring = np.repeat(origin, len(angle), axis=0)
        ring[:, :3] += (radius + wire * np.cos(roll)) * direction
        ring[:, :3] += wire * np.sin(roll) * inward
        rows.append(front.shell.add(ring))
    for start, end in zip(rows, rows[1:] + rows[:1]):
        front.shell.band(start, end, BUTTON)


def lacing(front, shoulder):
    """Cross two ribbons at alternating depths between the boned eyelet strips."""
    levels = shoulder - np.linspace(0.119, 0.331, 7)
    for side in (-1, 1):
        x = side * 0.027
        front.tape(line([x, levels[0] + 0.015], [x, levels[-1] - 0.013], 24), 0.016, STITCH)
        for y in levels:
            eyelet(front, x, y)
        for i, (start, end) in enumerate(zip(levels, levels[1:])):
            a = x * (-1)**i
            front.tape(line([a, start], [-a, end], 6), 0.005, BAND, 0.011 + side * 0.0015)


def brooch(front, x, y, radius):
    """Fold a rosette from tapered petals and cap its centre with a domed rivet."""
    for angle in np.linspace(0, 2 * np.pi, 8, endpoint=False):
        axis = np.array([np.cos(angle), np.sin(angle)]) * radius
        t = np.linspace(0.13, 1, 5)
        centre = [x, y] + t[:, None] * axis
        width = 0.035 + 0.19 * np.sin(np.pi * t)
        edge = width[:, None] * axis[::-1] * [-1, 1]
        front.patch(centre - edge, centre + edge, BAND, 0.014)
    front.button(x, y, radius * 0.34, 0.017)


def sail(front, x, y):
    """Stitch two triangular sails over a curved gunwale."""
    for side in (-1, 1):
        mast = line([x + side * 0.001, y + 0.027], [x + side * 0.001, y - 0.010], 6)
        reach = line([x + side * 0.002, y + 0.025], [x + side * 0.023, y - 0.010], 6)
        front.patch(mast, reach, BAND if side == 1 else BUTTON, 0.005)
    t = np.linspace(-1, 1, 12)
    front.tape(np.column_stack((x + 0.027 * t, y - 0.021 + 0.005 * t**2)), 0.006, BAND)


def stays(front, shoulder):
    """Radiate paired busks from the waist into a pointed Gothic yoke."""
    for side in (-1, 1):
        for x, height in ((0.104, 0.054), (0.067, 0.087)):
            path = line([side * x, shoulder - height], [side * 0.003, shoulder - 0.228], 17)
            front.tape(path, 0.009, BAND, 0.006)
        for y in (0.272, 0.309, 0.346):
            front.button(0.016 * side, shoulder - y, 0.006)
    brooch(front, 0, shoulder - 0.223, 0.029)

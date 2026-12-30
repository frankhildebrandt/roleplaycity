"""Folded collars, a hanging hood, tapered fringe and a fluted peplum."""

import numpy as np

from complexion import fade
from dresses.bindings import roll_neck, shifted
from dresses.shell import loops, unit
from underwear.panels import BAND, CLOTH, STITCH


def section(shell, height, angles, faces=None):
    """Interpolate along a horizontal seam, carrying every joint and morph into the folds."""
    values = shell.rows[0]
    a = shell.faces[0] if faces is None else faces
    b = np.roll(a, -1, axis=1)
    y = values[:, 1]
    crossing = (y[a] < height) & (y[b] >= height)
    left, right = values[a[crossing]], values[b[crossing]]
    t = (height - left[:, 1]) / (right[:, 1] - left[:, 1])
    seam = left + t[:, None] * (right - left)
    around = np.arctan2(seam[:, 0], -seam[:, 2] - 0.032)
    return np.column_stack([np.interp(angles, around, v, period=2 * np.pi) for v in seam.T])


def fringe(shell, piece, shoulder):
    """Hang tapered ribbons from the hem, sampling waist weights below it so they follow the belly."""
    angle = np.linspace(0, 2 * np.pi, 40, endpoint=False)
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    tangent = np.column_stack((np.cos(angle), np.zeros_like(angle), np.sin(angle)))
    torso = piece.faces[(abs(piece.values["x"][piece.faces]) < 200).all(axis=1)]
    rows = []
    for t in (0, 0.21, 0.62, 1):
        row = section(shell, shoulder - 0.215 - 0.092 * t, angle, torso)
        row[:, 1] += t * (0.012 * np.cos(10 * angle) + 0.023 * np.sin(angle)**2)
        row[:, :3] += (0.016 * t - 0.001) * radial + (0.007 * t**2 * np.sin(5 * angle))[:, None] * tangent
        edge = tangent * (0.0075 - 0.003 * t)
        rows.append((shifted(row, edge), shifted(row, -edge), shifted(row, -0.003 * radial)))
    right, left, lining = np.array(rows).transpose(1, 2, 0, 3)
    for i, (a, b, c) in enumerate(zip(right, left, lining, strict=True)):
        role = BAND if i % 4 == 0 else CLOTH
        first, last, back = shell.facing([a, b], [role], c, closed=False)
        shell.flounces.append((back, np.stack((first, last))))


def pleat_hips(piece):
    """Release twelve pleats in the actual hip panel, with less spread beside the wrists."""
    v = piece.values
    x, _, z = v["untucked"].T
    angle = np.arctan2(x, -z - 0.032)
    fall = fade(146, -12, v["hem"]) * fade(230, 178, abs(v["x"]))
    side = np.sin(angle)**2
    pleat = (0.013 - 0.007 * side) * np.cos(12 * angle + 0.6 * fall + 0.5 * np.sin(3 * angle))
    radius = fall * (0.031 - 0.020 * side + pleat)
    v["outer"][:, 0] += radius * np.sin(angle)
    v["outer"][:, 2] -= radius * np.cos(angle)
    v["outer"][:, 1] -= fall * (0.012 + 0.024 * side + 0.24 * pleat)


def peplum(shell, shoulder):
    """Anchor the pleated panel below the firm waistband, including the corset's boning."""
    if shell.fall is not None:
        drop = shoulder - shell.rows[0][:, 1]
        shell.fall *= fade(0.315, 0.389, drop)[:, None]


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
    if style in ("fisher", "track", "mandarin"):
        stand = shifted(edge, 0.004 * radial)
        if style == "mandarin":
            notch = fade(0.026, 0, abs(x)) * fade(0, -0.070, z)
            stand[:, 1] += 0.028 - 0.023 * notch - 0.016 * fade(0.025, 0.065, y - shoulder)
        else:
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

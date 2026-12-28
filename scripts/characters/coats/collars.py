"""Fold the neckline out to a knit rib, standing collar, dropped hood or pleated fan."""

import numpy as np

from complexion import fade
from dresses.bindings import shifted
from dresses.shell import loops
from dresses.skirt import sample
from underwear.panels import BAND, CLOTH, STITCH


def neckline(shell, steps):
    """Evenly space pins on the collar opening, carrying all morph and joint data."""
    values = shell.rows[0]
    neck = max(loops(shell.faces[0]), key=lambda edge: values[edge, 1].mean())
    edge = values[neck].copy()
    for _ in range(4):
        edge = (np.roll(edge, 1, axis=0) + 2 * edge + np.roll(edge, -1, axis=0)) / 4
    angle = np.linspace(0, 2 * np.pi, steps, endpoint=False)
    return sample(edge, angle), angle


def hood(shell, edge, radial, shoulder, style):
    """Drape the sides back into a broad pocket, with a higher storm flap on the raincoat."""
    rear = fade(-0.77, 0.87, radial[:, 2])
    drop = {"record": 0.121, "down": 0.177, "rain": 0.211, "wind": 0.153}[style]
    height = 0.087 if style == "rain" else 0.048
    start = shifted(edge, -0.003 * radial)
    throat = fade(-0.56, -1, radial[:, 2])
    start[:, 1] = shoulder + height + 0.028 * rear - 0.042 * throat**3
    depth = 0.037 + 0.021 * radial[:, 2] - 0.019 * fade(0.50, 1, radial[:, 2])
    spread = np.column_stack((0.081 * radial[:, 0], np.zeros(len(edge)), depth))
    rows = [start]
    for t, puff, turn in ((0.09, 0.33, 0.012), (0.25, 0.97, 0.032), (0.64, 1.0, 0.040),
                          (0.89, 0.84, 0.035), (1.0, 0.66, 0.022)):
        row = shifted(start, turn * radial + puff * rear[:, None] * spread)
        row[:, 1] += t * (edge[:, 1] - start[:, 1] - 0.029 - drop * rear)
        row[:, 1] += 0.024 * np.sin(t * np.pi) * (1 - rear - throat)
        rows.append(row)
    inside = shifted(edge, -0.007 * radial + [0, -0.025, 0])
    shell.facing(rows, [BAND, CLOTH, CLOTH, STITCH, BAND], inside)


def fan(shell, edge, radial, angle):
    """Raise two pleated wings, leaving room for long hair at the nape."""
    reach = fade(-0.95, 0.26, radial[:, 2]) * fade(0.82, 0.39, radial[:, 2])
    fold = 0.020 * np.cos(16 * angle)
    width = 0.013 + reach * (0.113 + fold)
    top = shifted(edge, width[:, None] * radial)
    top[:, 1] += 0.016 + reach * (0.162 + 0.49 * fold)
    base = shifted(edge, 0.008 * radial + [0, -0.011, 0])
    tip = shifted(top, 0.007 * radial + [0, -0.004, 0])
    inside = shifted(edge, -0.006 * radial)
    shell.facing([top, tip, 0.88 * tip + 0.12 * base, base], [STITCH, BAND, CLOTH], inside)


def collar(shell, cut, shoulder):
    """Roll the collar round the same opening, including its return into the shoulder seam."""
    kind = cut.collar
    edge, angle = neckline(shell, 64 if kind == "fan" else 36)
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    if kind in ("hood", "storm"):
        return hood(shell, edge, radial, shoulder, cut.style)
    if kind == "fan":
        return fan(shell, edge, radial, angle)
    height = {"rib": 0.021, "lapel": 0.039, "stand": 0.085, "shirt": 0.044, "shawl": 0.055}[kind]
    width = {"rib": 0.013, "lapel": 0.024, "stand": 0.016, "shirt": 0.032, "shawl": 0.043}[kind]
    top = shifted(edge, -0.003 * radial)
    if kind == "stand":
        top[:, 1] = shoulder + height - 0.039 * fade(-0.44, -1, radial[:, 2])
    else:
        top[:, 1] += 0.006 + (height - 0.008) * fade(-0.69, 0.90, radial[:, 2])
    turn = shifted(top, 0.008 * radial + [0, -0.003, 0])
    base = shifted(edge, width * radial + [0, -0.005, 0])
    inside = shifted(edge, -0.008 * radial + [0, -0.003, 0])
    trim = CLOTH if kind in ("shirt", "stand") else BAND
    shell.facing([top, turn, base], [STITCH, trim], inside)

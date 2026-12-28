"""Neck ruffs, scalloped mantles and the raised velvet collar of the tailcoat."""

import numpy as np

from dresses.skirt import sample

from .fabric import ACCENT, BAND, LACE, PEARL, PRINT, STITCH


def drape(shell, rows, materials, closed=True):
    """Join the rows of a double-sided mantle, leaving the front open when needed."""
    rims = [shell.add(row) for row in rows]
    for a, b, material in zip(rims[:-1], rims[1:], materials, strict=True):
        shell.band(a, b, material, closed)


def ruff(shell, neck, shoulder):
    """Pleat two tiers around the neck. Each pleat is a real ridge in the silhouette."""
    a = np.linspace(0, 2 * np.pi, 80, endpoint=False)
    s, c, wave = np.sin(a), np.cos(a), np.cos(16 * a)
    base = sample(neck, a)
    for layer in (0, 1):
        rows = []
        for t in (0, 0.53, 0.91, 1):
            r = 0.078 + t * (0.117 - 0.028 * layer)
            y = shoulder + 0.110 + 0.016 * layer - (0.016 + 0.058 * c**2) * t
            row = base.copy()
            row[:, :3] = np.column_stack((s * r, y + 0.018 * t * wave, -0.023 - c * r * 0.87))
            rows.append(row)
        drape(shell, rows, [BAND, LACE, (ACCENT, PRINT)[layer]])


def standing(shell, neck, shoulder):
    """Open the two points in front of the neck and fan the velvet up behind the ears."""
    a = np.linspace(0.94, 2 * np.pi - 0.94, 47)
    s, c = np.sin(a), np.cos(a)
    root = sample(neck, a)
    rows = [root]
    for t in (0.27, 0.66, 0.90, 1):
        row = root.copy()
        tip = np.exp(-((c - 0.28) / 0.23)**2)
        r = 0.087 + 0.105 * t + 0.028 * tip * t
        row[:, :3] = np.column_stack((r * s, shoulder + 0.040 + (0.134 - 0.052 * c + 0.067 * tip) * t,
                                      -0.013 - r * c + 0.024 * t))
        rows.append(row)
    drape(shell, rows, [PRINT, ACCENT, ACCENT, PEARL], False)


def mantle(shell, neck, block, style):
    """Open wool, feathers and leaf panels from the throat onto both shoulders."""
    points = {"pumpkin": 9, "forest": 12, "fjord": 10, "owl": 16, "dragon": 12}
    count = points[style]
    a = np.linspace(0, 2 * np.pi, 6 * count, endpoint=False)
    width = block.model.joints["upperarm_r"][0]
    s, c = np.sin(a), np.cos(a)
    layers = 2 if style in ("owl", "forest") else 1
    base = sample(neck, a)
    for layer in range(layers):
        wave = np.cos(a * count + np.pi * layer)
        depth = (1 + wave) * 0.5
        if style != "owl":
            depth = depth**2
        fall = {"pumpkin": 0.070, "forest": 0.106, "fjord": 0.109, "owl": 0.145, "dragon": 0.082}[style]
        point = 0.010 if style == "fjord" else 0.064
        if style == "pumpkin":
            point = 0.088
        throat = base.copy()
        throat[:, 0] += 0.003 * layer * s
        throat[:, 2] -= 0.003 * layer * c
        rows = [throat]
        for t in (0.27, 0.60, 0.91, 1):
            row = base.copy()
            width_at_hem = width + (0.080 if style in ("owl", "dragon") else 0.047)
            radius = width_at_hem + 0.025 * depth - 0.028 * layer
            reach = 0.171 + 0.020 * depth + 0.013 * layer
            length = fall + depth * point - 0.057 * layer
            y = block.shoulder + 0.084 + 0.043 * s**2 - t**1.85 * (0.049 + length * (0.090 + 0.91 * c**2))
            y += 0.025 * layer + 0.006 * wave * np.sin(np.pi * t)
            x = s * (0.079 + t * (radius - 0.079))
            z = -0.025 - c * (0.075 + (reach - 0.075) * t**0.72)
            row[:, :3] = np.column_stack((x, y, z))
            rows.append(row)
        main = ACCENT if style == "pumpkin" or layer else PRINT
        edge = LACE if style in ("fjord", "owl") else STITCH
        drape(shell, rows, [main, main, main if style != "fjord" else BAND, edge])


def collar(shell, neck, block, style):
    if style == "jester":
        ruff(shell, neck, block.shoulder)
    elif style == "raven":
        standing(shell, neck, block.shoulder)
    elif style in ("pumpkin", "forest", "fjord", "owl", "dragon"):
        mantle(shell, neck, block, style)

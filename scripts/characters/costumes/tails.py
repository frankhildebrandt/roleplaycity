"""Open coats and petal overskirts worn over the fully closed trousers."""

import numpy as np

from complexion import fade
from dresses.skirt import weights

from .collars import drape
from .edges import belt_width, ring
from .fabric import ACCENT, BAND, LACE, PEARL, PRINT, STITCH


def outline(style, angle):
    """Return the drop of each hem, the half-width and the finished colour bands."""
    front, side = np.cos(angle), np.sin(angle)
    if style == "fjord":
        return 0.244 + 0.169 * front**6, 0.237, [ACCENT, PRINT, BAND, PRINT, ACCENT]
    if style == "raven":
        tail = np.exp(-((abs(side) - 0.37) / 0.34)**2)
        return 0.13 + 0.29 * (1-front)**2 / 4 + 0.24 * tail, 0.254, [PRINT, PRINT, PRINT, ACCENT, PRINT]
    if style == "forest":
        return 0.257 + 0.064 * np.cos(12 * angle), 0.261, [BAND, PRINT, PRINT, ACCENT, STITCH]
    if style == "stars":
        return 0.234 + 0.406 * (1-front) / 2, 0.310, [PRINT, PRINT, PRINT, LACE, ACCENT]
    if style == "owl":
        return 0.186 + 0.144 * (1-front) / 2 + 0.027 * np.cos(16 * angle), 0.241, [PRINT, PRINT, BAND, LACE, ACCENT]
    if style == "bloom":
        return 0.393 + 0.058 * np.cos(9 * angle), 0.374, [PRINT, PRINT, ACCENT, LACE, PEARL]
    if style == "aurora":
        return 0.374 + 0.155 * np.sin(angle + 0.92) + 0.068 * np.cos(4 * angle), 0.324, [PRINT, ACCENT, PRINT, LACE, ACCENT]
    if style == "dragon":
        return 0.195 + 0.052 * np.cos(10 * angle), 0.232, [PRINT, PRINT, ACCENT, PRINT, PEARL]


def tails(shell, block, cut):
    """Mark the free panels for hip and knee drape, leaving the waist under the belt."""
    style = cut.style
    gap = {"raven": 1.49, "stars": 0.68}.get(style, 0)
    count = 80 if style == "owl" else 60
    a = np.linspace(gap, 2 * np.pi - gap, count, endpoint=bool(gap))
    pattern = outline(style, a)
    if pattern is None:
        return
    drop, width, materials = pattern
    x, z = np.sin(a), np.cos(a)
    depth_at_belt = belt_width(style) / 2
    start = ring(shell, block.waist - depth_at_belt + 0.005, a)
    ease = 0.008 if style == "stars" else 0.004
    start[:, 0] += ease * x
    start[:, 2] -= ease * z
    rows, colors = [start], []
    previous = 0
    folds = {"forest": 12, "bloom": 9, "owl": 16, "dragon": 10}.get(style, 8)
    for end, trim in zip((0.18, 0.53, 0.84, 0.965, 1), materials):
        steps = max(1, round(drop.max() * (end - previous) / 0.067))
        for t in np.linspace(previous, end, steps + 1)[1:]:
            row = start.copy()
            fall = t * (drop - depth_at_belt + 0.005)
            sweep = fade(-0.010, 0.133, fall)
            fold = np.cos(a * folds) * (0.015 if style in ("forest", "bloom", "aurora") else 0.008) * t
            spread = (width - 0.216) * t**1.8
            radius = 0.206 + (0.010 + spread) * fade(0.236, 0.374, fall) + fold
            depth = 0.150 + 0.20 * spread + fold + 0.013 * x**2
            if style == "bloom":
                radius += 0.038 * np.sin(np.pi * t) * fade(0.235, 0.395, fall)
                depth += 0.021 * np.sin(np.pi * t)
            row[:, 0] += (x * radius - start[:, 0]) * sweep + x * 0.005 * t
            row[:, 1] = start[:, 1] - fall
            row[:, 2] += (-0.021 - z * depth - start[:, 2]) * sweep - z * 0.005 * t
            row[:, 3:15] *= 1 - 0.55 * fade(0.16, 0.42, fall)[:, None]
            blend = fade(0.005, 0.123, fall)[:, None]
            pivots = row[:, :3].copy()
            pivots[:, 1] -= 0.063 * fade(0.015, -0.110, pivots[:, 2]) * fade(0, 0.195, fall)
            row[:, 15:] += (weights(block.model, pivots, cut) - row[:, 15:]) * blend
            rows.append(row)
            colors.append(trim)
        previous = end
    first = shell.count
    drape(shell, rows, colors, not gap)
    shell.tail = first, shell.count

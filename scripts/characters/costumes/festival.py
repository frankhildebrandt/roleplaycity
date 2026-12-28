"""Tailoring and props for the harbour, circus, pumpkin festival and clockwork suit."""

import numpy as np

from .fabric import ACCENT, BAND, PEARL, PRINT
from .ornaments import badge, buckle, star


def sailor(front, shoulder, waist):
    """Turn a white scarf over the V and tie its two ends below the collar."""
    point = shoulder - 0.151
    for side in (-1, 1):
        outer = np.linspace([side * 0.139, shoulder + 0.030], [side * 0.006, point], 13)
        inner = np.linspace([side * 0.081, shoulder + 0.028], [side * 0.004, point + 0.072], 13)
        front.patch(inner, outer, ACCENT, 0.008, 5)
        front.tape(0.82 * outer + 0.18 * inner, 0.006, PRINT, 0.010)
        tip = np.linspace([side * 0.004, point + 0.006], [side * 0.035, point - 0.087], 8)
        front.tape(tip, 0.021, ACCENT, 0.012)
        for y in (waist - 0.048, waist - 0.085):
            front.button(0.082 * side, y, 0.008, 0.009)
    front.button(0, point + 0.006, 0.017, 0.020)


def pirate(front, shoulder, waist):
    top = shoulder - 0.070
    for side in (-1, 1):
        outer = np.linspace([0.135 * side, shoulder + 0.017], [0.055 * side, waist + 0.027], 18)
        inner = np.linspace([0.082 * side, shoulder + 0.013], [0.021 * side, waist + 0.028], 18)
        front.patch(inner, outer, ACCENT, 0.009, 4)
        front.tape(outer, 0.005, PEARL, 0.012)
        for y in np.linspace(top - 0.027, waist + 0.069, 4):
            x = (0.029 + 0.23 * (y - waist)) * side
            front.tape(np.linspace([x, y], [-x + 0.009 * side, y - 0.038], 8), 0.006, PEARL, 0.015)
            front.button(x, y, 0.007, 0.018)
    front.tape(np.linspace([0.078, waist + 0.012], [0.122, waist - 0.18], 11), 0.048, BAND, 0.014)
    buckle(front, -0.022, waist, 0.093, 0.061)


def jester(front, shoulder, waist):
    for side, color in ((-1, PRINT), (1, ACCENT)):
        for y in (waist + 0.086, waist + 0.182, waist - 0.085, waist - 0.185, waist - 0.285):
            x = side * (0.071 if y > waist else 0.093)
            diamond = np.array([[0, 0.051], [0.038, 0], [0, -0.051], [-0.038, 0]])
            badge(front, diamond + [x, y], color if y > waist else ACCENT - color, 0.009)
    for y in np.linspace(waist + 0.047, shoulder - 0.079, 4):
        front.button(0, y, 0.015, 0.014)


def pumpkin(front, shoulder, waist):
    """Build the grinning lantern face from two lifted triangles and a notched crescent."""
    for side in (-1, 1):
        eye = np.array([[0.031, 0.089], [0.099, 0.097], [0.079, 0.162]])
        eye[:, 0] *= side
        badge(front, eye + [0, waist], ACCENT, 0.012)
        front.button(0.066 * side, waist + 0.112, 0.006, 0.020)
    badge(front, np.array([[-0.020, 0.043], [0, 0.081], [0.020, 0.043]]) + [0, waist], ACCENT, 0.013)
    x = np.linspace(-0.140, 0.140, 29)
    y = (x / 0.140)**2
    top = -0.031 + 0.076 * y + 0.021 * ((abs(x) > 0.024) & (abs(x) < 0.059))
    bottom = -0.075 + 0.115 * y + 0.024 * (abs(x) < 0.019)
    front.patch(np.column_stack((x, waist + top)), np.column_stack((x, waist + bottom)), ACCENT, 0.013)


def clock(front, shoulder, waist):
    for side in (-1, 1):
        front.tape(np.linspace([side * 0.113, shoulder], [side * 0.078, waist + 0.021], 15), 0.033, ACCENT, 0.010)
        front.button(side * 0.081, waist + 0.053, 0.012, 0.015)
    x, y = -0.026, waist + 0.145
    star(front, x, y, 0.099, 16, ACCENT, 0.012, 0.82)
    star(front, x, y, 0.070, 14, PRINT, 0.019, 1)
    for a in np.arange(12) * np.pi / 6:
        front.button(x + 0.056 * np.cos(a), y + 0.056 * np.sin(a), 0.004, 0.027)
    for dx, dy in ((0.039, 0.027), (-0.023, 0.027)):
        front.tape(np.linspace([x, y], [x+dx, y+dy], 5), 0.007, ACCENT, 0.027)
    front.button(x, y, 0.007, 0.033)
    star(front, 0.075, y + 0.068, 0.040, 10, PEARL, 0.015, 0.72)
    buckle(front, 0, waist, 0.072, 0.036)

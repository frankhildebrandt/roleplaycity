"""Pleated seashells, dragon scales and butterfly embroidery."""

import numpy as np

from dresses.bindings import shifted

from .fabric import ACCENT, BAND, PEARL, PRINT
from .ornaments import badge, plate, star


def reef(front, shoulder, waist):
    """Spread shell ribs to a scalloped rim above the waist."""
    base = np.array([0, waist + 0.061])
    for i in range(-4, 5):
        a = i * 0.137
        r = 0.197 - 0.007 * abs(i)
        rim = np.array([[-0.009, 0.027], [-0.015, r - 0.004], [0, r + 0.007], [0.015, r - 0.004], [0.009, 0.027]])
        s, c = np.sin(a), np.cos(a)
        badge(front, rim @ [[c, -s], [s, c]] + base, ACCENT if i % 2 else BAND, 0.016, 0.013)
    front.button(0, waist + 0.079, 0.020, 0.031)
    for side in (-1, 1):
        for x in (0.034, 0.069, 0.107):
            front.button(x * side, waist - 0.035 - 0.50 * x * side, 0.008)


def fins(shell, legs):
    """Keep both tapered fins attached to the outer point of each moving trouser cuff."""
    for ids in legs:
        limb = shell.rows[0][ids]
        side = np.sign(limb[:, 0].mean())
        root = ids[np.argmax(side * limb[:, 0])]
        edge = shell.rows[0][root]
        first = shell.count
        for i in range(2):
            outline = [[0, 0.004], [0.051, 0.032], [0.108, 0.124], [0.060, 0.114], [0.008, 0.184]]
            x, y = np.array(outline).T * (1 - 0.30 * i)
            offsets = np.column_stack((side * (x - 0.022), y + 0.079 * i, 0.36 * x + 0.014 * i))
            rim = shifted(np.repeat(edge[None], len(x), axis=0), offsets)
            hub = shifted(rim.mean(axis=0, keepdims=True), [0, 0, -0.035])
            plate(shell, rim, hub, PRINT if i else BAND)
        shell.bindings.append((root, slice(first, shell.count)))


def moth(front, shoulder, waist):
    for side in (-1, 1):
        for sign in (-1, 1):
            wing = np.array([[0.004, 0], [0.049, 0.049], [0.111, 0.076],
                             [0.095, 0.022], [0.064, 0.003]])
            wing *= [side, sign * (1.0 if sign > 0 else 0.77)]
            badge(front, wing + [0, waist + 0.155], ACCENT, 0.012, 0.014)
            front.button(0.071 * side, waist + 0.155 + 0.035 * sign, 0.011, 0.026)
    for y in np.linspace(waist + 0.112, waist + 0.207, 5):
        front.button(0, y, 0.008, 0.016)
    for side in (-1, 1):
        front.tape(np.linspace([0, waist + 0.209], [0.025 * side, shoulder - 0.058], 6), 0.006, ACCENT)


def dragon(front, shoulder, waist):
    """Stack pointed plates from the lower ribs to the neck."""
    for i in range(4):
        x = np.linspace(-0.070 - i * 0.013, 0.070 + i * 0.013, 14)
        y = waist + 0.071 + i * 0.044 + 0.43 * abs(x)
        top = np.column_stack((x, y + 0.038))
        edge = np.column_stack((x, y - 0.023 + 0.013 * np.cos(x * 84)))
        front.patch(top, edge, PRINT if i % 2 else ACCENT, 0.012 + i * 0.004, 3)
        front.tape(edge, 0.008, PEARL, 0.015 + i * 0.004)
    star(front, 0, waist, 0.033, 6, PEARL, 0.019)

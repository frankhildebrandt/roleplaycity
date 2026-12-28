"""Motifs for the Nordic, woodland and masquerade costumes."""

import numpy as np

from .fabric import ACCENT, BAND, LACE, PEARL, PRINT
from .ornaments import badge, buckle, star


def fjord(front, shoulder, waist):
    """Piece an eight-pointed knit star from eight separate lozenges."""
    y = waist + 0.139
    for a in np.arange(8) * np.pi / 4:
        s, c = np.sin(a), np.cos(a)
        shape = np.array([[0, 0.009], [0.021, 0.052], [0, 0.096], [-0.021, 0.052]])
        badge(front, shape @ [[c, -s], [s, c]] + [0, y], ACCENT)
    for x in (-0.098, 0.098):
        for h in (0.058, 0.128, 0.198):
            star(front, x, waist + h, 0.020, 4, BAND, 0.010, 0.65)
    buckle(front, 0, waist, 0.092, 0.062)


def raven(front, shoulder, waist):
    """Fold a three-tier lace jabot between pointed lapels."""
    for side in (-1, 1):
        inside = np.linspace([side * 0.063, shoulder + 0.016], [side * 0.015, waist + 0.035], 13)
        outside = np.linspace([side * 0.143, shoulder + 0.017], [side * 0.022, waist + 0.026], 13)
        front.patch(inside, outside, PRINT, 0.012, 5)
        front.tape(inside, 0.007, PEARL, 0.016)
        for h in (0.054, 0.104, 0.154):
            front.button(0.082 * side, waist + h, 0.009, 0.011)
    for i in range(3):
        x = np.linspace(-0.042, 0.045, 13) * (1 - 0.11 * i)
        base = shoulder - 0.025 - 0.041 * i
        low = base - 0.067 + 10 * x**2 + 0.005 * np.cos(x * 320)
        front.patch(np.column_stack((x, np.full_like(x, base))), np.column_stack((x, low)), LACE, 0.025 - i*0.006, 2)
    front.button(0, shoulder - 0.032, 0.017, 0.033)


def forest(front, shoulder, waist):
    a = np.linspace([0.110, shoulder - 0.056], [-0.114, waist + 0.013], 21)
    front.tape(a, 0.021, ACCENT, 0.008)
    for i, (x, y) in enumerate(a[4:-1:2]):
        side = 1 if i % 2 else -1
        leaf = np.array([[0, 0], [0.030, 0.002], [0.055, 0.028], [0.027, 0.023]])
        leaf[:, 0] *= side
        badge(front, leaf + [x, y], ACCENT, 0.013, 0.008)
    for x in (-0.065, 0, 0.065):
        front.button(x, waist, 0.010, 0.015)


def stars(front, shoulder, waist):
    """Trace a crescent with two arcs that taper to fine points."""
    a = np.linspace(0.71, 2 * np.pi - 0.71, 26)
    centre = [-0.025, waist + 0.170]
    outer = np.column_stack((0.082 * np.cos(a), 0.082 * np.sin(a)))
    inner = outer.copy()
    inner[:, 0] += 0.038 * np.sin(np.linspace(0.025, np.pi - 0.025, len(a)))
    front.patch(outer + centre, inner + centre, ACCENT, 0.013, 4)
    for x, y, radius in ((0.036, 0.164, 0.039), (0.090, 0.228, 0.019), (-0.094, 0.067, 0.018),
                         (0.085, 0.080, 0.025), (0.015, 0.046, 0.012)):
        star(front, x, waist + y, radius, 5, ACCENT)
    buckle(front, 0, waist, 0.076, 0.044)


def owl(front, shoulder, waist):
    for i in range(3):
        x = np.linspace(-0.104 + i * 0.016, 0.104 - i * 0.016, 21)
        y = waist + 0.153 - i * 0.043 + 0.59 * abs(x)
        top = np.column_stack((x, y))
        edge = np.column_stack((x, y - 0.031 - 0.008 * np.cos(x * 135)))
        front.patch(top, edge, (BAND, ACCENT, BAND)[i], 0.016 - i * 0.004, 2)
    star(front, 0, waist + 0.153, 0.025, 6, PEARL, 0.022)


def bloom(front, shoulder, waist):
    """Overlap two whorls of raised petals around a domed centre."""
    for i in range(12):
        a = i * np.pi / 6
        s, c = np.sin(a), np.cos(a)
        petal = np.array([[0, 0.013], [0.025, 0.041], [0.021, 0.083], [0, 0.106],
                          [-0.021, 0.083], [-0.025, 0.041]]) * (0.75 if i % 2 else 1)
        shape = petal @ [[c, -s], [s, c]] + [0, waist + 0.166]
        badge(front, shape, BAND if i % 2 else ACCENT, 0.011 + (i % 2) * 0.013, 0.020)
    front.button(0, waist + 0.166, 0.031, 0.045)
    for side in (-1, 1):
        front.tape(np.linspace([0, waist + 0.026], [side * 0.11, waist + 0.071], 10), 0.007, ACCENT)


def aurora(front, shoulder, waist):
    for i in range(4):
        x = np.linspace(-0.117, 0.108, 16)
        y = waist + 0.147 - 0.031 * i - x * 0.53 + 0.028 * np.sin(25 * x)
        front.tape(np.column_stack((x, y)), 0.014, (PRINT, PEARL, ACCENT, BAND)[i], 0.012)
    for x, level in ((0.006, 0.223), (-0.066, 0.19), (0.082, 0.212)):
        star(front, x, waist + level, 0.029, 4, PEARL)

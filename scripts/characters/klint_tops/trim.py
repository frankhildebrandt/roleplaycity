"""Closures, boning and hanging folds in shoulder-relative millimetres."""

import numpy as np

from needlework import FACING
from tops.hardware import brooch, eyelet
from tops.night_folds import chain
from underwear.panels import BAND, CLOTH, STITCH


def darts(panel, upper, waist, hem, *, start=108, width=4, role=STITCH):
    for side in (-1, 1):
        panel.tape([(side * upper, start), (side * waist, 279), (side * hem, 382)], width, role, 2.8)


def fasten(panel, x, start, end, count, radius=5):
    for y in np.linspace(start, end, count):
        panel.stud(x, y, radius, 6)


def ring(panel, x, y, radius):
    eyelet(panel.surface, *panel.xy([x, y]), radius * 0.001, 0.009)


def flower(panel, x, y, radius):
    brooch(panel.surface, *panel.xy([x, y]), radius * 0.001)


def links(panel, start, end, drop, count):
    t = np.linspace(0, 1, count + 1)
    curve = np.linspace(start, end, count + 1)
    curve[:, 1] += 4 * drop * t * (1 - t)
    chain(panel.surface, panel.xy(curve))
    for point in (start, end):
        panel.stud(*point, 6, 8)


def folds(panel, left, right, sag, width, count, role=CLOTH):
    """Hang bias folds at different depths from two pins, closing each rolled edge."""
    t = np.linspace(0, 1, 29)
    arc = 4 * t * (1 - t)
    for i in range(count):
        line = np.linspace(left, right, len(t))
        line[:, 1] += (sag + i * width) * arc + 5 * i
        a = panel.xy(line)
        line[:, 1] += 5 + width * arc
        b = panel.xy(line)
        pin = panel.surface.pin
        crease = pin(a, 0.003)
        peak = pin(0.35 * a + 0.65 * b, 0.008 + 0.011 * arc)
        lip = pin(b, 0.007 + 0.006 * arc)
        panel.shell.facing([crease, peak, lip], [role, BAND], pin((a + b) / 2, -0.002), closed=False)


def lattice(panel, centre, spread, start, end, rows):
    """Fasten two intersecting laces between raised stays."""
    levels = np.linspace(start, end, rows)
    for side in (-1, 1):
        x = centre + side * spread
        panel.tape([(x, start - 9), (x, end + 9)], 16, FACING, 3)
        for y in levels:
            panel.stud(x, y, 4, 7)
        for a, b in zip(levels, levels[1:]):
            panel.tape([(x, a), (2 * centre - x, b)], 5, BAND, 7 + side)

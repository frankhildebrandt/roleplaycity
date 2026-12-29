"""Lightweight, closed details pinned to the original front or back panel."""

import numpy as np

from needlework import FACING, applique, piping
from underwear.panels import BAND, BUTTON, CLOTH, STITCH


def placket(front, start, end, count, *, x=0, width=21, role=CLOTH):
    """Fold one edge above the other and keep the last button clear of the waistband."""
    front.tape([(x, start), (x, end)], width, role, 2.4)
    line = x - width / 2
    front.tape([(line, start), (line, end)], 1.8, STITCH, 3.2)
    for y in np.linspace(start + 14, end - 31, count):
        front.stud(x, y, 4.9, 3.6)


def pocket(panel, x, y, width, depth, *, slope=0, flap=0, role=CLOTH):
    """Shape the mitred corners and cut the flap independently of the pocket slope."""
    t = np.linspace(0, 1, 6)
    half = width / 2 - 9 * np.maximum(0, 5 * t - 4)
    a = np.column_stack((x - half, y + depth * t - slope / 2))
    b = np.column_stack((x + half, y + depth * t + slope / 2))
    applique(panel, a, b, role, 2.7, 5)
    panel.tape([*a, *b[::-1]], 2.0, STITCH, 4.0)
    if flap:
        hinge = np.linspace(a[0], b[0], 7)
        lip = hinge.copy()
        lip[:, 1] += 13 + flap * (1 - abs(np.linspace(-1, 1, len(lip))))
        applique(panel, hinge - [0, 3], lip, BAND, 5, 3)
        panel.stud(x, y + flap + 5, 4.3, 5.7)
    else:
        panel.tape([a[0], b[0]], 6.5, BAND, 4.0)


def zip_pull(panel, line, width=15):
    """Run the metal track between two lips and hinge its short pull at the top."""
    panel.tape(line, width, FACING, 2.8)
    piping(panel, line, 3.8, BUTTON, 4.1)
    x, y = line[0]
    panel.tape([(x, y), (x + 6, y + 23)], 8, BAND, 5.4)
    panel.stud(x + 6, y + 21, 3.1, 5.9)


def gauge(panel, x, y, scale=1):
    """Schottmaß's open measuring corner with two unequal ticks."""
    for line, width, role in (
        ([(-26, -20), (-26, 19), (27, 19)], 8, BAND),
        ([(-8, -15), (-8, 6)], 6, STITCH),
        ([(10, -5), (10, 6)], 6, STITCH),
    ):
        panel.tape(np.multiply(line, scale) + [x, y], width * scale, role, 3.5)


def nib(panel, x, y):
    """Federkai's split pen nib doubles as an evening lapel."""
    panel.tape([(x - 11, y - 10), (x - 13, y), (x, y + 16),
                (x + 13, y), (x + 11, y - 10)], 4.8, BAND, 2.5)
    panel.tape([(x, y + 10), (x, y - 2)], 3, STITCH, 2.8)
    panel.stud(x, y - 4, 3.5, 2.7)


def prism(panel, x, y, scale=1):
    """Bruchlicht's offset halves leave a jagged gap for a beam of stage light."""
    for side in (-1, 1):
        angle = np.linspace(-1.26, 1.26, 9)
        arc = np.column_stack((side * np.cos(angle), np.sin(angle))) * 29
        panel.tape(arc * scale + [x, y + side * scale * 7], scale * 8, BAND, 2.4)
    cut = [(4, -26), (-5, -4), (6, 3), (-3, 25)]
    panel.tape(np.multiply(cut, scale) + [x, y], 4 * scale, BUTTON, 2.7)

"""Fold the collar around the nape, leaving the full centre front open."""

import numpy as np

from complexion import fade
from dresses.bindings import shifted
from underwear.panels import BAND, CLOTH, STITCH

from .collars import neckline


def fold(panel, side, rows, role=BAND, lift=9):
    """Raise a mirrored facing from rows of height, inner edge and outer edge in millimetres."""
    y, inner, outer = np.array(rows).T
    edge = np.column_stack((side * outer, y))
    panel.patch(np.column_stack((side * inner, y)), edge, role, lift)
    return edge


def points(panel, side, long=False):
    """Fold a shirt collar into short square or long Western points."""
    tip = 99 if long else 70
    edge = fold(panel, side, [(-75, 89, 99), (-42, 80, 107), (-17, 78, 111), (12, 77, 117), (29, 86, 128),
                              (49, 98, 125), (tip, 115, 118)], CLOTH, 12)
    panel.tape(edge, 5, STITCH, 15)
    panel.stud(side * 115, tip - 14, 5, 17)


def lacing(panel, side, start, count):
    """Cross two leather thongs through a pair of studded rows."""
    for i in range(count + 1):
        y = start + 35 * i
        for a, b in ((102, 143), (143, 102)):
            panel.stud(side * a, y, 6, 14)
            if i < count:
                panel.tape([(side * a, y), (side * b, y + 35)], 6, BAND, 9 if a < b else 12)


def hood(shell, edge, shoulder, radial, style):
    """Open out the hood across the shoulders and fold the crown back towards its lining."""
    drop, width = {"zip": (0.138, 0.065), "parka": (0.209, 0.082),
                   "diagonal": (0.163, 0.048), "puffer": (0.160, 0.092)}.get(style, (0.155, 0.067))
    rear = np.clip((radial[:, 2] + 0.5) / 1.5, 0, 1)
    top = shifted(edge, 0.005 * radial)
    top[:, 1] = shoulder + 0.081 + 0.044 * fade(-0.5, 0.15, radial[:, 2]) - 0.066 * rear**3
    rows = [top]
    for t, puff in ((0.09, 0.47), (0.23, 0.93), (0.54, 1), (0.87, 0.85), (1, 0.61)):
        row = shifted(top, 0.016 * t * radial)
        row[:, 0] += width * puff * radial[:, 0] * np.sqrt(rear)
        row[:, 1] -= t * (0.055 + rear * drop)
        row[:, 2] += rear * (0.040 * puff + 0.023 * t)
        rows.append(row)
    inner = shifted(edge, -0.003 * radial + [0, -0.018, 0])
    shell.facing(rows, [BAND, STITCH, CLOTH, CLOTH, BAND], inner, closed=False)


def collar(shell, guide, shoulder, cut, role=CLOTH):
    """Level the stand above the neckline, then roll the outside over the shoulder seam."""
    edge, angle = neckline(guide, 48)
    edge, angle = edge[8:-7], angle[8:-7]
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    if cut.collar in ("hood", "storm"):
        return hood(shell, edge, shoulder, radial, cut.style)
    height, width = {
        "rib": (0.094, 0.015), "lapel": (0.126, 0.034), "shirt": (0.118, 0.043),
        "stand": (0.150, 0.016), "shawl": (0.131, 0.035),
    }[cut.collar]
    top = shifted(edge, -0.003 * radial)
    top[:, 1] = shoulder + height - 0.055 * fade(0.45, -0.72, radial[:, 2])
    top[:, 1] -= (0.038 if cut.collar == "stand" else 0.024) * fade(0.2, 1, radial[:, 2])
    top[:, 1] = np.maximum(top[:, 1], edge[:, 1] + 0.007)
    turn = shifted(top, 0.009 * radial + [0, -0.004, 0])
    spread = 0.008 + (width - 0.008) * fade(-0.49, 0.15, radial[:, 2])
    outside = shifted(edge, spread[:, None] * radial + [0, -0.011, 0])
    inside = shifted(edge, -0.004 * radial + [0, -0.015, 0])
    shell.facing([top, turn, outside], [STITCH, BAND if cut.collar == "rib" else role], inside, closed=False)

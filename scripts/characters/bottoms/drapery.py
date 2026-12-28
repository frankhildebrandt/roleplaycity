"""Weighted double-faced folds for the hip scarf, asymmetric wrap and flared inserts."""

import numpy as np

from complexion import fade
from dresses.bindings import shifted
from dresses.shell import strip
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .applique import panel
from .hardware import Mount


def lined(shell, rows, trims):
    """Turn a thin return along the entire perimeter, including both fluted side edges."""
    outside = np.array([shell.add(row) for row in rows])
    inside = np.array([shell.add(shifted(row, [0, 0, 0.003])) for row in rows])
    for i, trim in enumerate(trims):
        grid = strip(outside[i], outside[i + 1], closed=False)
        shell.panel(grid, np.repeat(trim, 2)[:, None] if np.ndim(trim) else trim)
        shell.panel(strip(inside[i], inside[i + 1], closed=False)[:, ::-1], STITCH)

    def edge(grid):
        return np.r_[grid[0], grid[1:, -1], grid[-1, -2::-1], grid[-2:0:-1, 0]]

    shell.band(edge(inside), edge(outside), STITCH)


def wrap(view, scarf):
    """Pin each fold to the nearer thigh. The scarf tip hangs past the short trouser leg."""
    u = np.linspace(0, 1, 31)
    rows = []
    end = 101 + 593 * u**1.35 - 209 * u**10
    for t in (*np.linspace(0, 0.89, 15), 0.92, 0.95, 0.974, 1.0):
        if scarf:
            d = 41 + 340 * t + (u - 0.5) * (71 - 60 * t)
            width = 148 - 141 * t**1.22
            across = (u - 0.5) * width + 6 - 18 * t
            pleat = (1 - 0.91 * t) * 0.010 * np.cos(6 * np.pi * u + 2.6 * t)
            xy = view.leg(1, np.minimum(222, d), across).T
        else:
            d = (11 + 42 * u) * (1 - t) + end * t
            xy = view.leg(1, d, 114 * u - 53).T
            pivot = -0.110 + 0.212 * u
            xy[:, 0] += (pivot - xy[:, 0]) * fade(170, 15, d)
            pleat = (0.003 + 0.018 * t) * np.cos(9 * np.pi * u - 3.3 * t + 1.4 * u**2)
        row = view.pin(xy, 0.012)
        row[:, 1] = view.pattern.hip - view.pattern.scale * d
        row[:, 2] -= pleat + (0.021 if scarf else 0.034) * t**1.7
        if not scarf:
            row[:, 0] += 0.061 * u**2 * t**1.4
        rows.append(row)
    body = CLOTH
    if scarf:
        body = np.full(len(u) - 1, CLOTH)
        body[:4] = body[-4:] = (BAND, STITCH, STITCH, BAND)
    lined(view.shell, rows, [body] * 14 + [STITCH, BAND, BUTTON, CLOTH])
    Mount(view, rows[0][len(u) // 2, :2], 0.024).ring([1, 0], 24, 16, 4)


def pleats(view, side, fan):
    """Open a narrow knee insert into a bell or gather box pleats under a clasp."""
    u = np.linspace(-1, 1, 25)
    rows = []
    for t in (*np.linspace(0, 0.90, 12), 0.947, 0.969, 1.0):
        d = 139 + 397 * t if fan else 469 + 368 * t
        width = 20 + 85 * t if fan else 6 + 58 * t**1.6
        depth = d - (28 if fan else 4) * t * u**2
        xy = view.leg(side, depth, width * u).T
        row = view.pin(xy, 0.008)
        folds = (0.016 if fan else 0.008) * np.cos((5 if fan else 3) * np.pi * u)
        row[:, 2] -= t * (folds + 0.016) + 0.004 * (1 - u**2)
        rows.append(row)
    face = CLOTH if fan else BAND
    lined(view.shell, rows, [face] * 11 + [STITCH, BAND, face])
    at = rows[0][len(u) // 2, :2]
    view.button(*at, 0.012 if fan else 0.009, 0.018)


def sash(front):
    """Gather two staggered rows of braid into one oval ring."""
    hip = front.pattern.hip
    t = np.linspace(0, 1, 25)
    for i in range(2):
        x = -0.137 + 0.242 * t
        y = hip - 0.012 - 0.007 * t - 0.022 * i * (1 - t) - (0.053 + 0.031 * i) * np.sin(t * np.pi)
        front.tape(np.column_stack((x, y)), 0.017, BAND if i == 0 else STITCH, 0.015 - 0.007 * i)
    front.pad([-0.132, hip - 0.023], 0.019, 0.053, 0.021, BAND)
    for level in (-0.008, -0.038):
        front.button(-0.132, hip + level, 0.005, 0.022)
    Mount(front, [0.104, hip - 0.019], 0.019).ring([0.85, 0.41], 24, 18, 5)
    for side in (-1, 1):
        for d in (151, 196, 241):
            front.button(*front.leg(side, d, -side * 21), 0.009, 0.008)


def decorate(shell, pattern, cut):
    if cut.style in ("scarf", "drape"):
        with panel(shell, pattern, 42 if cut.style == "scarf" else 47) as view:
            wrap(view, cut.style == "scarf")
    elif cut.style == "harem":
        with panel(shell, pattern) as front:
            sash(front)
    elif cut.style in ("bell", "fan"):
        for side in (-1, 1):
            with panel(shell, pattern, (55 if cut.style == "fan" else 36) * side) as view:
                pleats(view, side, cut.style == "fan")

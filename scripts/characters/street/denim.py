"""Topstitch the fly, welt, watch pocket and back pockets in the finished bind pose."""

import numpy as np

from bottoms.applique import panel
from bottoms.drapery import lined
from dresses.shell import unit
from underwear.panels import BAND, CLOTH, STITCH


def twin(view, path, lift=0.005):
    """Leave a narrow line of the underlying denim between both rows of thread."""
    normal = unit(np.gradient(path, axis=0))[:, ::-1] * [-1, 1]
    for sign in (-1, 1):
        view.tape(path + 0.003 * sign * normal, 0.0023, STITCH, lift)


def keeper(view, x, top, band):
    """Bar-tack each end where the belt loop rejoins the shell."""
    run = np.linspace([x, top], [x, top - band - 0.009], 7)
    view.tape(run, 0.017, BAND, 0.009)
    for end in run[[0, -1]]:
        view.tape(np.linspace(end - [0.008, 0], end + [0.008, 0], 3), 0.003, STITCH, 0.012)


def front_pockets(view, cut, line, rivets=True):
    """Fit the scoop openings to the hip with a small folded watch pocket on the right."""
    t = np.linspace(0, 1, 15)
    for sign in (-1, 1):
        centre = line + 0.014 * sign if cut.style == "mini" else line
        x = sign * (0.084 + 0.062 * t**1.45)
        y = centre - 0.005 - 0.058 * (1 - (1 - t)**2)
        lip = np.column_stack((x, y))
        twin(view, lip)
        for xy in lip[[1, -1]] if rivets else ():
            view.button(*xy, 0.0044, 0.011)
        if sign == 1:
            edge = np.linspace([0.105, centre - 0.024], [0.141, centre - 0.028], 7)
            view.tape(edge, 0.011, BAND)
            view.tape(edge - [0, 0.002], 0.002, STITCH, 0.007)


def fly(view, cut, line):
    """Turn the curved double seam towards the centre and finish the buttonhole."""
    t = np.linspace(0, 1, 17)
    depth = min(0.109, line - view.pattern.hip + 0.112)
    curve = np.column_stack((0.032 * (1 - t**5), line - 0.005 - depth * t))
    twin(view, curve)
    view.tape(np.linspace([-0.009, line + 0.025], [-0.009, line - depth - 0.013], 18), 0.003, STITCH)
    if cut.style != "low":
        height = line + cut.band * 0.0005
        view.tape(np.linspace([0, height], [0.037, height], 6), 0.004, STITCH)
        view.button(0.005, height, 0.011, 0.012)


def back_pocket(view, cut, side, rivets=True):
    """Turn the lower corners into the pointed welt and rivet both upper corners."""
    low = cut.style == "low"
    centre = np.array([side * (0.098 if low else 0.090), view.pattern.hip - (0.133 if low else 0.076)])
    width = 0.131 if low else 0.106
    height = 0.119 if low else 0.078
    u = np.linspace(-1, 1, 15)
    top = centre + np.column_stack((width * 0.5 * u, 0.5 * height + 0.009 * side * u))
    lower = top.copy()
    lower[:, 1] -= height + (0.006 if low else 0.018) * (1 - abs(u))
    rows = [view.pin(edge, 0.005) for edge in np.linspace(top, lower, 12)]
    lined(view.shell, rows, [CLOTH] * (len(rows) - 1))
    view.tape(lower + [0, 0.004], 0.0025, STITCH, 0.008)
    ends = top[[1, -2]] - [0, 0.009]
    twin(view, np.linspace(*ends, 12), 0.009)
    for xy in ends:
        if rivets:
            view.button(*xy, 0.004, 0.012)
        view.tape(np.linspace(xy, xy - [0, height - 0.010], 12), 0.0025, STITCH, 0.009)
    curve = np.column_stack((0.42 * width * u, -0.024 + 0.017 * abs(u)))
    view.tape(centre + curve, 0.0025, STITCH, 0.011)


def details(shell, pattern, cut, *, rivets=True):
    band = 0.001 * cut.band
    top = pattern.hip + 0.001 * cut.rise
    dip = 0.014 if cut.cropped else 0.007
    with panel(shell, pattern, fitted=True) as front:
        front_pockets(front, cut, top - band - 0.003, rivets)
        fly(front, cut, top - band - dip)
        if cut.style != "low":
            for sign in (-1, 1):
                slope = sign * 0.009 if cut.style == "mini" else 0
                keeper(front, sign * 0.069, top - 0.015 + slope, band)
    with panel(shell, pattern, 180, fitted=True) as back:
        for sign in (-1, 1):
            back_pocket(back, cut, sign, rivets)
            if cut.style != "low":
                slope = -sign * 0.013 if cut.style == "mini" else 0
                keeper(back, sign * 0.102, top - 0.005 + slope, band)
        if cut.style != "low":
            keeper(back, 0, top - 0.005, band)

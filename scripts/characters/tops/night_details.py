"""Add raised front panels and jewellery to the fitted nightlife garments."""

import numpy as np

from dresses.applique import Surface
from dresses.details import line, placket
from dresses.shell import unit
from layers_trim import Facing
from underwear.panels import BAND, BUTTON, STITCH

from . import night_folds as folds
from .halters import nape
from .hardware import eyelet


def tux(front, y, scale):
    """Turn satin lapels into long points framing two rows of brass buttons."""
    for side in (-1, 1):
        x = side * scale
        inside = line([0.097 * x, y - 0.008], [0.006 * x, y - 0.186], 12)
        outside = line([0.136 * x, y - 0.014], [0.015 * x, y - 0.208], 12)
        outside[:4, 0] += x * np.array([0.001, -0.016, 0.021, 0.015])
        front.patch(inside, outside, BAND, 0.009)
        front.tape(outside, 0.004, STITCH, 0.012)
        for i in range(3):
            front.button(side * (0.046 - 0.007 * i), y - 0.233 - i * 0.064, 0.008)


def busk(front, y, scale):
    """Follow the points of the corsage with six curved ribs and a row of hook closures."""
    t = np.linspace(0, 1, 15)
    for side in (-1, 1):
        for width, drop in ((0.090, 0.064), (0.055, 0.090), (0.015, 0.116)):
            end = 0.452 - 0.51 * width
            x = side * width * scale * (1 - 0.23 * np.sin(2.61 * t))
            front.tape(np.column_stack((x, y - drop - (end - drop) * t)), 0.009, BAND, 0.006)
    for h in y - np.linspace(0.138, 0.386, 5):
        hook = np.array([[-0.017, h], [0.004, h], [0.014, h + 0.005], [0.014, h + 0.012]])
        front.tape(hook, 0.004, BUTTON, 0.010)
        front.button(-0.016, h, 0.005, 0.011)


def harness(front, piece, y, scale):
    """Thread four stitched straps through a central ring on the closed tee."""
    back = Facing(front.shell, back=True)
    for side in (-1, 1):
        x = side * scale
        folds.shoulder(front.shell, piece, [y - 0.046, -0.025], 0.092 * x, 0.029 * x, 0.014, 0.0017, 24)
        back.tape(line([0.092 * x, y - 0.045], [-0.111 * x, y - 0.291], 18),
                  0.027, BAND, 0.006 + 0.002 * side)
        for panel in (front, back):
            panel.button(0.092 * x, y - 0.046, 0.009, 0.010)
        high = line([0.092 * x, y - 0.044], [0.014 * side, y - 0.143], 12)
        low = line([0.014 * side, y - 0.187], [0.117 * x, y - 0.291], 11)
        for path in (high, low):
            front.tape(path, 0.029, BAND, 0.007)
            front.tape(path + [0.012 * side, 0], 0.003, STITCH, 0.010)
            for point in (path[3], path[5]):
                front.button(*point, 0.004, 0.011)
    eyelet(front, 0, y - 0.165, 0.030, 0.014)


def tavern(front, y):
    """Lace a tapering centre panel from the squared neckline down to the waist."""
    levels = y - np.linspace(0.135, 0.348, 6)
    x = np.linspace(0.048, 0.024, len(levels))
    for side in (-1, 1):
        front.tape(line([side * x[0], levels[0]], [side * x[-1], levels[-1]], 16), 0.017, BAND)
        for i, h in enumerate(levels):
            front.button(side * x[i], h, 0.005, 0.013)
            if i:
                path = line([-side * x[i - 1], levels[i - 1]], [side * x[i], h], 6)
                front.tape(path, 0.008, STITCH, 0.009 + 0.002 * side)


def net(front, y, scale):
    """Cross two sets of cords at slightly different heights over the opaque diamond."""
    for side in (-1, 1):
        for step in np.linspace(-1, 1, 9):
            t = np.linspace(-1, 1, 10)
            x = 0.053 * scale * (t + step)
            row = y - 0.136 + side * 0.056 * (t - step)
            front.tape(np.column_stack((x, row)), 0.004, STITCH, 0.006 + 0.0015 * side)


def slash(shell, piece, front, y, scale):
    """Leave a shoulder open between uneven bands and turn the ripped edges over intact cloth."""
    back = Facing(shell, back=True)
    for start, run, half in ((0.039, 0.064, 0.008), (0.117, 0.024, 0.005)):
        folds.shoulder(shell, piece, [y - 0.121, -0.025], start * scale, run * scale, half, 0.001)
        for panel in (front, back):
            panel.button(start * scale, y - 0.121, half, 0.009)
    t = np.linspace(-1, 1, 13)
    for i in range(3):
        upper = np.column_stack((t * (0.117 - i * 0.016), y - 0.193 - 0.043 * i + t * 0.034))
        lower = upper.copy()
        lower[:, 1] -= 0.003 + (1 - t*t) * (0.017 + 0.006 * np.sin(23 * t + i))
        torn(front, upper, lower)


def torn(front, upper, lower):
    """Bind the jagged edge to the same strip so the stitching cannot float off the tear."""
    t = np.linspace(0, len(upper) - 1, 2 * len(upper) - 1)
    upper, lower = (np.column_stack([np.interp(t, np.arange(len(row)), c) for c in row.T])
                    for row in (upper, lower))
    edge = 0.002 * unit(np.gradient(lower, axis=0))[:, ::-1] * [1, -1]
    middle = (upper + lower - edge) / 2
    rows = [front.pin(upper, 0.004), front.pin(middle, 0.004), front.pin(lower - edge, 0.004),
            front.pin(lower + edge, 0.005)]
    front.shell.facing(rows, [BAND, BAND, STITCH], front.pin(middle, -0.002), closed=False)


def decorate(shell, block, style, piece):
    front = Surface(shell) if style in ("cape", "cowl") else Facing(shell)
    y, scale = block.shoulder, block.width / 0.175
    if style == "chains":
        folds.chains(shell, piece, y, scale)
    elif style == "cowl":
        folds.cowl(front, y, scale)
    elif style == "tux":
        tux(front, y, scale)
    elif style == "ring":
        eyelet(front, 0, y - 0.092, 0.027, 0.012)
        for side in (-1, 1):
            path = line([side * 0.019, y - 0.111], [side * 0.119 * scale, y - 0.180], 12)
            front.tape(path, 0.014, BAND, 0.007)
            front.button(*path[-1], 0.008, 0.010)
        nape(shell, piece, y)
    elif style == "busk":
        busk(front, y, scale)
    elif style == "harness":
        harness(front, piece, y, scale)
    elif style == "tavern":
        tavern(front, y)
    elif style == "knot":
        placket(front, y - 0.118, y - 0.202, 2)
        folds.blouse(shell, piece, y)
    elif style == "net":
        net(front, y, scale)
    elif style == "slash":
        slash(shell, piece, front, y, scale)
    elif style == "cape":
        folds.cape(front, y, scale)

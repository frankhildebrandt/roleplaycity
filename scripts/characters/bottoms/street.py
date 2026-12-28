"""Denim yokes, wallet chain, skateboard straps and expandable cargo pockets."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .applique import panel
from .hardware import Mount
from .sport import openings


def fasten(front, hip):
    """Turn a curved fly under the waistband and add the two front belt loops."""
    t = np.linspace(0, 1, 13)
    x = 0.024 * (1 - t**5)
    y = hip - 0.009 - 0.089 * t
    front.tape(np.column_stack((x, y)), 0.005, STITCH)
    front.tape(np.linspace([0, hip - 0.007], [0, hip - 0.098], 12), 0.004, STITCH)
    front.button(0, hip + 0.002, 0.008, 0.006)
    for sign in (-1, 1):
        centre = np.array([sign * 0.074, hip - 0.009])
        front.pad(centre, 0.018, 0.040, 0.007)


def denim(back, side, hip, high):
    """Cut two pentagonal hip pockets and double-stitch their turned top edge."""
    at = np.array([side * 0.090, hip - (0.092 if high else 0.122)])
    back.pad(at, 0.109, 0.089 if high else 0.116, 0.008, CLOTH, STITCH, point=0.022)
    y = 0.033 if high else 0.044
    back.tape(np.linspace(at + [-0.051, y], at + [0.051, y], 12), 0.005, BAND, 0.011)
    for sign in (-1, 1):
        back.button(*(at + [sign * 0.047, y]), 0.004, 0.014)
        seam = np.linspace(at + [0, -0.025], at + [sign * 0.038, -0.009], 5)
        back.tape(seam, 0.004, STITCH, 0.011)


def chain(view, start, end):
    """Space the links at equal arc-length along the sagging chain."""
    t = np.linspace(0, 1, 80)
    path = start + t[:, None] * (end - start)
    path[:, 1] -= 0.137 * 4 * t * (1 - t)
    span = np.r_[0, np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))]
    knots = np.linspace(0, span[-1], 19)
    path = np.column_stack([np.interp(knots, span, coord) for coord in path.T])
    for i, (xy, direction) in enumerate(zip(path, np.gradient(path, axis=0))):
        Mount(view, xy, 0.014).ring(direction, 13, 7, 2.2, 0.93 if i % 2 else 0)
    for xy in (start, end):
        view.button(*xy, 0.008, 0.020)


def strap(view, side, drop, width):
    """Hang a doubled webbing strap and close the turn with a small buckle."""
    t = np.linspace(0, 1, 26)
    depth = 46 + drop * 4 * t * (1 - t) + 99 * t
    path = view.leg(side, depth, side * (114 * t - 55)).T
    view.tape(path, width, BAND, 0.019)
    centre = path[5]
    view.pad(centre, width + 0.012, 0.023, 0.025, BUTTON)
    view.tape(np.linspace(centre + [-0.007, 0], centre + [0.007, 0], 3), 0.006, STITCH, 0.029)


def decorate(shell, pattern, cut):
    hip, style = pattern.hip, cut.style
    if style not in ("layer", "chute"):
        with panel(shell, pattern) as front:
            fasten(front, hip)
            openings(front, hip, STITCH, 0.009)
        with panel(shell, pattern, 180) as back:
            for side in (-1, 1):
                denim(back, side, hip, style == "scarf")
    if style == "baggy":
        with panel(shell, pattern, 55) as view:
            chain(view, view.leg(1, 33, -73), view.leg(1, 111, 58))
    if style == "skate":
        with panel(shell, pattern, -46) as view:
            strap(view, -1, 276, 0.027)
        with panel(shell, pattern, 59) as view:
            view.pad(view.leg(1, 307), 0.091, 0.191, 0.013, STITCH)
    if style in ("cargo", "chute", "layer"):
        for side in (-1, 1):
            with panel(shell, pattern, 57 * side) as view:
                if style == "cargo":
                    at = view.leg(side, 268)
                    view.pocket(at, 0.135, 0.154, 0.029)
                    view.pad(at + [0, -0.011], 0.023, 0.096, 0.033)
                    view.pocket(view.leg(side, 623), 0.092, 0.102, 0.017)
                elif style == "chute":
                    strap(view, side, 320, 0.016)
                    view.pocket(view.leg(side, 241), 0.122, 0.101, 0.021)
                else:
                    at = view.leg(side, 229)
                    view.pad(at, 0.124, 0.209, 0.009, STITCH, BAND)
                    for d in (-0.041, 0.025):
                        slash = np.linspace(at + [-0.065, d], at + [0.065, d + 0.044], 12)
                        view.tape(slash, 0.015, BAND, 0.015)

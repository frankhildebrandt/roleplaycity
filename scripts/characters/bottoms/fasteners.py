"""Weighted sash ends, sailor buttons, ankle straps and corset lacing."""

import numpy as np

from underwear.panels import BAND, CLOTH, STITCH

from .applique import panel
from .hardware import Mount


def bow(front, line):
    """Bind the gathered paperbag waist with a soft knot and two unequal hanging ends."""
    t = np.linspace(0, 1, 18)
    for side in (-1, 1):
        x = side * (0.012 + 0.052 * t + 0.016 * np.sin(np.pi * t))
        y = line - 0.018 - (0.176 + side * 0.033) * t
        front.tape(np.column_stack((x, y)), 0.031, BAND, 0.021)
        x = side * (0.014 + 0.048 * np.sin(t * np.pi))
        y = line + 0.019 * np.cos(t * np.pi) + side * 0.010 * np.sin(t * np.pi)
        front.tape(np.column_stack((x, y)), 0.022, STITCH, 0.030)
    front.pad([0, line], 0.043, 0.053, 0.038, BAND)


def bib(front, line):
    """Fasten the broad fall with two tapering rows of domed brass buttons."""
    t = np.linspace(0, 1, 17)
    for side in (-1, 1):
        x = side * (0.111 - 0.044 * t**1.5)
        y = line + 0.006 - 0.176 * t
        placket = np.column_stack((x, y))
        front.tape(placket, 0.009, STITCH)
        for xy in placket[2::4]:
            front.button(*(xy - [side * 0.019, 0]), 0.012, 0.008)


def lace(view, side):
    """Cross the two cords above a pair of studded strips on the outer shin."""
    levels = np.linspace(517, 813, 8)
    for sign in (-1, 1):
        edge = view.leg(side, np.linspace(500, 833, 20), sign * 24).T
        view.tape(edge, 0.019, BAND)
        for d in levels:
            view.button(*view.leg(side, d, sign * 24), 0.006, 0.009)
        for a, b in zip(levels, levels[1:]):
            cross = view.leg(side, np.linspace(a, b, 6), sign * np.linspace(24, -24, 6)).T
            view.tape(cross, 0.007, STITCH, 0.010 + sign * 0.002)


def sides(shell, pattern, style):
    if style == "palazzo":
        with panel(shell, pattern, 39) as view:
            at = view.leg(1, 17, -23)
            for dx, end in ((-33, 248), (19, 303)):
                view.tape(np.linspace(at, view.leg(1, end, dx), 18), 0.032, CLOTH, 0.011)
            Mount(view, at, 0.018).ring([0, 1], 29, 21, 4)
    if style not in ("laced", "riding", "pedal", "culotte"):
        return
    for side in (-1, 1):
        with panel(shell, pattern, side * 49, fitted=True) as view:
            if style == "laced":
                lace(view, side)
            elif style == "culotte":
                at = view.leg(side, 67)
                view.pad(at, 0.108, 0.032, 0.008, BAND, point=0.010)
                view.button(*at, 0.008, 0.013)
            else:
                depth = 690 if style == "riding" else 437
                strip = view.leg(side, np.linspace(depth, depth + 99, 11)).T
                view.tape(strip, 0.027, BAND)
                for xy in strip[1::4]:
                    view.button(*xy, 0.007, 0.010)

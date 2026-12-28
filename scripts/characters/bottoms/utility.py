"""Outdoor and work trousers with separate pocket constructions and closures."""

import numpy as np

from underwear.panels import BAND, BUTTON, STITCH

from . import sport, street
from .applique import panel
from .hardware import Mount


def angled(view, side):
    """Set a diagonal zip into a padded pouch with two long webbing tabs."""
    at = view.leg(side, 246)
    view.pad(at, 0.145, 0.157, 0.019, BAND, point=0.019)
    line = np.linspace(at + [-side * 0.052, 0.020], at + [side * 0.050, 0.053], 12)
    view.zipper(line, 0.024)
    for dx in (-38, 38):
        belt = view.leg(side, np.linspace(285, 365 + side * dx, 9), dx).T
        view.tape(belt, 0.019, STITCH, 0.024)
        Mount(view, belt[-1], 0.024).ring([1, 0], 12, 8, 2.5)


def convertible(view, side):
    """Put the slider of the removable leg just below a flat map pocket."""
    at = view.leg(side, 245)
    view.pad(at, 0.108, 0.144, 0.011, point=0.013)
    view.pad(at + [0, 0.052], 0.109, 0.037, 0.016, BAND, point=0.013)
    view.button(*(at + [0, 0.041]), 0.006, 0.020)
    pull = view.leg(side, 379)
    view.pad(pull, 0.020, 0.017, 0.008, BUTTON)
    Mount(view, pull + [0, -0.017], 0.011).ring([0, 1], 17, 7, 3)


def decorate(shell, pattern, cut):
    style = cut.style
    with panel(shell, pattern) as front:
        sport.openings(front, pattern.hip, STITCH)
        if style == "utility":
            sport.cord(front, pattern.hip, 0.127)
        else:
            street.fasten(front, pattern.hip + 0.015)
    for side in (-1, 1):
        with panel(shell, pattern, side * 56) as view:
            if style == "utility":
                angled(view, side)
            elif style == "field":
                at = view.leg(side, 261)
                view.pocket(at, 0.145, 0.173, 0.025)
                for dx in (-0.028, 0.028):
                    view.pad(at + [dx, -0.020], 0.021, 0.104, 0.029, BAND)
            elif style == "zipoff":
                convertible(view, side)
            elif side < 0:
                view.pocket(view.leg(side, 224), 0.125, 0.128, 0.023)
            else:
                at = view.leg(side, 257)
                view.pad(at, 0.093, 0.192, 0.012, BAND)
                view.zipper(np.linspace(at + [-0.022, 0.066], at + [-0.022, -0.065], 12), 0.017)

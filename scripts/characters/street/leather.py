"""Finish the leather trousers with a double snap, an exposed zip and laced shins."""

import numpy as np

from bottoms.applique import panel
from bottoms.fasteners import lace
from street.denim import twin
from underwear.panels import BUTTON, CLOTH


def fly(front, cut, line):
    """Set two broad snaps side by side on the waistband above a bare metal zip."""
    for side in (-1, 1):
        front.button(side * 0.0135, line + 0.0005 * cut.band, 0.0105, 0.012)
    zipper = np.linspace([0, line + 0.002], [0, line - 0.098], 18)
    for side in (-1, 1):
        front.tape(zipper + [side * 0.0085, 0], 0.007, CLOTH, 0.012)
    front.tape(zipper, 0.0045, BUTTON, 0.011)
    front.tape(zipper[:4], 0.0075, BUTTON, 0.017)


def yoke(view, line, sign, depth):
    """Raise a curved double seam from the waistband towards the side of the hip."""
    t = np.linspace(0, 1, 17)
    x = sign * (0.062 + 0.076 * t)
    twin(view, np.column_stack((x, line - 0.004 - depth * np.sin(0.5 * np.pi * t))), 0.011)


def details(shell, pattern, cut):
    line = pattern.hip + 0.001 * (cut.rise - cut.band)
    with panel(shell, pattern, fitted=True) as front:
        fly(front, cut, line - 0.007)
        for sign in (-1, 1):
            yoke(front, line, sign, 0.046)
    with panel(shell, pattern, 180, fitted=True) as back:
        for sign in (-1, 1):
            yoke(back, line, sign, 0.030)
    for side in (-1, 1):
        with panel(shell, pattern, side * 62, fitted=True) as shin:
            lace(shin, side)

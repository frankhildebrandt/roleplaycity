"""Low-profile wet closures for the four open-water cuts."""

import numpy as np

from bottoms.hardware import Mount
from swimwear.tailor import EDGE
from underwear.panels import BAND, STITCH

from . import signets
from .trim import panel


def lacing(front, height):
    """Close the board fly with two crossed drawcords through four eyelets."""
    y = front.pattern.hip + height
    for side in (-1, 1):
        diagonal = np.linspace([side * 0.024, y], [-side * 0.024, y - 0.026], 7)
        front.tape(diagonal, 0.005, EDGE, 0.005 if side == 1 else 0.003)
        for xy in diagonal[[0, -1]]:
            Mount(front, xy, 0.003).ring((1, 0), 5, 5, 1.5)
    fly = np.linspace([0.017, y - 0.032], [0.017, y - 0.107], 8)
    front.tape(fly, 0.004, STITCH)


def finish(shell, pattern, style):
    if style == "spa":
        with panel(shell, pattern, 180) as back:
            back.zipper(back.line(-1, (46, -44), (38, 45)))
        for side in (-1, 1):
            with panel(shell, pattern, 70 * side) as view:
                view.cinch(side, -39, 43, 5, 0.015)
    elif style == "reef":
        with panel(shell, pattern) as front:
            front.lace(0.033, 0.095)
        with panel(shell, pattern, -131) as back:
            at = back.leg(-1, 120)
            back.pad(at, 0.098, 0.106, 0.006, BAND, point=0.010)
            back.tape(back.line(-1, (83, -42), (76, 43)), 0.013, EDGE, 0.008)
    elif style == "current":
        with panel(shell, pattern) as front:
            lacing(front, 0.061)
            signets.gauge(front, front.leg(-1, 373, -11))
        with panel(shell, pattern, 72) as view:
            at = view.leg(1, 219)
            view.pad(at, 0.113, 0.145, 0.008, point=0.012)
            view.tape(view.line(1, (182, -48), (154, 48)), 0.031, BAND, 0.010, 4)
            Mount(view, at + [0.026, -0.049], 0.010).ring((1, 0), 6, 6, 1.6)
    elif style == "outrigger":
        for side in (-1, 1):
            with panel(shell, pattern, 78 * side) as view:
                tab = view.line(side, (-51, -50), (-72, 51), 11)
                view.tape(tab, 0.026, BAND, 0.002, 3)
                view.tape(tab[-3:], 0.018, EDGE, 0.003, 3)

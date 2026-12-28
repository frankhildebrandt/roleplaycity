"""Reinforcement panels, knee pads, double placket and tool carriers."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from . import tools
from .applique import panel
from .sport import openings


def knee(front, side):
    """Build the shield and three flex ribs over the weighted knee."""
    at = front.leg(side, 437)
    front.pad(at, 0.132, 0.185, 0.019, STITCH, BAND, follow=side)
    for shift in (-0.042, 0, 0.042):
        centre = at + [0, shift]
        front.pad(centre, 0.108, 0.034, 0.031, BAND, STITCH)
    for u in (-0.048, 0.048):
        front.button(*(at + [u, 0.068]), 0.005, 0.024)


def placket(front, side):
    """Place a row of studs above the flat knee reinforcement on each side of the bib."""
    hip = front.pattern.hip
    tape = np.linspace([side * 0.068, hip + 0.006], [side * 0.031, hip - 0.127], 12)
    front.tape(tape, 0.018, STITCH)
    front.tape(tape, 0.006, BUTTON, 0.008)
    for xy in tape[1::3]:
        front.button(*xy, 0.007, 0.011)
    front.pad(front.leg(side, 437), 0.121, 0.203, 0.005, CLOTH, STITCH, follow=side)


def decorate(shell, pattern, cut):
    pair = {"fitter": (tools.hammer, tools.rule), "paint": (tools.brush, tools.roller),
            "guild": (tools.rule, None)}
    with panel(shell, pattern) as front:
        openings(front, pattern.hip, BAND, 0.008)
        for side in (-1, 1):
            if cut.style == "fitter":
                knee(front, side)
            elif cut.style == "guild":
                placket(front, side)
            else:
                front.pad(front.leg(side, 303), 0.122, 0.121, 0.006, STITCH, BAND)
    for side, tool in zip((-1, 1), pair[cut.style]):
        with panel(shell, pattern, 52 * side) as view:
            if tool:
                tool(view, side)
            else:
                view.pocket(view.leg(side, 223), 0.101, 0.134, 0.016)

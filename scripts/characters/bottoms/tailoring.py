"""Slant pockets, pleated fronts, waist ties and pressed trousers."""

import numpy as np

from underwear.panels import STITCH

from . import fasteners, sport
from .applique import panel
from .hardware import FlushMount


def welts(back, style):
    """Turn a pair of narrow pocket lips, leaving the sailor back unbuttoned."""
    for side in (-1, 1):
        x = side * np.linspace(0.038, 0.139, 12)
        path = np.column_stack((x, back.pattern.hip - np.linspace(0.069, 0.055, 12)))
        back.tape(path, 0.013, STITCH)
        if style in ("chino", "pleated", "linen", "pedal"):
            back.button(*(path[6] - [0, 0.018]), 0.006)


def belt(front, line, style):
    """Pass the tie or belt underneath two cloth keepers."""
    path = np.linspace([-0.136, line], [0.136, line], 21)
    front.tape(path, 0.030, STITCH, 0.007)
    for side in (-1, 1):
        front.pad([side * 0.093, line], 0.017, 0.044, 0.013)
    if style == "paperbag":
        fasteners.bow(front, line)
    else:
        FlushMount(front, [0, line], 0.014).buckle()


def decorate(shell, pattern, cut):
    style = cut.style
    line = pattern.hip + (cut.rise - cut.band) * pattern.scale
    with panel(shell, pattern, fitted=True) as front:
        if style == "sailor":
            fasteners.bib(front, line)
        elif style == "linen":
            sport.cord(front, line, 0.118)
        elif style in ("marlene", "paperbag", "city", "riding", "laced"):
            belt(front, line, style)
        elif style != "palazzo":
            front.button(0, line, 0.008)
            front.tape(np.linspace([0.015, line - 0.006], [0.015, line - 0.121], 14), 0.005)
        if style not in ("palazzo", "sailor", "laced"):
            sport.openings(front, pattern.hip, STITCH, 0.007)
    if style not in ("paperbag", "palazzo", "laced"):
        with panel(shell, pattern, 180, fitted=True) as back:
            welts(back, style)
    fasteners.sides(shell, pattern, style)

"""Riveted five-pocket cuts, western piping, tool keepers and pieced denim."""

import numpy as np

from underwear.panels import BAND, STITCH

from . import street
from .applique import panel


def pockets(front, line, style):
    """Round the scoop openings and tuck a small ticket pocket into the right one."""
    street.fasten(front, line)
    t = np.linspace(0, 1, 12)
    for sign in (-1, 1):
        x = sign * (0.079 + 0.064 * t)
        y = line - 0.012 - 0.057 * (1 - (1 - t)**2)
        rim = np.column_stack((x, y))
        front.tape(rim, 0.007, STITCH, 0.006)
        for xy in rim[[0, -1]]:
            front.button(*xy, 0.0045, 0.009)
    front.tape(np.linspace([0.097, line - 0.027], [0.137, line - 0.028], 5), 0.011, BAND)
    if style == "flare":
        for d in (0.028, 0.055, 0.082):
            front.button(0.010, line - d, 0.0075, 0.010)


def carpenter(shell, pattern):
    """Hang a webbing loop opposite the divided ruler pocket and rivet both knee panels."""
    with panel(shell, pattern, -66) as side:
        street.strap(side, -1, 164, 0.034)
    with panel(shell, pattern, 65) as side:
        at = side.leg(1, 262)
        side.pad(at, 0.108, 0.170, 0.015, BAND)
        side.tape(np.linspace(at + [0.009, 0.074], at + [0.009, -0.075], 9), 0.006, STITCH, 0.018)
    with panel(shell, pattern) as front:
        for sign in (-1, 1):
            for dx in (-43, 43):
                front.button(*front.leg(sign, 322, dx), 0.005, 0.012)


def decorate(shell, pattern, cut):
    style = cut.style
    with panel(shell, pattern, fitted=style == "cutoffs") as front:
        pockets(front, pattern.hip + pattern.scale * (cut.rise - cut.band), style)
    with panel(shell, pattern, 180) as back:
        for sign in (-1, 1):
            street.denim(back, sign, pattern.hip, style in ("mom", "cutoffs", "flare"))
    if style == "carpenter":
        carpenter(shell, pattern)
    for sign in (-1, 1):
        if style == "slim":
            with panel(shell, pattern, sign * 64) as side:
                side.zipper(side.leg(sign, np.linspace(692, 811, 11)).T)
        elif style == "bootcut":
            with panel(shell, pattern, sign * 31) as side:
                t = np.linspace(-1, 1, 18)
                edge = side.leg(sign, 99 + 40 * (1 - abs(t)), 85 * t).T
                side.tape(edge, 0.007, STITCH)
        elif style == "barrel":
            with panel(shell, pattern, sign * 56) as side:
                for start, end in ((201, 358), (729, 548)):
                    t = np.linspace(0, 1, 12)
                    edge = side.leg(sign, start + t * (end - start), sign * (46 * t - 19)).T
                    side.tape(edge, 0.007, BAND)

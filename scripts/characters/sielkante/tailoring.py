"""Satzkontor. Dress and travelling trousers with pressed fronts and working closures."""

import numpy as np

from underwear.panels import BAND, CLOTH, STITCH

from . import signets
from .trim import panel


def ledger(shell, pattern):
    """Flat front with two side slides and a single buttoned back welt."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants()
    for side in (-1, 1):
        with panel(shell, pattern, side * 72) as flank:
            flank.cinch(side, -48, 47, 5, 0.017)
    with panel(shell, pattern, 180) as back:
        back.welt(-1, 71, stud=True)


def typecase(shell, pattern):
    """Leave room above the forward folds for the extended tab and a ticket pocket."""
    with panel(shell, pattern) as front:
        front.fly()
        t = np.linspace(0, 1, 11)
        path = np.column_stack((0.101 * t - 0.022, pattern.hip + 0.044 - 0.014 * t))
        front.tape(path, 0.033, CLOTH, 0.003, 4)
        front.button(*path[-2], 0.007, 0.005)
        lip = front.line(1, (4, -4), (13, 43), 6)
        front.tape(lip, 0.011, BAND)
    with panel(shell, pattern, 180) as back:
        for side in (-1, 1):
            back.welt(side, 79, slope=6, stud=True)


def gurkha(shell, pattern):
    """Overlap two wide front straps and lock them at the flanks."""
    with panel(shell, pattern) as front:
        front.slants()
        for side in (-1, 1):
            path = np.linspace([-side * 0.052, pattern.hip + 0.023], [side * 0.138, pattern.hip + 0.061], 15)
            lift = 0.004 if side == 1 else 0.002
            front.tape(path, 0.032, CLOTH, lift, 4)
            front.tape(path - [0, 0.012], 0.003, STITCH, lift + 0.001)
        front.button(-0.028, pattern.hip + 0.029, 0.006, 0.006)
    for side in (-1, 1):
        with panel(shell, pattern, side * 66) as flank:
            flank.cinch(side, -58, 60, 3, 0.026)
    with panel(shell, pattern, 180) as back:
        for side in (-1, 1):
            dart = back.line(side, (-38, 4), (67, -11), 9)
            back.tape(dart, 0.003, STITCH)
            back.welt(side, 69, slope=-7)


def gala(shell, pattern):
    """Hide the fly below the hook tab and set both pockets behind the side braid."""
    with panel(shell, pattern) as front:
        front.tape(np.linspace([0, pattern.hip + 0.037], [0, pattern.hip - 0.105], 12), 0.004, BAND)
        front.button(0.030, pattern.hip + 0.047, 0.005, 0.001)
    for side in (-1, 1):
        with panel(shell, pattern, side * 105) as flank:
            path = flank.line(side, (3, -23), (129, -17), 12)
            flank.tape(path, 0.011, STITCH)
    with panel(shell, pattern, 180) as back:
        back.welt(1, 74)
        back.welt(-1, 74)


def fishtail(shell, pattern):
    """Set six brace buttons, a V-shaped back rise and a centre cinch."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants()
        for sign in (-1, 1):
            for x in (0.057, 0.109):
                front.button(sign * x, pattern.hip + 0.056, 0.008, 0.002)
    with panel(shell, pattern, 180) as back:
        for sign in (-1, 1):
            back.button(sign * 0.046, pattern.hip + 0.076, 0.008)
            path = np.linspace([sign * 0.013, pattern.hip + 0.045], [sign * 0.080, pattern.hip - 0.024], 9)
            back.tape(path, 0.004, STITCH)
        strap = np.linspace([-0.083, pattern.hip + 0.003], [0.083, pattern.hip + 0.003], 15)
        back.tape(strap, 0.025, BAND, 0.003, 3)
        for xy in strap[[6, 8]]:
            back.button(*xy, 0.006, 0.005)


def travel(shell, pattern):
    """Hide a small travel wallet in a zipped seam on the inside of the right slant."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants(curved=True)
    with panel(shell, pattern, 34) as view:
        view.zipper(view.line(1, (116, -41), (175, 45), 11))
    with panel(shell, pattern, 180) as back:
        back.welt(1, 88, slope=13)
        back.welt(-1, 88, slope=13)


def garden(shell, pattern):
    """Carry the short reverse pleats into two straight belt keepers above a button fly."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants()
        front.loops(0.086, 0.062, 0.016, (-0.065, 0.065))
        for depth in (0.030, 0.065):
            front.button(0.008, pattern.hip - depth, 0.005, 0.003)
    with panel(shell, pattern, 180) as back:
        back.welt(-1, 69, stud=True)
        signets.imprint(back, back.leg(-1, 108, 24))

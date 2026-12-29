"""Kranlasche. Deck, metalworking and carpentry pockets sized for the tools they carry."""

import numpy as np

from bottoms.hardware import Mount
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from . import signets
from .trim import panel


def sheet(shell, pattern):
    """Hang a shackle below the diagonal chart pocket, clear of the seat insert."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants()
    with panel(shell, pattern, 58) as view:
        at = view.leg(1, 202)
        view.pad(at, 0.121, 0.135, 0.010, point=0.016)
        view.zipper(view.line(1, (148, -47), (189, 48)), 0.013)
        tab = view.line(1, (231, 29), (292, 29), 7)
        view.tape(tab, 0.018, BAND, 0.013, 3)
        Mount(view, tab[-1], 0.016).ring((0, 1), 15, 11, 2.4)


def shore(shell, pattern):
    """Button a broad-fall front into curved rails and lace the small rear gusset."""
    with panel(shell, pattern) as front:
        for side in (-1, 1):
            t = np.linspace(0, 1, 14)
            path = np.column_stack((side * (0.113 - 0.057 * t**2), pattern.hip + 0.058 - 0.155 * t))
            front.tape(path, 0.022, BAND, 0.002, 3)
            for xy in path[[1, 5, 9, 12]]:
                front.button(*xy, 0.007, 0.004)
        edge = np.linspace([-0.056, pattern.hip - 0.097], [0.056, pattern.hip - 0.097], 11)
        front.tape(edge, 0.004, STITCH)
    with panel(shell, pattern, 180) as back:
        for sign in (-1, 1):
            path = np.linspace([-0.026 * sign, pattern.hip + 0.059], [0.022 * sign, pattern.hip - 0.008], 8)
            back.tape(path, 0.007, STITCH, 0.004 if sign == 1 else 0.002)


def spark(shell, pattern):
    """Cover both openings with welder's flaps and shingle a low pocket over the side seam."""
    with panel(shell, pattern) as front:
        front.fly()
        for side in (-1, 1):
            flap = front.line(side, (11, -30), (47, 42))
            front.tape(flap, 0.038, BAND, 0.004, 4)
            front.button(*flap[4], 0.006, 0.006)
    with panel(shell, pattern, -81) as view:
        at = view.leg(-1, 286)
        view.pad(at, 0.112, 0.172, 0.010, point=0.009)
        view.pad(at + [0, 0.069], 0.116, 0.045, 0.015, BAND, point=0.020)
        view.button(*(at + [0, 0.046]), 0.006, 0.018)
    with panel(shell, pattern, 180) as back:
        at = back.leg(-1, 70)
        back.pad(at, 0.127, 0.048, 0.004, BAND, point=0.009)
        back.button(*(at - [0, 0.016]), 0.005, 0.006)


def keeper(view, side, depth, width):
    """Bow a webbing loop away from the thigh between two riveted ends."""
    t = np.linspace(0, 1, 15)
    sag = np.sin(np.pi * t)
    path = view.leg(side, depth + 42 * sag + 16 * t, side * (0.5 - t) * 102).T
    view.tape(path, width, BAND, 0.003 + 0.026 * sag, 3)
    for xy in path[[0, -1]]:
        view.button(*xy, 0.005, 0.005)


def gable(shell, pattern):
    """Twin front zips, hammer keeper and a folding rule tucked inside a tall sleeve."""
    with panel(shell, pattern) as front:
        for side in (-1, 1):
            front.zipper(front.line(side, (-45, -32), (98, -56), 13))
            front.button(*front.leg(side, -61, -33), 0.007, 0.002)
    with panel(shell, pattern, -85) as view:
        keeper(view, -1, 145, 0.034)
    with panel(shell, pattern, 180) as back:
        back.loops(0.073, 0.067, 0.023, (-0.116, 0, 0.116))
        pocket = back.seat(-1, 0.111, 0.118, 0.113, 0.012)
        signets.hook(back, pocket)
    with panel(shell, pattern, 77) as view:
        at = view.leg(1, 261)
        view.pad(at, 0.079, 0.195, 0.011, BAND, point=0.012, follow=1)
        rule = Mount(view, at + [0, 0.095], 0.006)
        for x in (-12, 0, 12):
            rule.bar((x, -12, 0), (x, 43, 0), 5, CLOTH, depth=2)
            rule.bar((x, 38, 0), (x, 43, 0), 5.2, BUTTON, depth=2.2)


def enamel(shell, pattern):
    """Partition a drop holster for sockets and turn a narrow inspection pocket over the other leg."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants()
    with panel(shell, pattern, -68) as view:
        at = view.leg(-1, 212)
        view.pad(at, 0.150, 0.194, 0.012, point=0.015)
        view.pad(at - [0, 0.022], 0.137, 0.101, 0.021, BAND)
        for x in (-0.022, 0.022):
            path = np.linspace(at + [x, 0.023], at + [x, -0.069], 8)
            view.tape(path, 0.006, STITCH, 0.023)
        for x in (-0.044, 0, 0.044):
            Mount(view, at + [x, 0.025], 0.016).bar((0, -9, 0), (0, 29, 0), 9, depth=4)
    with panel(shell, pattern, 75) as view:
        view.zipper(view.line(1, (161, 17), (283, -10), 12))
    with panel(shell, pattern, 180) as back:
        back.loops(0.064, 0.058, 0.021, (-0.106, -0.023, 0.023, 0.106))
        back.welt(1, 84, slope=12, stud=True)


def lock(shell, pattern):
    """Seal the fly with a storm flap and draw the cuffs over the boot shafts."""
    with panel(shell, pattern) as front:
        flap = np.linspace([0.010, pattern.hip + 0.054], [0.010, pattern.hip - 0.110], 16)
        front.tape(flap, 0.041, BAND, 0.003, 5)
        for xy in flap[1::6]:
            front.button(*xy, 0.006, 0.005)
    for side in (-1, 1):
        with panel(shell, pattern, side * 68) as view:
            view.cinch(side, 794, 52, -13, 0.026)
            path = view.line(side, (87, -38), (57, 48))
            view.tape(path, 0.026, BAND, 0.003, 3)
            Mount(view, path[-2], 0.005).ring((1, 0), 6, 6, 1.8)


def jetty(shell, pattern):
    """Set a narrow rope keeper opposite a gusseted cargo pocket with two drains."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants()
    with panel(shell, pattern, -68) as view:
        keeper(view, -1, 153, 0.023)
    with panel(shell, pattern, 82) as view:
        at = view.leg(1, 230)
        view.pocket(at, 0.136, 0.163, 0.014)
        for x in (-0.036, 0.036):
            Mount(view, at + [x, -0.059], 0.017).ring((1, 0), 5, 5, 1.7)

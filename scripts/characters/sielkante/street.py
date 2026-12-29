"""Gegenlitze and Rollensturz. Keep straps and fittings on one moving leg at a time."""

import numpy as np

from bottoms.hardware import Mount
from underwear.panels import BAND, BUTTON, STITCH

from . import signets
from .trim import panel


def clasp(shell, pattern):
    """Wrap the thigh and opposite shin separately so the buckles can cross during a stride."""
    with panel(shell, pattern) as front:
        front.fly()
        front.zipper(front.line(1, (52, -43), (89, 36)))
    for side, depth in ((-1, 268), (1, 608)):
        with panel(shell, pattern, 51 * side) as view:
            view.cinch(side, depth, 47, -28, 0.024)
            path = view.line(side, (depth - 19, -36), (depth + 48, 36))
            view.tape(path, 0.017, STITCH, 0.004)
            for xy in path[[0, -1]]:
                view.button(*xy, 0.005, 0.005)
    with panel(shell, pattern, 180) as back:
        back.welt(-1, 92, slope=-19)


def rider(shell, pattern):
    """Quilt the top of each articulated knee and open the calves with kick zips."""
    with panel(shell, pattern) as front:
        front.fly()
        for side in (-1, 1):
            front.zipper(front.line(side, (65, -39), (16, 43)))
            for depth in (382, 402, 422):
                path = front.line(side, (depth + 12, -37), (depth - 12, 37))
                front.tape(path, 0.007, STITCH, 0.002)
    for side in (-1, 1):
        with panel(shell, pattern, 71 * side) as view:
            view.zipper(view.line(side, (633, -18), (826, 9), 17))
    with panel(shell, pattern, 180) as back:
        for depth in (0.008, 0.021, 0.034):
            x = np.linspace(-0.109, 0.109, 19)
            back.tape(np.column_stack((x, pattern.hip - depth + 2.4 * x**2)), 0.007, BAND)


def mend(shell, pattern):
    """Fasten the two offset repair panels with short crossing stitches and a single large pin."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants(curved=True)
        for side, depth in ((1, 257), (-1, 516)):
            for offset in (-33, 2, 32):
                start = depth - 81 + 0.62 * offset
                for slope in (-8, 8):
                    path = front.line(side, (start - 12, offset - slope), (start + 12, offset + slope), 4)
                    front.tape(path, 0.004, STITCH, 0.003)
    with panel(shell, pattern, -59) as view:
        at = view.leg(-1, 165)
        pin = Mount(view, at, 0.010)
        pin.ring((1, 0), 6, 6, 1.7)
        pin.bar((4, 4, 0), (43, 26, 0), 1.6)
        pin.bar((5, -2, 0), (46, 19, 0), 1.6)
        pin.bar((41, 25, 0), (47, 19, 0), 4, depth=2)


def sling(shell, pattern):
    """Loop a tether between two anchored rings above the left cargo pocket."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants()
    with panel(shell, pattern, -72) as view:
        view.pocket(view.leg(-1, 265), 0.144, 0.171, 0.017)
        t = np.linspace(0, 1, 23)
        sag = np.sin(np.pi * t)
        path = view.leg(-1, 60 + 110 * t + 202 * sag, 63 - 126 * t).T
        view.tape(path, 0.021, BAND, 0.008 + 0.046 * sag, 3)
        for xy in path[[0, -1]]:
            Mount(view, xy, 0.012).ring((1, 0), 13, 10, 2)
    with panel(shell, pattern, 63) as view:
        view.zipper(view.line(1, (163, 46), (328, -52), 17))
        view.cinch(1, 703, 55, 24)


def grind(shell, pattern):
    """Drop the wallet pockets under the yoke and rivet a small coin sleeve at the hip."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants(curved=True)
        front.loops(0.048, 0.049, 0.016, (-0.065, 0.065))
        front.pad([0.110, pattern.hip - 0.007], 0.047, 0.037, 0.003, BAND)
    with panel(shell, pattern, 180) as back:
        back.loops(0.051, 0.055, 0.017, (-0.121, 0, 0.121))
        back.seat(-1, 0.144, 0.128, 0.138, 0.018, 0.104)
        pocket = back.seat(1, 0.144, 0.128, 0.138, 0.018, 0.104)
        signets.ramp(back, pocket)


def crank(shell, pattern):
    """Fasten only the chain-side hem and angle the lock pocket toward the saddle."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants()
    with panel(shell, pattern, 76) as view:
        view.cinch(1, 768, 39, 9)
        view.tape(view.line(1, (723, -35), (698, 36)), 0.014, STITCH)
    with panel(shell, pattern, -135) as back:
        at = back.leg(-1, 164)
        back.pad(at, 0.109, 0.169, 0.009, point=0.010)
        back.zipper(back.line(-1, (91, -39), (118, 39)), 0.011)


def pool(shell, pattern):
    """Rivet the heavy double knees and divide the low phone pocket from the skate tool."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants(curved=True)
        for side in (-1, 1):
            for depth in (227, 523):
                for across in (-48, 48):
                    front.button(*front.leg(side, depth, across), 0.0045)
    with panel(shell, pattern, 89) as view:
        at = view.leg(1, 273)
        view.pad(at, 0.120, 0.158, 0.010, BAND, point=0.008)
        view.tape(view.line(1, (201, 20), (343, 20), 12), 0.005, STITCH, 0.012)
    with panel(shell, pattern, 180) as back:
        back.seat(-1, 0.118, 0.123, 0.128, 0.007, 0.095)
        back.welt(-1, 73, slope=9)


def bowl(shell, pattern):
    """Shape the rounded outer leg with opposing darts running into the curved side seam."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants()
    for side in (-1, 1):
        with panel(shell, pattern, 65 * side) as view:
            for start, end in (((122, 18), (315, -38)), ((774, 38), (594, -36))):
                axis = view.line(side, start, end, 16)
                view.patch(axis, axis + np.column_stack((side * np.linspace(0.018, 0.002, 16), np.zeros(16))),
                           BAND, 0.002)
    with panel(shell, pattern, 180) as back:
        back.welt(1, 107, slope=20)


def concrete(shell, pattern):
    """Stow a skate key behind the flat side loop of these below-knee jorts."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants(curved=True)
    with panel(shell, pattern, 180) as back:
        back.seat(-1, 0.145, 0.127, 0.126, 0.026)
    with panel(shell, pattern, 67) as view:
        path = view.line(1, (188, -43), (210, 45))
        view.tape(path, 0.038, BAND, 0.002 + 0.011 * np.sin(np.linspace(0, np.pi, len(path))), 4)
        key = Mount(view, path[4], 0.009)
        key.bar((-27, 38, 0), (27, 38, 0), 6, taper=1.15)
        key.bar((0, -38, 0), (0, 38, 0), 4)
        key.bar((0, -53, 0), (0, -37, 0), 7, BUTTON, depth=5)


def gate(shell, pattern):
    """Run a studded diagonal flap over the left ticket wallet and zip the other leg."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants()
    with panel(shell, pattern, -49) as view:
        at = view.leg(-1, 138)
        view.pad(at, 0.125, 0.129, 0.010, point=0.018)
        path = view.line(-1, (124, -55), (86, 54), 11)
        view.tape(path, 0.033, BAND, 0.013, 4)
        for xy in path[1::2]:
            view.button(*xy, 0.005, 0.014)
    with panel(shell, pattern, 64) as view:
        view.zipper(view.line(1, (114, -36), (223, 41), 13))

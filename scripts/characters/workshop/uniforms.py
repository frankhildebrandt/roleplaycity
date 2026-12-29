"""Functional details for the boarding crew, mechanics, housekeeping and the club floor."""

import numpy as np

from bottoms.hardware import Mount
from costumes.fabric import ACCENT, BAND, PEARL, STITCH

from .trim import panel


def pennant(view, centre, scale):
    """Make a forked shipping pennant on a double mast, mirrored on the back."""
    t = np.linspace(-1, 1, 13)
    reach = 0.54 + 0.38 * abs(t)
    hoist = np.column_stack((np.zeros_like(t), 0.11 + 0.29 * t))
    fly = hoist + np.column_stack((reach, -0.23 * reach))
    view.patch(centre + scale * hoist, centre + scale * fly, ACCENT, 0.002, 13)
    for dx in (-0.08, -0.21):
        pole = np.linspace([dx, -0.56], [dx, 0.49], 9)
        view.tape(centre + scale * pole, 0.065 * scale, BAND)


def deck(shell, pattern, block):
    """Pair a storm zip and slanted chest pockets with the shipping company's house flag."""
    shoulder = block.shoulder
    with panel(shell, pattern) as front:
        front.zipper(np.linspace([0, shoulder + 0.018], [0, pattern.hip], 48))
        for side in (-1, 1):
            at = np.array([side * 0.085, shoulder - 0.208])
            front.pad(at, 0.103, 0.118, 0.007, STITCH, point=0.010)
            front.zipper(np.linspace(at + [-side * 0.043, 0.018], at + [side * 0.043, 0.044], 13), 0.009)
    with panel(shell, pattern, 180) as back:
        pennant(back, np.array([-0.052, shoulder - 0.208]), 0.140)
    with panel(shell, pattern, 56) as side:
        side.pocket(side.leg(1, 231), 0.141, 0.157, 0.017)


def spanner(view, at):
    """Slip a flat open-end wrench behind the keeper with its jaw exposed."""
    tool = Mount(view, at, 0.012)
    tool.bar((-9, -64, 0), (7, 85, 0), 9, depth=3)
    tool.bar((-10, 87, 0), (24, 83, 0), 9, depth=3)
    for sign in (-1, 1):
        x = sign * 16
        tool.bar((7 + x, 86, 0), (11 + x, 111 - sign * 5, 0), 8, depth=3, taper=0.6)
    view.pad(at - [0, 0.037], 0.094, 0.148, 0.019, STITCH, point=0.014)
    view.tape(np.linspace(at + [-0.043, 0.019], at + [0.043, 0.019], 11), 0.013, ACCENT, 0.022)


def mechanic(shell, pattern, block):
    """Fold back a shirt collar, then divide the ticket pocket and close the fly with snaps."""
    shoulder = block.shoulder
    with panel(shell, pattern) as front:
        for sign in (-1, 1):
            lapel = np.linspace([0.010 * sign, shoulder - 0.041], [0.070 * sign, shoulder - 0.107], 10)
            fold = np.linspace([0.066 * sign, shoulder + 0.033], [0.118 * sign, shoulder - 0.013], 10)
            front.patch(lapel, fold, STITCH, 0.003, 11)
        y = shoulder - 0.037
        front.tape(np.linspace([0, y], [0, pattern.hip], 40), 0.023, STITCH, 0.002, 4)
        for height in np.linspace(y - 0.016, pattern.hip + 0.026, 6):
            front.button(0, height, 0.0065, 0.0035)
        at = np.array([-0.083, shoulder - 0.208])
        front.pad(at, 0.099, 0.102, 0.007, ACCENT, point=0.011)
        front.tape(np.linspace(at + [0.022, -0.044], at + [0.022, 0.046], 11), 0.004, BAND, 0.009)
        front.tape(np.linspace([0.051, y - 0.122], [0.123, y - 0.122], 9), 0.020, STITCH)
    with panel(shell, pattern, 35) as side:
        spanner(side, side.leg(1, 222))
    with panel(shell, pattern, 180) as back:
        for sign in (-1, 1):
            back.pad(back.leg(sign, 107), 0.109, 0.113, 0.007, STITCH, point=0.018)


def service(shell, pattern, block):
    """Sweep the closure to one side and pin a folded cleaning cloth to the other hip."""
    top = block.shoulder - 0.029
    with panel(shell, pattern) as front:
        t = np.linspace(0, 1, 51)
        seam = np.column_stack((0.082 * (1 - (1 - t)**5), top - t * (top - pattern.hip)))
        front.tape(seam, 0.018, ACCENT, 0.002, 4)
        front.tape(seam + [-0.009, 0], 0.004, BAND, 0.003)
        for xy in seam[4::9]:
            front.button(*xy, 0.006, 0.004)
        drop = np.array([-0.075, top - 0.130])
        t = np.linspace(-1, 1, 12)
        edge = np.column_stack((0.024 * (1.01 - abs(t)**1.4) * (1 - t * 0.64), 0.037 * t))
        front.patch(drop + edge, drop + edge * [-1, 1], ACCENT, 0.002, 7)
        front.button(*(drop - [0.007, 0.013]), 0.005, 0.004)
    with panel(shell, pattern, -44) as side:
        at = side.leg(-1, 132)
        side.pad(at, 0.135, 0.136, 0.008, STITCH, point=0.010)
        for dx, lift in ((0.016, 0.011), (-0.009, 0.013)):
            path = np.linspace(at + [dx, 0.069], at + [dx - 0.018, -0.101], 20)
            side.tape(path, 0.083, ACCENT, lift, 10)
            side.tape(path[-3] + np.linspace([-0.040, 0.004], [0.040, -0.004], 11), 0.008, BAND, lift + 0.0015)


def club(shell, pattern, block):
    """Cross two satin lapels above a high waist and fasten the wrap in two rows."""
    with panel(shell, pattern) as front:
        for sign, lift in ((-1, 0.002), (1, 0.004)):
            t = np.linspace(0, 1, 37)
            end = 0.129 if sign < 0 else 0.071
            y = np.linspace(block.shoulder + 0.040, block.waist + end, len(t))
            inner = np.column_stack((sign * 0.069 - sign * 0.32 * (y[0] - y), y))
            width = np.interp(y[0] - y, [0, 0.064, 0.078, 0.091, 0.325], [0.027, 0.041, 0.023, 0.062, 0.017])
            outer = inner + np.column_stack((sign * width, 0.013 * np.sin(np.pi * t)))
            front.patch(inner, outer, ACCENT, lift, 9)
            piping = np.array([0.002, 0])
            front.patch(outer - piping, outer + piping, STITCH, lift + 0.001, 2)
            for h in (0.085, 0.032):
                front.button(sign * 0.049, block.waist + h, 0.008, 0.007)
            welt = np.linspace([0.094 * sign, block.waist - 0.047], [0.136 * sign, pattern.hip - 0.033], 12)
            front.tape(welt, 0.011, STITCH)
    with panel(shell, pattern, 180) as back:
        back.tape(np.linspace([0, block.shoulder - 0.039], [0, block.waist + 0.075], 27), 0.003, PEARL)

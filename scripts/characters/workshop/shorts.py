"""Three outer shells for bare legs, cycling shorts, capri pants or leggings."""

import numpy as np

from bottoms import sport, street
from bottoms.hardware import Mount
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .kiez import chevrons
from .trim import panel


def tools(shell, pattern):
    """Split a carpenter's holster around a pair of pencils with exposed wooden tips."""
    with panel(shell, pattern) as front:
        front.fly()
        sport.openings(front, pattern.hip + 0.015, STITCH)
    with panel(shell, pattern, 29) as side:
        at = side.leg(1, 177)
        for x, length in ((-0.034, 61), (0.004, 47)):
            pencil = Mount(side, at + [x, 0.061], 0.012)
            pencil.bar((-1, -14, 0), (3, length, 0), 5, BAND)
            pencil.bar((3, length, 0), (4, length + 12, 0), 5, CLOTH, taper=0.32)
            pencil.bar((4, length + 12, 0), (4, length + 16, 0), 1.6, BUTTON, taper=0.16)
        side.pad(at, 0.132, 0.145, 0.031, STITCH, BAND, point=0.017)
        for x in (-0.014, 0.023):
            side.tape(np.linspace(at + [x, 0.063], at + [x, -0.065], 10), 0.006, BAND, 0.033)
        for x in (-0.053, 0.053):
            side.button(*(at + [x, 0.058]), 0.006, 0.036)
    with panel(shell, pattern, -56) as side:
        side.pocket(side.leg(-1, 159), 0.135, 0.123, 0.021)
        for x in (-41, 41):
            strap = side.leg(-1, np.linspace(129, 210, 11), x).T
            side.tape(strap, 0.015, STITCH, 0.024)
    with panel(shell, pattern, 180) as back:
        for side in (-1, 1):
            street.denim(back, side, pattern.hip, True)


def team(shell, pattern):
    """Point the two angled bands towards the side vents of the long court shorts."""
    with panel(shell, pattern) as front:
        chevrons(front, front.leg(-1, 172), 1.13)
    for sign in (-1, 1):
        with panel(shell, pattern, sign * 50) as view:
            t = np.linspace(-1, 1, 18)
            for d, width in ((321, 0.030), (357, 0.009)):
                view.tape(view.leg(sign, d - 61 * t, sign * 81 * t).T, width, STITCH, 0.002, 4)
    with panel(shell, pattern, 180) as back:
        path = np.linspace([-0.060, pattern.hip + 0.014], [0.060, pattern.hip + 0.014], 12)
        back.zipper(path)


def door(shell, pattern):
    """Close the high pleated waistband with a side ring and a turned-back tab."""
    line = pattern.hip
    with panel(shell, pattern) as front:
        t = np.linspace(0, 1, 23)
        path = np.column_stack((-0.124 + 0.206 * t, line - 0.099 * (1 - t)**2))
        front.tape(path, 0.036, STITCH, 0.003, 5)
        front.tape(path + [0, -0.014], 0.004, BAND, 0.0045)
        tab = np.linspace(path[-1], [0.137, line - 0.031], 9)
        front.tape(tab, 0.032, STITCH, 0.006, 4)
        Mount(front, path[-1], 0.009).ring((1, 0), 22, 22, 3)
        for x in (0.100, 0.124):
            front.button(x, line - 0.026, 0.005, 0.007)
    with panel(shell, pattern, 180) as back:
        for sign in (-1, 1):
            at = back.leg(sign, 55)
            back.pad(at, 0.102, 0.018, 0.008, BAND, point=0.021)
            back.button(*(at - [0, 0.017]), 0.006, 0.012)

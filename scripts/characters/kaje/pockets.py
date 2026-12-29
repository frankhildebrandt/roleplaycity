"""Pockets, gussets and closures for the six trousers and boxing trunks."""

import numpy as np

from bottoms import sport, street
from bottoms.hardware import Mount
from underwear.panels import BAND, BUTTON, CLOTH, STITCH
from workshop.trim import panel


def tab(view, side, depth, width, slope):
    """Round a short strap over a shaft and close it with a single press stud."""
    t = np.linspace(-1, 1, 13)
    path = view.leg(side, depth + slope * t, side * width * t).T
    view.tape(path, 0.027, BAND, 0.003, 4)
    view.tape(path - [0, 0.009], 0.003, STITCH, 0.004)
    view.button(*path[2], 0.0065, 0.005)


def auction(shell, pattern):
    """Weld a slanted tally pocket and cinch the two wide waterproof cuffs."""
    with panel(shell, pattern) as front:
        front.fly()
        for side in (-1, 1):
            path = front.leg(side, np.linspace(37, 102, 12), side * np.linspace(-18, 60, 12)).T
            front.tape(path, 0.022, BAND, 0.003, 4)
            front.button(*path[2], 0.005, 0.004)
    for side in (-1, 1):
        with panel(shell, pattern, 65 * side) as view:
            tab(view, side, 793, 56, -13)
    with panel(shell, pattern, -44) as view:
        at = view.leg(-1, 202)
        view.pad(at, 0.137, 0.137, 0.012, BAND, point=0.013)
        path = np.linspace(at + [-0.057, 0.034], at + [0.054, 0.055], 11)
        view.tape(path, 0.032, CLOTH, 0.015, 4)
        for x in (-0.041, 0.041):
            view.button(*(at + [x, 0.026 + 0.19 * x]), 0.006, 0.017)
        view.tape(np.linspace(at + [0, 0.010], at + [0, -0.062], 8), 0.004, STITCH, 0.014)


def rescue(shell, pattern):
    """Stow a throw line under the right storm flap and a small drain eyelet below it."""
    with panel(shell, pattern) as front:
        sport.cord(front, pattern.hip + 0.020, 0.092)
        for side in (-1, 1):
            line = front.leg(side, np.linspace(30, 115, 13), side * np.linspace(-16, 55, 13)).T
            front.zipper(line)
    with panel(shell, pattern, 55) as view:
        at = view.leg(1, 215)
        view.pocket(at, 0.142, 0.174, 0.019)
        mount = Mount(view, at + [0, -0.043], 0.023)
        mount.ring((1, 0), 8, 8, 2)
        u = np.linspace(0, 1, 13)
        loop = at + np.column_stack((0.082 * u - 0.041, 0.008 - 0.014 * np.sin(np.pi * u)))
        view.tape(loop, 0.023, BAND, 0.021 + 0.009 * np.sin(np.pi * u), 3)
    with panel(shell, pattern, -57) as view:
        view.zipper(view.leg(-1, np.linspace(137, 285, 17), np.linspace(25, -13, 17)).T)


def radio(shell, pattern):
    """Carry the overlapping tab across a pressed trouser front and button both rear welts."""
    with panel(shell, pattern) as front:
        front.fly()
        sport.openings(front, pattern.hip + 0.017, STITCH, 0.006)
        path = np.linspace([-0.050, pattern.hip + 0.008], [0.117, pattern.hip - 0.017], 18)
        front.tape(path, 0.030, BAND, 0.004, 5)
        Mount(front, path[-4], 0.007).buckle(15, 16)
        for xy in path[[3, 5]]:
            front.button(*xy, 0.004, 0.005)
    with panel(shell, pattern, 180) as back:
        for side in (-1, 1):
            at = back.leg(side, 83)
            path = np.linspace(at + [-0.055, 0], at + [0.055, 0], 12)
            back.tape(path, 0.015, BAND, 0.003, 3)
            back.tape(path - [0, 0.011], 0.003, STITCH, 0.003)
            back.button(*(at - [0, 0.025]), 0.007, 0.004)


def ridge(shell, pattern):
    """Zip each gaiter from the outside so the two metal pulls never meet."""
    with panel(shell, pattern) as front:
        front.fly()
        t = np.linspace(0, 1, 13)
        for side in (-1, 1):
            front.zipper(front.leg(side, 29 + 61 * t**1.5, side * (96 * t - 37)).T)
        front.zipper(front.leg(-1, 216 - 42 * t, 89 * t - 44).T)
    for side in (-1, 1):
        with panel(shell, pattern, side * 53) as view:
            t = np.linspace(0, 1, 22)
            view.zipper(view.leg(side, 568 + 211 * t, side * (13 - 21 * t)).T, 0.003)
            tab(view, side, 548, 47, 6)
            tab(view, side, 774, 38, -7)


def writer(shell, pattern):
    """Hold two nozzles in a divided holster and hang a rag loop on the opposite leg."""
    with panel(shell, pattern) as front:
        front.fly()
        sport.openings(front, pattern.hip + 0.011, BAND)
        for side in (-1, 1):
            for across in (-42, 42):
                front.button(*front.leg(side, 205, across), 0.005, 0.003)
    with panel(shell, pattern, 65) as view:
        at = view.leg(1, 241)
        for x in (-0.031, 0.031):
            can = Mount(view, at + [x, 0.040], 0.018)
            can.bar((0, -24, 0), (0, 49, 0), 18, BAND)
            can.bar((0, 47, 0), (0, 61, 0), 18.5, BUTTON, taper=0.55)
            can.bar((0, 60, 0), (0, 73, 0), 8, STITCH)
        view.pad(at, 0.139, 0.152, 0.043, point=0.008)
        seam = np.linspace(at + [0, -0.073], at + [0, 0.066], 15)
        view.tape(seam, 0.008, BAND, 0.044)
    with panel(shell, pattern, -84) as view:
        t = np.linspace(0, 1, 19)
        path = view.leg(-1, 150 + 134 * np.sin(np.pi * t), 55 - 110 * t).T
        view.tape(path, 0.033, BAND, 0.003 + 0.022 * np.sin(np.pi * t), 5)
        for xy in path[[0, -1]]:
            view.button(*xy, 0.006, 0.005)
    with panel(shell, pattern, 180) as back:
        for side in (-1, 1):
            street.denim(back, side, pattern.hip, False)


def customs(shell, pattern):
    """Pleat a pair of bellows pockets around a narrow pass sleeve and its pinned flap."""
    with panel(shell, pattern) as front:
        front.fly()
        sport.openings(front, pattern.hip + 0.012, STITCH, 0.008)
    for side in (-1, 1):
        with panel(shell, pattern, side * 69) as view:
            centre = view.leg(side, 230)
            view.pocket(centre, 0.156, 0.174, 0.022)
            for x in (-0.037, 0.037):
                line = np.linspace(centre + [x, -0.075], centre + [x, 0.044], 13)
                view.tape(line, 0.013, STITCH, 0.023, 3)
            line = np.linspace(centre - [0.048, 0.031], centre + [0.048, -0.013], 11)
            if side == 1:
                view.tape(line, 0.053, BAND, 0.025, 5)
                view.tape(line + [0, 0.016], 0.005, STITCH, 0.027)
            else:
                view.zipper(line, 0.025)
            tab(view, side, 754, 39, 2)


def boxer(shell, pattern):
    """Bind the high elastic with three narrow channels and an original broken-ring patch."""
    with panel(shell, pattern) as front:
        at = np.array([0, pattern.hip + 0.053])
        path = np.linspace(at - [0.058, 0], at + [0.058, 0], 13)
        front.tape(path, 0.050, CLOTH, 0.003, 6)
        for sign in (-1, 1):
            angle = np.linspace(-1.23, 1.23, 13)
            arc = at + 0.016 * np.column_stack((sign * np.cos(angle), np.sin(angle)))
            front.tape(arc, 0.005, BUTTON, 0.0045)
            front.tape(path + [0, sign * 0.021], 0.003, STITCH, 0.0045)
        front.tape(np.linspace(at - [0.006, 0.012], at + [0.006, 0.012], 6), 0.004, BUTTON, 0.005)
    for side in (-1, 1):
        with panel(shell, pattern, side * 74) as view:
            for depth in (-33, -56, -79):
                path = view.leg(side, np.full(15, depth), np.linspace(-65, 65, 15)).T
                view.tape(path, 0.004, STITCH, 0.002)

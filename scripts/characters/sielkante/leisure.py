"""Bogenhain. Waist ties, climbing belts, windshell closures and western denim."""

import numpy as np

from bottoms.hardware import Mount
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from . import signets
from .trim import panel


def avenue(shell, pattern):
    """Fold a single pointed flap over the left chino welt, leaving the right open."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants(curved=True)
        front.loops(0.067, 0.052, 0.013, (-0.068, 0.068))
    with panel(shell, pattern, 180) as back:
        back.welt(-1, 81, slope=4)
        at = back.leg(1, 75)
        back.pad(at, 0.107, 0.036, 0.004, BAND, point=0.019)
        back.button(*(at - [0, 0.018]), 0.006, 0.006)


def flax(shell, pattern):
    """Tie the gathered waistband and hang a pair of soft patch pockets below it."""
    with panel(shell, pattern) as front:
        front.lace(0.048, 0.132)
        front.slants()
    with panel(shell, pattern, 180) as back:
        for side in (-1, 1):
            at = np.array([side * 0.082, pattern.hip - 0.112])
            back.pad(at, 0.121, 0.122, 0.004)
            path = np.linspace(at + [-0.051, 0.045], at + [0.051, 0.045], 10)
            back.tape(path, 0.003, STITCH, 0.006)


def webbing(front, side):
    """Run an integrated belt through a slide with a turned-down free end."""
    hip = front.pattern.hip
    belt = np.linspace([-0.135, hip + 0.039], [0.135, hip + 0.039], 21)
    front.tape(belt, 0.023, BAND, 0.003, 3)
    at = [side * 0.045, hip + 0.039]
    Mount(front, at, 0.007).buckle(13, 14)
    t = np.linspace(0, 1, 14)
    tail = at + np.column_stack((side * (0.008 + 0.041 * t), 0.005 - 0.138 * t))
    front.tape(tail, 0.019, STITCH, 0.006 + 0.008 * t, 3)
    front.tape(tail[-2:], 0.020, BUTTON, 0.015)


def crag(shell, pattern):
    """Set a belay-side key zip above the knee and button both ankle tabs."""
    with panel(shell, pattern) as front:
        front.slants()
        webbing(front, 1)
    with panel(shell, pattern, -62) as view:
        view.zipper(view.line(-1, (146, -27), (287, 36), 13))
    with panel(shell, pattern, 180) as back:
        back.loops(0.065, 0.071, 0.014, (-0.022, 0.022))
        Mount(back, [0, pattern.hip - 0.004], 0.007).ring((1, 0), 24, 11, 2.1)
    for side in (-1, 1):
        with panel(shell, pattern, 72 * side) as view:
            tab = view.line(side, (746, -30), (767, 34))
            view.tape(tab, 0.026, BAND, 0.003, 3)
            view.button(*tab[-2], 0.006, 0.005)


def switchback(shell, pattern):
    """Set two high curved zips under the exposed drawcord and rib the ankle cuffs."""
    with panel(shell, pattern) as front:
        front.lace(0.045, 0.119)
        signets.arch(front, front.leg(-1, 176, -16))
    with panel(shell, pattern, 180) as back:
        back.zipper(back.line(1, (77, -51), (67, 45)))
    for side in (-1, 1):
        with panel(shell, pattern, 38 * side) as view:
            t = np.linspace(0, 1, 12)
            view.zipper(view.leg(side, 13 + 115 * t, side * (78 * t**1.5 - 39)).T)
            for across in (-24, -12, 0, 12, 24):
                line = view.line(side, (770, across), (838, across), 7)
                view.tape(line, 0.003, STITCH)


def gust(shell, pattern):
    """Open the wind shell up the back of each calf, away from the curling side gore."""
    with panel(shell, pattern) as front:
        front.slants()
    with panel(shell, pattern, 180) as back:
        back.zipper(back.line(1, (61, -51), (75, 43)))
    for side in (-1, 1):
        with panel(shell, pattern, side * 124) as view:
            view.zipper(view.line(side, (614, -14), (822, 11), 18))
            view.button(*view.leg(side, 826, -side * 18), 0.005)


def saddle(shell, pattern):
    """Carry the yoke angle into the pointed rear pockets and add a riveted watch pocket."""
    with panel(shell, pattern) as front:
        front.fly()
        front.slants(curved=True)
        front.pad([0.113, pattern.hip - 0.002], 0.049, 0.041, 0.003, BAND, point=0.006)
        for side in (-1, 1):
            front.button(0.081 * side, pattern.hip + 0.015, 0.004)
            front.button(0.145 * side, pattern.hip - 0.053, 0.004)
    with panel(shell, pattern, 180) as back:
        back.loops(0.066, 0.057, 0.014, (-0.117, 0, 0.117))
        for side in (-1, 1):
            back.seat(side, 0.113, 0.104, 0.094, 0.026)
            t = np.linspace(-1, 1, 9)
            tip = np.column_stack((0.085 * side + 0.040 * t, pattern.hip - 0.119 + 0.020 * abs(t)))
            back.tape(tip, 0.004, STITCH, 0.007)


def boulder(shell, pattern):
    """Tuck a brush into a keeper on the side opposite the belt tail."""
    with panel(shell, pattern) as front:
        webbing(front, -1)
        front.slants()
    with panel(shell, pattern, 79) as view:
        at = view.leg(1, 166)
        brush = Mount(view, at, 0.011)
        brush.bar((0, -55, 0), (0, 64, 0), 6, BAND, depth=4)
        brush.bar((0, 31, -5), (0, 62, -5), 9, STITCH, depth=5)
        for depth in (147, 195):
            loop = view.line(1, (depth, -22), (depth, 22), 6)
            view.tape(loop, 0.021, CLOTH, 0.003 + 0.014 * np.sin(np.linspace(0, np.pi, 6)), 3)


def race(shell, pattern):
    """Curve the openings up to the sprint vent and hide a key in the rear waistband."""
    with panel(shell, pattern, 180) as back:
        path = np.linspace([-0.060, pattern.hip + 0.049], [0.060, pattern.hip + 0.049], 12)
        back.zipper(path, 0.003)
    with panel(shell, pattern) as front:
        for side in (-1, 1):
            at = front.leg(side, 114, side * 15)
            tab = np.linspace(at + [-0.020, -0.009], at + [0.020, 0.009], 5)
            front.tape(tab, 0.008, BAND, 0.002)

"""Laced concert trousers, hip bridges, loose rave straps and motorcycle hardware."""

import numpy as np

from dresses.shell import unit
from underwear.panels import BAND, BUTTON, STITCH

from . import street
from .applique import panel
from .drapery import lined
from .hardware import FlushMount, Mount
from .night_trim import Clasp, soften


def rocker(shell, pattern, cut):
    """Thread a flat lace through paired eyelets from the high hip down to the knee."""
    with panel(shell, pattern, fitted=True) as front:
        street.fasten(front, pattern.hip + 0.023)
        for side in (-1, 1):
            t = np.linspace(0, 1, 11)
            front.zipper(front.leg(side, 45 + 60 * t, side * (44 - 88 * t)).T)
    with panel(shell, pattern, 180, fitted=True) as back:
        for sign in (-1, 1):
            y = pattern.hip - np.linspace(0.081, 0.040, 12)
            back.zipper(np.column_stack((sign * np.linspace(0.042, 0.136, 12), y)))
    for side in (-1, 1):
        with panel(shell, pattern, side * 56, fitted=True) as view:
            levels = np.linspace(36, 406, 9)
            span = np.linspace(39, 23, len(levels))
            for sign in (-1, 1):
                edge = view.leg(side, levels, sign * span).T
                view.tape(edge, 0.023, BAND, 0.005)
                for xy in edge:
                    FlushMount(view, xy, 0.011).ring((1, 0), 7, 7, 2.4)
                for a, b in zip(edge, view.leg(side, levels[1:], -sign * span[1:]).T):
                    view.tape(np.linspace(a, b, 6), 0.010, STITCH, 0.012 + sign * 0.002)
            for d in (573, 634, 695):
                view.button(*view.leg(side, d, 4), 0.007)


def cutout(shell, pattern, cut):
    """Draw the edges of two backed hip windows together with three staggered fabric bridges."""
    with panel(shell, pattern, fitted=True) as front:
        y = pattern.hip + 0.022
        front.tape(np.linspace([-0.135, y], [0.135, y], 19), 0.019, BAND, 0.008)
        FlushMount(front, [0, y], 0.018).ring((1, 0), 25, 16, 4)
    for side in (-1, 1):
        with panel(shell, pattern, side * 63, fitted=True) as view:
            for d, width in ((18, 83), (85, 68), (148, 48)):
                t = np.linspace(-1, 1, 17)
                path = view.leg(side, d - 16 * t + 5 * (1 - t**2), side * (width * t - 12)).T
                view.tape(path, 0.022, STITCH, 0.011)
                for xy in path[[1, -2]]:
                    view.button(*xy, 0.0065, 0.015)
            view.tape(view.leg(side, np.linspace(203, 783, 25)).T, 0.010, BAND)


def sling(view, side, lower):
    """Keep 28 mm of webbing across the curved hip, independent of the projection angle."""
    t = np.linspace(0, np.pi, 35)
    across = side * (-58 * np.cos(t) + (22 if lower else -19))
    depth = (143 if lower else 47) + (404 if lower else 323) * np.sin(t) + 32 * (1 - np.cos(t))
    path = view.leg(side, depth, across).T
    normal = unit(np.gradient(path, axis=0))[:, ::-1] * [-1, 1]
    lift = 0.009 + (0.047 if lower else 0.032) * np.sin(t)**2
    centre = view.pin(path, lift)
    span = view.pin(path + normal * 0.014, 0)[:, :3] - view.pin(path - normal * 0.014, 0)[:, :3]
    soften(centre)
    soften(span)
    left, right = centre.copy(), centre.copy()
    offset = 0.014 * unit(span)
    left[:, :3] -= offset
    right[:, :3] += offset
    lined(view.shell, (left, right), [BAND if lower else STITCH])
    for xy in path[[0, -1]]:
        view.pad(xy, 0.043, 0.034, 0.012, BAND)
        view.button(*xy, 0.007, 0.015)
    Clasp(view.shell, centre, span, -5 if lower else 5).buckle(16, 11)


def rave(shell, pattern, cut):
    """Keep the back pocket and pull tab above the low-slung knee bands."""
    with panel(shell, pattern) as front:
        front.zipper(np.linspace([0.0, pattern.hip + 0.007], [0.0, pattern.hip - 0.128], 13))
    with panel(shell, pattern, 180) as back:
        back.pocket(np.array([0.090, pattern.hip - 0.119]), 0.116, 0.133, 0.014)
        tab = np.linspace([-0.128, pattern.hip + 0.019], [-0.058, pattern.hip - 0.162], 13)
        back.tape(tab, 0.033, BAND, 0.012)
        back.button(*tab[1], 0.008, 0.014)
        Mount(back, tab[-1], 0.015).ring((1, 0.38), 23, 16, 4)
    for side in (-1, 1):
        with panel(shell, pattern, side * 55) as view:
            sling(view, side, True)
            sling(view, side, False)
            for d in (598, 634, 670):
                line = view.leg(side, np.linspace(d + 13, d - 13, 9), side * np.linspace(-49, 49, 9)).T
                view.tape(line, 0.014, BUTTON, 0.006)


def biker(shell, pattern, cut):
    """Place zipped hip vents, ribbed thigh inserts and buckled ankle closures around the pads."""
    with panel(shell, pattern) as front:
        street.fasten(front, pattern.hip + 0.027)
    with panel(shell, pattern, 180) as back:
        u = np.linspace(-1, 1, 25)
        for i in range(3):
            y = pattern.hip + 0.018 - 0.019 * i - 0.046 * (1 - u**2)
            path = np.column_stack((0.139 * u, y))
            back.tape(path, 0.014, BAND, 0.007)
            for xy in path[[0, -1]]:
                back.button(*xy, 0.005, 0.011)
    for side in (-1, 1):
        with panel(shell, pattern, side * 44) as view:
            t = np.linspace(-1, 1, 14)
            view.zipper(view.leg(side, 64 - 28 * t, side * 63 * t).T)
            for d in (175, 202, 229):
                view.tape(view.leg(side, d + 46 * t, side * 60 * t).T, 0.014, BAND, 0.008)
            view.zipper(view.leg(side, np.linspace(578, 744, 15), -side * 22).T)
            for d in (771, 808):
                strap = view.leg(side, d + 8 * t, side * 42 * t).T
                view.tape(strap, 0.023, BAND, 0.007)
                Mount(view, strap[7], 0.012).buckle(18, 12)

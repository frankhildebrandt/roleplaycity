"""Mended denim, bondage straps, team chevrons and a zipped thigh pouch."""

import numpy as np

from bottoms import sport, street
from bottoms.hardware import Mount
from underwear.panels import BAND, BUTTON, STITCH

from .trim import panel


def darn(view, at, width, height, tilt, reverse=False):
    """Keep the offset basting stitches on the individual scrap, including its sloping edge."""
    def point(u, v):
        return at + np.array([width * u, height * v + tilt * u]).T

    cloth, thread = (STITCH, BAND) if reverse else (BAND, STITCH)
    span = np.linspace(-0.5, 0.5, 9)
    edge = 0.48 - 0.08 * (2 * span)**4
    view.patch(point(span, edge), point(span, -edge), cloth, 0.002, 9)
    for row in range(4):
        v = 0.33 - row * 0.22
        for u in np.linspace(-0.37, 0.32, 5) + 0.052 * (row % 2):
            view.tape(np.linspace(point(u - 0.052, v), point(u + 0.052, v), 3), 0.0028, thread, 0.0035)


def mended(shell, pattern):
    """Reinforce worn knees at different heights and reattach one back pocket."""
    with panel(shell, pattern) as front:
        front.fly()
        t = np.linspace(0, 1, 15)
        for side in (-1, 1):
            edge = np.column_stack((side * (0.060 + 0.084 * t), pattern.hip + 0.004 - 0.071 * np.sqrt(t)))
            front.tape(edge, 0.006, STITCH)
            for xy in edge[[0, -1]]:
                front.button(*xy, 0.004, 0.003)
        darn(front, front.leg(1, 417), 0.116, 0.128, -0.024)
        darn(front, front.leg(-1, 324, -10), 0.102, 0.072, 0.032, True)
        darn(front, front.leg(-1, 498, 7), 0.080, 0.099, -0.011)
    with panel(shell, pattern, 180) as back:
        for sign in (-1, 1):
            street.denim(back, sign, pattern.hip, True)
        darn(back, back.leg(-1, 217), 0.098, 0.062, 0.017, True)
    with panel(shell, pattern, 58) as side:
        darn(side, side.leg(1, 611), 0.070, 0.114, 0.033, True)


def punk(shell, pattern):
    """Cross two studded straps on one thigh and carry the zipper down the opposite shin."""
    with panel(shell, pattern) as front:
        front.fly()
        for side in (-1, 1):
            t = np.linspace(-1, 1, 11)
            front.zipper(front.leg(side, 72 - 41 * t, 49 * side * t).T)
    with panel(shell, pattern, 180) as back:
        for side in (-1, 1):
            back.zipper(back.leg(side, 86 + np.linspace(-10, 10, 9), np.linspace(-47, 47, 9)).T)
    with panel(shell, pattern, 34) as view:
        t = np.linspace(-1, 1, 21)
        for side in (-1, 1):
            path = view.leg(1, 216 + 102 * t, side * 55 * t).T
            view.tape(path, 0.025, STITCH, 0.004 + 0.001 * side)
            for xy in path[[1, 3, 5, 16, 18]]:
                view.button(*xy, 0.0045, 0.006)
        Mount(view, path[10], 0.010).ring((1, 0), 24, 24, 3)
    with panel(shell, pattern, -45) as view:
        view.zipper(view.leg(-1, np.linspace(789, 581, 20)).T)
        for depth in (300, 544):
            Mount(view, view.leg(-1, depth), 0.010).buckle(18, 12)


def chevrons(view, at, scale=1):
    """Embroider the same pair of broken arrows on both pieces of the court kit."""
    for y in (0.022, -0.013):
        for side in (-1, 1):
            a, b = [0.002 * side, y + 0.014], [0.041 * side, y - 0.012]
            view.tape(at + scale * np.linspace(a, b, 5), 0.010 * scale, BUTTON, 0.0025)


def crew(shell, pattern):
    """Pair the broad curved stripes with an embroidered tab and a single ticket pocket."""
    with panel(shell, pattern) as front:
        front.tape(np.linspace([-0.032, pattern.hip + 0.026], [0.032, pattern.hip + 0.026], 9), 0.018, STITCH, 0.002)
        sport.openings(front, pattern.hip + 0.013, STITCH)
        chevrons(front, front.leg(-1, 201), 1.24)
    with panel(shell, pattern, 180) as back:
        back.pocket(back.leg(1, 126), 0.112, 0.112, 0.012)
    with panel(shell, pattern, 51) as side:
        path = side.leg(1, np.linspace(682, 843, 25), -21).T
        side.tape(path, 0.024, STITCH, 0.004, 5)
        for xy in path[2::5]:
            side.button(*xy, 0.005, 0.005)


def courier(shell, pattern):
    """Put the small quick-access case and a narrow zip welt on opposite legs."""
    with panel(shell, pattern) as front:
        front.fly()
        sport.openings(front, pattern.hip + 0.012, STITCH)
    with panel(shell, pattern, -41) as side:
        at = side.leg(-1, 232)
        side.pad(at, 0.123, 0.182, 0.024, STITCH, BAND, point=0.011)
        for y in (0.052, -0.024):
            side.zipper(np.linspace(at + [-0.047, y - 0.024], at + [0.047, y + 0.024], 11), 0.029)
        Mount(side, at + [0.033, -0.079], 0.028).ring((1, 0), 13, 9, 2)
    with panel(shell, pattern, 53) as side:
        side.zipper(side.leg(1, np.linspace(108, 293, 18), np.linspace(18, -27, 18)).T)
    with panel(shell, pattern, 180) as back:
        back.zipper(back.leg(1, np.linspace(79, 74, 11), np.linspace(-47, 47, 11)).T)

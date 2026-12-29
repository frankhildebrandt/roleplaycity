"""Close-fitting denim, boned high-waisted shorts and a double chain on a flared leg."""

import numpy as np

from dresses.shell import loops, unit
from underwear.panels import BAND, BUTTON, STITCH

from . import denim
from .applique import panel
from .hardware import FlushMount
from .night_trim import chain, sample


def distress(view, side, depth, width):
    """Expose the opaque inset beneath a jagged split and bridge it with three rows of yarn."""
    u = np.linspace(-1, 1, 13)
    d = depth + 9 * side * u + 2.6 * np.sin(3.2 * u + 0.1 * depth)
    edge = np.array([2, 6, 8, 6, 12, 9, 14, 11, 12, 6, 7, 4, 2])
    view.patch(view.leg(side, d - edge, width * u).T, view.leg(side, d + edge, width * u).T, STITCH)
    for offset in (-0.62, 0.09, 0.63):
        path = view.leg(side, d + offset * (10 - 8 * u**2), width * u).T
        view.tape(path, 0.003, BAND, 0.008)


def fringe(shell, root, axis, i):
    """Turn the tapered yarn with the curved hem, using the exact weights at its root."""
    t = np.array([0, 0.34, 0.72, 1])
    radial = unit((root[:3] - axis) * [1, 0, 1])
    along = np.cross(radial, [0, -1, 0])
    strand = np.repeat(root[None, :], len(t), axis=0)
    strand[:, :3] += (0.004 * np.sin(1.7 * i) * t + 0.002 * np.sin(4 * t + i))[:, None] * along
    strand[:, :3] += (0.001 + 0.003 * np.sin(4 * t))[:, None] * radial
    strand[:, 1] += 0.003 - (0.011 + 0.001 * ((11 * i) % 23)) * t
    left, right = strand.copy(), strand.copy()
    width = (0.0022 - 0.0013 * t)[:, None] * along
    left[:, :3] -= width
    right[:, :3] += width
    strand[:, :3] -= 0.002 * radial
    shell.facing([left, right], [BAND if i % 4 else STITCH], strand, closed=False)


def frayed(shell, pattern, cut):
    """Unpick the raw hems in staggered groups of long and short hanging threads."""
    denim.decorate(shell, pattern, cut)
    with panel(shell, pattern, fitted=True) as front:
        distress(front, -1, 113, 52)
        distress(front, -1, 149, 33)
        distress(front, 1, 135, 47)
    for edge in loops(shell.faces[0]):
        rim = shell.rows[0][edge]
        if rim[:, 1].mean() > pattern.hip:
            continue
        axis = rim[:, :3].mean(axis=0)
        roots = sample(np.vstack((rim, rim[0])), np.arange(86) / 86)
        for i, root in enumerate(roots):
            if abs(root[0]) > 0.040:
                fringe(shell, root, axis, i)


def corset(shell, pattern, cut):
    """Shape the wide waist with curving stays and a pair of opposed buckle straps."""
    t = np.linspace(0, 1, 15)
    for angle in (0, 180):
        with panel(shell, pattern, angle, fitted=True) as view:
            for side in (-1, 1):
                for x in (0.068, 0.120):
                    stays = side * (x + 0.017 * t**2 - 0.009 * np.sin(np.pi * t))
                    height = pattern.hip + pattern.scale * (86 - 174 * t)
                    view.tape(np.column_stack((stays, height)), 0.009, STITCH)
                    view.button(stays[-1], height[-1], 0.005)
    with panel(shell, pattern, fitted=True) as front:
        for i, depth in enumerate((67, 19)):
            y = pattern.hip + depth * pattern.scale
            x = 0.118 if i else -0.118
            front.tape(np.linspace([-x, y], [x, y], 19), 0.026, BAND, 0.010)
            FlushMount(front, [x * 0.15, y], 0.016).buckle(22, 14)
            for u in (0.48, 0.65, 0.82):
                front.button(u * x, y, 0.004, 0.014)
        for side in (-1, 1):
            front.pad([side * 0.114, pattern.hip + 43 * pattern.scale], 0.017, 0.081, 0.016)
    for side in (-1, 1):
        with panel(shell, pattern, side * 52, fitted=True) as view:
            view.zipper(view.leg(side, np.linspace(12, 149, 13), side * 9).T)


def chains(shell, pattern, cut):
    """Set a slanted wrap fastening above two low arcs of alternating chain links."""
    with panel(shell, pattern) as front:
        t = np.linspace(0, 1, 25)
        line = np.column_stack((0.139 - 0.277 * t, pattern.hip + 0.030 - 0.123 * t**1.5))
        front.tape(line, 0.032, BAND, 0.008)
        for xy in line[[1, 3, 5]]:
            front.button(*xy, 0.007, 0.012)
    with panel(shell, pattern, 51) as side:
        chain(side, side.leg(1, 29, -70), side.leg(1, 68, 61))
        chain(side, side.leg(1, 81, -62), side.leg(1, 105, 61))
    with panel(shell, pattern, 180) as back:
        for sign in (-1, 1):
            at = np.array([0.088 * sign, pattern.hip - 0.068])
            back.pad(at, 0.099, 0.035, 0.007, BAND, point=0.024)
            back.button(*(at - [0, 0.024]), 0.007, 0.009)
    with panel(shell, pattern, -57) as side:
        for d in (66, 104):
            path = side.leg(-1, d + np.linspace(-16, 16, 15), np.linspace(-58, 60, 15)).T
            side.tape(path, 0.019, BAND, 0.006)
            side.pad(path[7], 0.036, 0.028, 0.013, BUTTON)

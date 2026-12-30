"""Four bodice studies: a standing ruff, drop-shoulder flowers, a woven halter and wing sleeves."""

import numpy as np

from dresses.couture import lacing
from dresses.details import line
from dresses.shell import unit

from .fans import section
from .trims import flower


def placket(front, back, shoulder, waist):
    """Run two rails from the clasp of the ruff down to the waist and button the back."""
    for side in (-1, 1):
        front.tape(line([0, shoulder - 0.197], [side * 0.100, waist], 13), 0.021, 1)
    flower(front, 0, shoulder - 0.181, 0.042)
    for y in np.linspace(shoulder - 0.006, waist, 9):
        back.button(0, y, 0.008)


def ruff(front, shoulder):
    """Press each half of a raised collar into seven pleats at the centre clasp."""
    t = np.linspace(0, 1, 57)
    pleat = np.sin(7 * np.pi * t)**2
    for side in (-1, 1):
        anchor = front.pin([[side * 0.016, shoulder - 0.178]], 0.001)
        reach = 0.084 + 0.199 * t**1.2 + 0.023 * pleat
        height = 0.345 - 0.284 * t**1.7 + 0.014 * pleat

        def fold(f, depth):
            x = side * reach * f
            y = height * f - 0.044 * np.sin(np.pi * f)
            z = (0.155 - 0.056 * t) * f**2 - (0.068 + 0.046 * pleat) * f
            return section(anchor, x, y, z + depth)[::-side]

        rows = [fold(f, 0) for f in (0.050, 0.43, 0.77, 0.81, 0.96, 1)]
        front.shell.facing(rows, [1, 0, 4, 3, 2], fold(0.55, 0.032), closed=False)


def blossom(front, back, shoulder, waist):
    """Drape an uneven garland between the lowered sleeve heads."""
    for side in (-1, 1):
        for x, y, r in ((0.254, 0.120, 0.068), (0.134, 0.086, 0.045), (0.073, 0.100, 0.040)):
            flower(front, side * x, shoulder - y, r)
        for x, drop in ((0.251, 0.123), (0.104, 0.136), (0.034, 0.16)):
            flower(back, side * x, shoulder - drop, 0.049)
    for i, size in enumerate((0.053, 0.037, 0.046, 0.027, 0.021)):
        flower(front, 0.023 * i, shoulder - 0.122 - i * 0.055, size)
    for drop in (0.018, 0.051, 0.084):
        path = line([-0.116, waist + 0.112 - drop], [0.072, waist + 0.018 - drop], 14)
        path[:, 1] -= 0.031 * np.sin(np.linspace(0, np.pi, len(path)))
        front.tape(path, 0.012, 2)


def weave(front, back, shoulder, waist):
    """Weave wide ribbons across the halter bodice. Alternate the raised overlap at each crossing."""
    front.button(0, shoulder - 0.064, 0.015, 0.010)
    for sign in (-1, 1):
        for i in range(4):
            high = shoulder - 0.112 - i * 0.044
            path = line([-0.102 * sign, high], [0.102 * sign, high - 0.123], 23)
            sides = np.array([0.0045 * sign, 0.008])
            t = np.linspace(0, 1, len(path))
            height = 0.006 + sign * 0.003 * np.cos((t - 0.5) * 5.59 * np.pi)
            left, right = [front.pin(path + side * sides, 0) for side in (-1, 1)]
            for row in (left, right):
                row[:, 2] -= height
            inside = front.raise_by((left + right) / 2, -0.003)
            rows = [left[::-sign], right[::-sign]]
            front.shell.facing(rows, [1 if sign == 1 else 2], inside[::-sign], closed=False)
        for y in np.linspace(shoulder - 0.124, waist - 0.011, 5):
            front.button(0.108 * sign, y, 0.007, 0.006)
    lacing(back, shoulder - 0.220, waist - 0.024, 0.049, 4)


def wings(model, shell, edges):
    """Three fluted capes on each upper arm. Each tier folds outward below the previous tier
    and follows the cuff as one stiff piece. Return them apart from the gown."""
    start = len(shell.faces)
    shoulder = model.joints["upperarm_r"]
    axis = unit(model.joints["lowerarm_r"] - shoulder)
    crest = unit(np.cross([0, 0, 1], axis))
    depth = np.cross(axis, crest)
    a = np.linspace(-2.06, 2.06, 33)
    fan = np.outer(np.cos(a), crest) + np.outer(np.sin(a), depth * 0.74)
    flutes = 0.5 + 0.5 * np.cos(10 * a)
    for side, edge in zip((-1, 1), edges, strict=True):
        base = np.tile(shell.rows[0][edge].mean(axis=0), (len(a), 1))
        for tier in range(3):
            reach = 0.300 - 0.057 * tier
            tip = 0.109 + 0.079 * tier + 0.029 * flutes

            def sweep(f, lift):
                radius = 0.041 + f * (reach - 0.041 - 0.031 * a**2 + 0.011 * flutes)
                along = (0.016 + 0.044 * tier) * (1 - f) + f * tip
                along -= np.sin(np.pi * f) * (0.101 - 0.011 * tier + 0.021 * flutes) - lift
                pos = shoulder + np.outer(along, axis) + fan * radius[:, None]
                values = base.copy()
                values[:, :3] = pos * [side, 1, 1]
                return values[::side]

            rows = [sweep(f, 0) for f in (0, 0.21, 0.42, 0.66, 0.87, 0.95, 1)]
            folds = shell.facing(rows, [0, 0, 0, 0, 1, 4], sweep(0.48, 0.043), closed=False)
            shell.bindings.extend((np.full_like(row, edge[0]), row) for row in folds)
    return shell.detach(start)

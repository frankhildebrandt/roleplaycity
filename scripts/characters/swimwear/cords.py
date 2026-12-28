"""Lacing and tied ends. Each loop has a fabric return and a single weighted anchor."""

import numpy as np

from dresses.bindings import shifted
from dresses.details import line
from dresses.shell import unit
from tops.hardware import eyelet
from swimwear.tailor import EDGE


def ribbon(shell, origin, path, width):
    """Fold a strip around a curved centre line in the local frame of its knot."""
    normal = unit(np.gradient(path[:, :2], axis=0))[:, ::-1] * [1, -1]
    across = np.column_stack((width * normal, np.zeros(len(path))))
    row = np.repeat(origin, len(path), axis=0)
    row[:, :3] += path
    shell.facing([shifted(row, -across), shifted(row, across)], [EDGE],
                 shifted(row, [0, 0, 0.003]), closed=False)


def tie(front, x, height, size):
    """Make two soft loops and uneven hanging tails that can extend below the solid hip panel."""
    centre = front.pin([[x, height]], 0.014)
    t = np.linspace(0, 1, 13)
    for side in (-1, 1):
        reach = np.sin(np.pi * t)
        loop = np.column_stack((side * (4 + 39 * reach), 17 * reach + 9 * np.sin(2 * np.pi * t),
                                -8 * reach + 2 * t))
        tail = np.column_stack((side * (3 + 21 * t + 5 * np.sin(np.pi * t)), -(73 + 9 * side) * t,
                                -5 - 8 * np.sin(np.pi * t)))
        for path in (loop, tail):
            ribbon(front.shell, centre, 0.001 * size * path, 0.0038 * size)
    front.button(x, height, 0.010 * size, 0.017)


def lacing(front, shoulder):
    """Cross two paths between alternating eyelets over the fully lined centre panel."""
    levels = shoulder - np.linspace(0.113, 0.188, 4)
    for side in (-1, 1):
        for y in levels:
            eyelet(front, 0.025 * side, y, 0.0058)
        for i, (start, end) in enumerate(zip(levels, levels[1:])):
            x = side * (-1)**i * 0.025
            front.tape(line([x, start], [-x, end], 5), 0.0065, EDGE, 0.012 + side * 0.002)

"""Flat hardware, inset pockets and lapel edges, in millimetres below the shoulder."""

import numpy as np

from needlework import FACING, applique, piping
from trade.trim import snap
from underwear.panels import BAND, BUTTON, CLOTH, STITCH


def edge(gap, y):
    """Measure from the same five stations as the opening, including below the last button."""
    return np.interp(y, (0, 100, 220, 340, 500), gap)


def buttons(front, gap, levels, radius=6, face=BUTTON, offset=11):
    """Pair every button on the wearer's right with a worked slit on the left."""
    for down in levels:
        x = edge(gap, down) + offset
        snap(front, x, down, radius, 2.1, face, 1.9)
        piping(front, [(-x - radius, down), (-x + radius, down)], 2.4, FACING, 1.9)


def slider(front, gap, y, side=1, shift=0):
    """Let the tab rest on its own side of the open zip."""
    x = side * (edge(gap, y) + 6) + shift
    end = (x + side * 6, y + 22)
    piping(front, [(x, y), end], 7, BUTTON, 2.3)
    piping(front, [(x + side * 3, y + 10), end], 3.2, FACING, 3.5)


def welt(panel, start, end, width=13, *, zippered=False):
    """Recess the slit between two fabric lips, optionally leaving a metal pull."""
    axis = np.subtract(end, start)
    length = np.linalg.norm(axis)
    side = axis[::-1] * [-1, 1] * (0.5 * width / length)
    row = np.linspace(start, end, int(length / 11) + 2)
    applique(panel, row - side, row + side, BAND, 2.6, 3 if width > 15 else 2)
    piping(panel, [start, end], 3.3 if zippered else 2.2, BUTTON if zippered else FACING, 4)
    if zippered:
        piping(panel, [start, np.add(start, [4, 17])], 6, BUTTON, 5.2)


def fold(panel, side, rows, role, lift):
    """Pin each turn closely to the underlying roll, with a continuous one-millimetre return."""
    y, inner, outer = np.array(rows).T
    levels = np.unique(np.concatenate([y, np.linspace(y[0], y[-1], int(np.ptp(y) / 15) + 1)]))
    left = np.column_stack((side * np.interp(levels, y, inner), levels))
    right = np.column_stack((side * np.interp(levels, y, outer), levels))
    applique(panel, left, right, role, lift, 5)
    return np.column_stack((side * outer, y))


def collar(front, gap, span=132, length=65, role=CLOTH):
    """Shape the turning line of a soft point collar on both shoulders."""
    for side in (-1, 1):
        neck, tip = gap[0] + 1.8, span - 7
        line = fold(front, side, [(-63, 88, 98), (-48, max(80, neck), 117), (-27, neck, span),
                                  (2, neck, span + 4), (length * 0.5, tip - 28, span + 1),
                                  (length, tip - 5, tip)], role, 3.2)
        piping(front, line, 2.1, STITCH, 4.9)


def lapel(front, side, gap, profile, role=BAND, diagonal=None):
    """Keep the break line of the lapel just inside the placket, even along a diagonal zip."""
    heights, span = np.array(profile).T
    shift = np.interp(heights, *np.array(diagonal).T) if diagonal else 0
    widths = np.maximum(edge(gap, heights) + 3 + side * shift,
                        np.interp(heights, [-65, -44, -30], [88, 81, 0]))
    rows = np.column_stack((heights, widths, span))
    line = fold(front, side, rows, role, 4.2)
    piping(front, line, 2.4, STITCH, 5.7)


def flap(front, x, y, width, height, point=8, role=BAND):
    """Turn a mitred pocket flap down towards its recessed snap."""
    path = np.linspace([x - width / 2, y], [x + width / 2, y], 7)
    lower = path + [0, height]
    lower[:, 1] += point * (1 - 2 * abs(path[:, 0] - x) / width)
    front.patch(path, lower, role, 5, 3)
    piping(front, lower, 2, STITCH, 6.4)
    snap(front, x, y + height + point - 10, 4.8, 6, depth=1.5)


def buckle(panel, x, y, w=25, h=20, lift=5):
    """Fold a slim rectangular frame round a strap with a short tongue."""
    x1, x2 = x - w / 2, x + w / 2
    y1, y2 = y - h / 2, y + h / 2
    piping(panel, [(x1, y - 1), (x1, y1), (x2, y1), (x2, y2), (x1, y2), (x1, y + 1)], 3.5, BUTTON, lift)
    piping(panel, [(x - 3, y), (x2 + 2, y)], 3, BUTTON, lift + 1.1)

"""Original stitched trade marks, from a small nape label to a full back patch."""

import numpy as np

from needlework import FACING, piping
from trade.trim import snap
from underwear.panels import BAND, BUTTON, STITCH


def square(panel, x, y):
    """Spillholz: two offset carpenter's squares with an overhanging pencil."""
    at = np.array([x, y])
    piping(panel, at + [(-15, -16), (-15, 13), (15, 13)], 6, FACING, 2.1)
    piping(panel, at + [(-6, -8), (-6, 4), (7, 4)], 4, STITCH, 2.1)
    piping(panel, at + [(0, -2), (16, -18)], 4, BUTTON, 2.1)


def rivet(panel, x, y, scale=1, lift=2.2):
    """Pechdraht: a broken diamond, stitched back together around a single rivet."""
    for side in (-1, 1):
        path = np.array([(-3, -23), (-23, 0), (-3, 23)]) * [side, 1]
        piping(panel, [x, y] + path * scale, 6 * scale, BAND, lift)
    piping(panel, [x, y] + np.array([(8, -24), (-8, 24)]) * scale, 4 * scale, STITCH, lift + 0.8)
    snap(panel, x, y, 4.2 * scale, lift + 1.7)


def meter(panel, x, y, scale):
    """Klangbeton: five tower blocks make a sound meter above a split baseline."""
    for i, height in enumerate((16, 29, 21, 37, 12)):
        at = np.array([x + (i - 2) * 9 * scale, y + 12 * scale])
        piping(panel, [at, at - [0, height * scale]], 6 * scale, FACING if i % 2 else BUTTON, 2.2)
    for start, end in ((-21, 3), (9, 21)):
        piping(panel, [x, y] + np.array([(start, 18), (end, 18)]) * scale, 3 * scale, STITCH, 2.2)


def chalk(panel, x, y):
    """Kreidehaus: a tailor's triangular chalk with one clipped corner and a dart."""
    at = np.array([x, y])
    piping(panel, at + [(-10, 6), (-2, -11), (3, -10), (11, 6), (-6, 6)], 3.4, BAND, 2.1)
    piping(panel, at + [(-4, 9), (0, -2)], 2.2, BUTTON, 2.8)


def cairn(panel, x, y):
    """Steinkamm: an off-centre summit shelters a short traverse and a brass sun."""
    at = np.array([x, y])
    piping(panel, at + [(-24, 11), (-5, -12), (15, 11)], 5, FACING, 2.2)
    piping(panel, at + [(-4, 11), (18, 11), (23, 6)], 4, STITCH, 2.6)
    snap(panel, x + 13, y - 8, 4.3, 2.1)

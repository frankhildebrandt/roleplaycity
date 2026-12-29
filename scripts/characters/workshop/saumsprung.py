"""Fit two work cuts and two vintage pieces to the same adult wardrobe."""

import numpy as np

from bottoms.cuts import Cut as Shorts
from bottoms.sport import cord
from complexion import fade
from skirts.cuts import Cut as Skirt
from skirts.panels import panels
from skirts.waist import Waist
from underwear.panels import BAND, CLOTH, STITCH

from . import trousers
from .trim import panel


def pocket(view, at, sign, width, length):
    """Topstitch a deep patch with a sloping mouth and two clipped corners."""
    t = np.linspace(0, 1, 15)
    start = at + np.array([-sign * width / 2, 0])
    inset = 0.016 * np.maximum(0, 7 * t - 6)
    left = start + np.column_stack((sign * inset, -length * t))
    right = start + np.column_stack((sign * (width - inset), -length * t - 0.041 * (1 - t)))
    view.patch(left, right, CLOTH, 0.003, 11)
    lip = np.linspace(left[0], right[0], 13)
    view.tape(lip, 0.014, BAND, 0.0043, 3)
    view.tape(lip - [0, 0.008], 0.003, STITCH, 0.0055)
    for seam in (left, right, np.linspace(left[-1], right[-1], 10)):
        view.tape(seam, 0.003, STITCH, 0.0044)


def counter(shell, waist):
    """Place the ticket divider on one pocket and carry the centre back seam into the vent."""
    with panel(shell, waist.pattern) as front:
        for side in (-1, 1):
            pocket(front, [0.105 * side, waist.hip - 0.028], side, 0.116, 0.161)
        line = np.linspace([0.088, waist.hip - 0.044], [0.088, waist.hip - 0.189], 14)
        front.tape(line, 0.004, BAND, 0.005)
    with panel(shell, waist.pattern, 180) as back:
        back.tape(np.linspace([0, waist.hip - 0.012], [0, waist.hip - 0.259], 24), 0.005, STITCH)
        back.zipper(np.linspace([0, waist.hip - 0.012], [0, waist.hip - 0.112], 12), 0.0035)


def swing(shell, waist):
    """Close the side of the fitted yoke with two folded tabs above the bias folds."""
    with panel(shell, waist.pattern, -32) as view:
        for drop, width in ((0.039, 0.092), (0.077, 0.076)):
            u = np.linspace(0, 1, 12)
            path = np.column_stack((-0.076 + u * width, waist.hip - drop - 0.010 * np.sin(np.pi * u)))
            view.tape(path, 0.023, BAND, 0.0025, 4)
            view.tape(path - [0, 0.007], 0.0025, STITCH, 0.004)
            view.button(*path[-2], 0.007, 0.005)


SKIRTS = (
    (22, Skirt("swing", 0.425, 0.265, 12, 0.026), swing),
    (23, Skirt("counter", 0.504, 0.202, 5, 0.004, 0.007), counter),
)


def skirts(model, cuts=SKIRTS):
    """Use the cargo waist and shared lap pivots, including on the returned vent edges."""
    waist = Waist(model)
    _, y, z = waist.rows[:, :3].T
    front = fade(-0.02, -0.10, z) * fade(0, 0.034, y - waist.hip)
    waist.back[:, 2] -= 0.005 * front
    for index, cut, finish in cuts:
        shell = panels(waist, cut)
        shell.rows = [np.vstack(shell.rows)]
        shell.faces = [np.vstack(shell.faces)]
        shell.trim = [np.vstack(shell.trim)]
        finish(shell, waist)
        waist.export(shell, f"skirt{index}")


def galley(shell, pattern):
    """Feed the drawcord through the high waist and fold a towel loop over the right seam."""
    with panel(shell, pattern) as front:
        cord(front, pattern.hip + 0.024, 0.124)
        for side in (-1, 1):
            pocket(front, [0.112 * side, pattern.hip - 0.024], side, 0.128, 0.185)
    with panel(shell, pattern, 83) as view:
        u = np.linspace(0, 1, 15)
        loop = view.leg(1, 68 + 53 * np.sin(np.pi * u), 43 - 86 * u).T
        view.tape(loop, 0.023, BAND, 0.002 + 0.013 * np.sin(np.pi * u), 4)
        for end in (loop[0], loop[-1]):
            view.button(*end, 0.005, 0.004)


def deck(shell, pattern):
    """Fasten the broad fall front in two rows and stay the turned cuffs with short straps."""
    with panel(shell, pattern) as front:
        t = np.linspace(0, 1, 17)
        for side in (-1, 1):
            edge = np.column_stack((side * (0.106 - 0.041 * t**1.5), pattern.hip + 0.012 - 0.141 * t))
            front.tape(edge, 0.030, BAND, 0.003, 5)
            front.tape(edge + [side * 0.011, 0], 0.003, STITCH, 0.0044)
            for button in edge[[2, 8, 14]]:
                front.button(*button, 0.010, 0.005)
    for side in (-1, 1):
        with panel(shell, pattern, 66 * side) as view:
            tab = view.leg(side, np.linspace(137, 213, 11), -18 * side).T
            view.tape(tab, 0.028, BAND, 0.003, 4)
            view.button(*tab[2], 0.008, 0.005)


def shorts(model):
    """Cut the deeper cook's pockets and the short sailor cuffs on the overshorts block."""
    trousers.bake(model, {
        7: (Shorts("galley", 375, 105, 49, 12, 27, (23, 36, 39, 0, 0), 4), galley),
        8: (Shorts("deck", 251, 107, 57, 35, 12, (19, 29, 34, 0, 0), 2), deck),
    })

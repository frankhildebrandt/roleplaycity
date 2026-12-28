"""Soft ties, lacing and sculptural clasps for formal and stage outfits."""

import numpy as np

from .pattern import CLASP, DARK, LIGHT, MAIN, SHADE, STEEL, oval, rounded


def sash(b):
    """Gather two broad diagonal folds into a bow with uneven, notched tails."""
    b.strap(45, shape=lambda x, r: (-5 * np.sin(x / 70), r - 9 * np.exp(-((x - 63) / 78)**2)))
    x = np.linspace(-260, 63, 24)
    for sign in (-1, 1):
        y = sign * 11 * np.sin((63 - x) / 103) - 5 * np.sin(x / 70)
        b.tape(np.c_[x, y, np.full(len(x), 6)], 12, MAIN if sign == 1 else SHADE, 4)
    for side in (-1, 1):
        end = -62 if side == 1 else -82
        path = [[64, 0, 11], [64 + side * 9, -18, 19], [63 + side * 22, end * 0.63, 19],
                [66 + side * 26, end, 16]]
        b.tape(path, [12, 21, 28, 27], MAIN, 6, notch=10)
        loop = np.array([[0, -6], [36, -19], [46, -13], [50, 9], [42, 18], [0, 5]])
        b.plate(loop * [side, 1] + [64, -2], 23, 16, MAIN, 0.76)
        b.inlay(np.array([[0, 0], [36, -7], [40, 4]]) * [side, 1] + [64, -2], 24, SHADE, 3)
    b.plate(rounded(64, -2, 24, 33, 6), 28, 21)
    b.inlay(oval(64, -2, 12, 21), 29, MAIN, 4)


def cords(b):
    """Two twisted cords finish in crimped tassels at a side knot."""
    b.strap(12, SHADE)
    x = np.linspace(-440, 440, 97)
    for sign in (-1, 1):
        angle = x * np.pi / 22
        b.tape(np.c_[x, sign * 5 * np.sin(angle), 7 + sign * 3 * np.cos(angle)], 8, MAIN, 3)
        tip = [-47 + sign * 18, -70 + sign * 13, 16]
        b.tube(MAIN, [[-47, -4, 12], [-47 + sign * 14, -25, 16], tip], 4.5, 6)
        x0, y0, z = tip
        b.plate(rounded(x0, y0, 14, 16, 3), 22, 12)
        for i in range(-2, 3):
            b.tape([[x0 + 2.5 * i, y0 - 4, z], [x0 + i * 5, y0 - 30 + abs(i), z + 4]],
                   [3, 5], MAIN if i % 2 else SHADE, 2)
    b.wire(oval(-47, -1, 29, 26), 11, 4)
    b.stud(-47, -1, 9, LIGHT, 17, 12)


def deco(b):
    """Frame a faceted jewel with stepped, symmetrical metal rays."""
    b.strap(24, shape=lambda x, r: (0, r + 10 * np.exp(-(x / 74)**2)))
    for side in (-1, 1):
        for i in range(3):
            start = [side * 12, 11 - 11 * i, 10]
            end = [side * (87 - 16 * i), 12 - 12 * i, 8]
            b.tape(np.linspace(start, end, 6), np.linspace(8, 10, 6), CLASP, 3)
        b.keeper(side * 108, 27, 8, CLASP)
    diamond = np.array([[0, 31], [-29, 0], [0, -31], [29, 0]])
    b.plate(diamond, 15, 11)
    b.inlay(diamond * 0.77, 17, DARK)
    b.inlay(diamond * 0.65, 18, MAIN, 9, faceted=True)
    b.inlay(np.array([[0, 18], [-16, 0], [-4, 4]]), 23, LIGHT, 1)


def lace(b):
    """Shape the waist into two curved busks with crossed ties and metal eyes."""
    b.strap(46, shape=lambda x, r: (0, r + 12 * np.exp(-(x / 88)**2)))
    b.plate(rounded(0, 0, 61, 64, 6), 9, 6, SHADE)
    for side in (-1, 1):
        x = side * 22
        for y in (-22, -7, 8, 23):
            b.eyelet(x, y, 5.2, STEEL, 7, 11)
        for y in (-22, -7, 8):
            b.tape([[x, y, 9.5], [0, y + 7, 13 + side], [-x, y + 15, 9.5]], 4, CLASP, 1.6)
        for distance in (39, 68):
            b.tape([[side * distance, -26, 6.7], [side * (distance - 4), 0, 7.5],
                    [side * distance, 26, 6.7]], 5, SHADE, 2)


def moon(b):
    """A crescent clasp and graduated four-point stars riding a dipped ribbon."""
    b.strap(18, shape=lambda x, r: (-13 * np.exp(-(x / 94)**2), r))
    angle = np.linspace(0.35 * np.pi, 1.65 * np.pi, 25)
    arc = np.c_[23 * np.cos(angle), -6 + 23 * np.sin(angle), np.full(len(angle), 11)]
    b.tape(arc, 1 + 16 * np.sin(np.linspace(0, np.pi, len(angle))), CLASP, 5)
    for x, y, size in ((6, -6, 14), (41, -11, 13), (-55, -10, 10), (83, -7, 9), (-93, -5, 8)):
        star = oval(x, y, 1.5 * size, 2 * size, 8)
        star[1::2] = [x, y] + (star[1::2] - [x, y]) * 0.35
        b.inlay(star, 8, CLASP, 5)
        b.stud(x, y, 2.8, LIGHT, 14)
    for side in (-1, 1):
        t = np.linspace(0, 1, 12)
        b.tape(np.c_[side * (32 + 107 * t), -12 + 11 * t - 20 * np.sin(t * np.pi), np.full(len(t), 9)],
               3.2, CLASP, 1.7)
        b.stud(side * 138, -1, 4, CLASP)

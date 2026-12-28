"""Cotton webbing, athletic clips and utility carriers."""

import numpy as np

from .pattern import CLASP, DARK, IVORY, LIGHT, MAIN, SHADE, STEEL, oval, rounded
from .waist import LENGTH


def canvas(b):
    """Fold a striped webbing end back through two cast D-rings."""
    b.strap(32)
    for y in (-10, 10):
        b.tape(np.linspace([-LENGTH / 2, y, 7], [LENGTH / 2, y, 7], 49), 3, LIGHT)
    for x in (-17, -4):
        angle = np.linspace(-np.pi / 2, np.pi / 2, 11)
        rim = np.c_[x + 23 * np.cos(angle), 18 * np.sin(angle)]
        b.wire(rim, 9, 3)
    tail = np.linspace([2, 0, 14], [136, -6, 10], 11)
    b.tape(tail, 26, MAIN, 1.5)
    for y in (-8, 8):
        b.tape(tail + [0, y, 1.6], 3, LIGHT)
    b.plate(rounded(138, -6, 10, 28, 2), 14, 6)
    b.plate(rounded(59, -3, 12, 37, 2), 17, 13, SHADE)


def sprint(b):
    """A low-profile side release with recessed tabs and reflective chevrons."""
    b.strap(27, shape=lambda x, r: (0, r + 5 * np.exp(-(x / 81)**2)))
    b.plate(rounded(0, 0, 73, 37, 8), 11, 8, DARK)
    b.plate(rounded(-18, 0, 34, 34, 6), 14, 5)
    for y in (-10, 10):
        b.plate(rounded(15, y, 25, 9, 3), 13, 6, SHADE)
    b.inlay(oval(-17, 0, 21, 21), 15, MAIN, 2.5)
    b.tape([[0, 0, 13], [35, 0, 13]], 5, CLASP, 1.4)
    for side in (-1, 1):
        b.wire(rounded(side * 44, 0, 15, 32, 3), 8, 2.6, DARK, 5)
        for x in (70, 83, 96):
            b.tape([[x * side, -11, 6.8], [(x - 7) * side, 0, 7], [x * side, 11, 6.8]],
                   6, IVORY if x == 70 else CLASP)


def service(b):
    """Heavy duty webbing, a chamfered locking plate and contrasting keeper sets."""
    b.strap(51)
    for side in (-1, 1):
        for x in (62, 89, 190, 315):
            b.keeper(x * side, 53, 15, SHADE)
        for y in (-14, 14):
            b.stud(side * 89, y, 3, STEEL, 12)
    rim = np.array([[40, -15], [40, 15], [29, 25], [-34, 25], [-40, 19], [-40, -19], [-34, -25], [29, -25]])
    b.plate(rim, 13, 10)
    b.inlay(rim * [0.84, 0.72], 14, SHADE)
    b.plate(rounded(-6, 0, 46, 22, 4), 17, 6)
    for x in (-20, -11, -2, 7):
        b.tape([[x, -7, 17.5], [x, 7, 17.5]], 3, LIGHT, 1.3)


def utility(b):
    """A snap pouch and three webbing loops frame a small fast-release clip."""
    b.strap(41)
    b.plate(rounded(-12, 0, 57, 43, 5), 13, 8, DARK)
    b.plate(rounded(-13, 0, 40, 28, 4), 15, 5)
    b.tape([[-22, -10, 16], [-22, 10, 16]], 5, SHADE)
    for x in (-69, -92, -115):
        b.keeper(x, 43, 17, SHADE)
        b.stud(x, 11, 3.6, CLASP, 12)
    b.wire(rounded(-70, -29, 21, 27, 7), 11, 3, STEEL)
    pocket = np.insert(rounded(88, -12, 78, 70, 11), [3, 9], [[88, 23], [88, -47]], axis=0)
    b.plate(pocket, 24, 23, SHADE, 0.90)
    flap = np.array([[47, 21], [47, -3], [87, -19], [126, -3], [126, 10],
                     [116, 21], [97, 21], [77, 21], [57, 21]])
    b.plate(flap, 30, 13, MAIN)
    b.stud(87, -7, 6, CLASP, 34, 12)
    b.tape(np.c_[flap[:4], np.full(4, 31)], 2, LIGHT, 1)


def running(b):
    """A crescent-shaped zip pouch arcs over the narrower elastic wings."""
    b.strap(22, shape=lambda x, r: (0, r + 10 * np.exp(-(x / 118)**2)))
    t = np.linspace(-1, 1, 23)
    x = 114 * t
    fullness = 1 - t**2
    width = 17 + 50 * fullness
    profile = [(-0.45, 1, 0), (-0.5, 6, 6), (-0.36, 8, 14), (-0.06, 9, 19),
               (0.18, 9, 17), (0.36, 8, 14), (0.5, 6, 6), (0.45, 1, 0)]
    rings = [np.c_[x, width * y - 5 * fullness, z + depth * fullness] for y, z, depth in profile]
    b.loft(MAIN, np.stack(rings, axis=1))
    rib = rings[4][1:-1] + [0, 0, 0.7]
    b.tape(rib, 7.5, DARK, 1)
    b.tape(rib + [0, 0, 1.2], 2.3, LIGHT)
    b.plate(rounded(55, 6, 15, 11, 3), 29, 10)
    b.wire(rounded(60, -4, 10, 22, 4), 30, 2.3)
    b.keeper(-133, 31, 13, CLASP)
    b.keeper(133, 31, 13, CLASP)

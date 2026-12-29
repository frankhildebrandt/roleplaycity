"""Sielschloss belts for work, the street and the club."""

import numpy as np

from .pattern import CLASP, DARK, IVORY, LIGHT, MAIN, SHADE, STEEL, oval, rounded


def hammer(b):
    """Rivet an open steel hammer cradle to a dropped, double-layer leather carrier."""
    b.strap(44, z=5.4)
    b.prong(62, 47, pins=(-10, 10))
    b.keeper(-49, 49, 13)
    for x in (-80, -102, -124, -146):
        for y in (-10, 10):
            b.inlay(oval(x, y, 5, 6, 8), 6.7, DARK)
    leather = np.array([[63, 23], [63, -22], [74, -37], [95, -40],
                        [119, -37], [132, -20], [132, 23], [98, 23]])
    b.plate(leather, 12, 10, SHADE)
    b.tape(np.c_[leather[:7], np.full(7, 12.5)], 2.4, LIGHT)
    for x in (74, 120):
        b.stud(x, 12, 4, STEEL, 15)
        b.plate(rounded(x, -10, 11, 23, 3), 15, 6)
    loop = [(74, -10, 13), (74, -11, 21), (78, -14, 29), (87, -16, 33), (98, -16, 34),
            (109, -16, 33), (116, -14, 29), (120, -11, 21), (120, -10, 13)]
    b.tube(STEEL, loop, 4, 8)


def rings(b):
    """Join two studded slings to a large loose centre ring, leaving daylight below the strap."""
    b.strap(32, y=4)
    b.wire(oval(0, -17, 54, 54, 20), 14, 4.5, STEEL)
    b.plate(rounded(0, 7, 19, 34, 3), 17, 13, SHADE)
    b.stud(0, 6, 4, CLASP, 20)
    for side in (-1, 1):
        b.keeper(side*141, 45, 16)
        b.wire(oval(side*141, -15, 30, 30), 12, 3.2, STEEL)
        t = np.linspace(0, 1, 13)
        y = -29 + 4*t - 28*np.sin(t*np.pi)
        b.tape(np.c_[side*(23 + 112*t), y, 14 + 3*np.sin(t*np.pi)], 12, CLASP, 2)
        for x in (39, 61, 83, 105, 166, 188, 210, 232):
            b.inlay(oval(side*x, 5, 13, 14, 6), 5.7, STEEL, 8, faceted=True)
        for x in (46, 118):
            b.stud(side*x, np.interp(x, 23 + 112*t, y), 3.2, STEEL, 20)


def splice(b):
    """Turn a mix of reclaimed webbing offcuts into a belt with a hand-laced join."""
    b.strap(36, shape=lambda x, r: (2*np.sin(x/54), r + 2.5*np.sin(x/31)))
    for x, role in ((-154, CLASP), (-69, SHADE), (41, CLASP), (141, SHADE), (254, CLASP), (374, SHADE)):
        path = np.linspace([x - 34, -1, 7], [x + 31, 1, 7], 7)
        b.tape(path, [30, 35, 38, 38, 35, 34, 28], role, 1.7)
        for dx in (-24, -12, 0, 12, 24):
            for y in (-12, 12):
                b.tape([[x + dx - 3, y - 1, 9], [x + dx + 4, y, 9]], 2.4, IVORY, 0.8)
    for side in (-1, 1):
        for y in (-12, 0, 12):
            b.eyelet(side*14, y, 4, STEEL, z=10)
        for y in (-12, 0):
            b.tube(LIGHT, [[side*14, y, 10], [0, y + 6, 14 + 2*side], [-side*14, y + 12, 10]], 2.1, 5)
    b.wire(rounded(94, 0, 27, 38, 5), 10, 3, STEEL)
    b.tape([[95, 8, 12], [89, -11, 15], [79, -33, 14], [75, -55, 11]], 17, MAIN, 3, notch=6)


def pouch(b):
    """Stack a second pocket over a gusseted zip pouch and offset the release clip."""
    b.strap(29)
    b.plate(rounded(-105, 0, 56, 32, 6), 12, 9, DARK)
    for y in (-7, 7):
        b.plate(rounded(-114, y, 30, 8, 3), 15, 5)
    for x in (-64, 130):
        b.keeper(x, 36, 12)
    rim = np.array([[-45, 18], [-49, -10], [-31, -42], [6, -56], [49, -57],
                    [88, -48], [111, -21], [112, 16], [84, 23], [42, 26], [3, 25]])
    b.plate(rim, 18, 17, SHADE, 0.85)
    b.tape([[-33, 8, 19], [-3, 11, 20], [41, 12, 20], [77, 10, 20], [98, 6, 19]], 6, DARK, 2)
    for x in range(-24, 94, 6):
        y = 12 - (x - 30)**2 / 840
        b.tape([[x, y - 2, 22], [x, y + 2, 22]], 2.6, STEEL)
    b.wire(rounded(-17, 1, 10, 20, 4), 24, 2, CLASP)
    b.plate(rounded(42, -19, 83, 37, 9), 24, 13, MAIN, 0.94)
    b.plate(rounded(42, -10, 85, 19, 5), 26, 7, SHADE, 0.94)
    b.plate(rounded(42, -16, 15, 19, 4), 28, 6)
    b.stud(42, -20, 3.4, STEEL, 30)


def onyx(b):
    """Seat a domed black oval in two half-moon jaws on a fine leather strap."""
    b.strap(23)
    b.plate(oval(0, 0, 64, 39, 24), 11, 9)
    b.wire(oval(0, 0, 50, 31, 20), 13, 1.9, STEEL)
    rings = [np.c_[oval(0, 0, w, h, 20), np.full(20, z)] for w, h, z in
             ((48, 29, 11), (43, 26, 15), (33, 20, 18), (17, 10, 19))]
    b.loft(DARK, rings)
    for side in (-1, 1):
        b.wire(rounded(side*43, 0, 28, 26, 8), 9, 2.5)
        b.keeper(side*65, 26, 9, CLASP)
        b.tape([[side*33, 0, 12], [side*46, 0, 10], [side*57, 0, 10]], [10, 5, 4], CLASP, 2)


CUTS = (hammer, rings, splice, pouch, onyx)

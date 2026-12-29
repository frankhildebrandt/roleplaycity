"""Four dinner pleats and a working barber's holster, cut on the two waist blocks."""

import numpy as np

from belts.pattern import CLASP, DARK, IVORY, MAIN, SHADE, STEEL, oval, rounded
from footwear.geometry import strips


def cummerbund(b):
    """Fan the four upward folds out from a slim back strap and hide the clasp beside the hip."""
    def shape(x, half):
        fullness = np.cos(np.pi*np.clip(x/440, -0.5, 0.5))**4
        return 0, 15+(half-15)*fullness

    b.strap(52, SHADE, shape=shape, count=64)
    x = np.arange(-16, 17)*13.75
    y, half = shape(x, 26)
    for i in range(4):
        rows = []
        for v, lift in ((0, 6.3), (0.67, 11.7), (0.91, 12.2), (0.97, 11.8), (0.99, 6.2)):
            line = y + half*((i+v)*0.48-0.96)
            rows.append(np.c_[x, line, 6+(lift-6)*(1-0.85*(x/220)**4)])
        b.mesh(MAIN, rows, strips(len(rows), len(x), False))
    for sign in (-1, 1):
        b.keeper(sign*219, 31, 13, MAIN)
    with b.rigid():
        b.plate(rounded(-184, 0, 25, 33, 5), 13, 9, CLASP)
        b.plate(rounded(-184, 0, 19, 28, 4), 14, 3, MAIN)
        diamond = np.array([[-184, 11], [-192, 0], [-184, -11], [-176, 0]])
        b.inlay(diamond, 14.6, CLASP, 3, faceted=True)


def scissors(b, x):
    """Seat the blades behind the leather and leave the offset finger rest clear of the second loop."""
    for side in (-1, 1):
        y = 52+4*side
        b.wire(oval(x+side*15, y, 23, 30, 16), 24, 2.8, STEEL)
        b.tube(STEEL, [(x+side*12, y-14, 24), (x+side*8, 24, 24), (x, 7, 24),
                       (x-side*8, -25, 24)], 3.2)
    b.tube(STEEL, [(x+25, 62, 24), (x+30, 67, 24), (x+30, 76, 24)], 2.5)
    b.stud(x, 7, 5, CLASP, 29)


def comb(b, x):
    """Separate the ivory teeth along a straight spine so the gaps remain visible in profile."""
    b.plate(rounded(x, 20, 6, 94, 2, 2), 25, 4, IVORY)
    for i in range(12):
        y = 16+4.4*i
        b.tube(IVORY, [(x, y, 23), (x-16, y, 23)], 1.28, 5)


def holster(b, x):
    """Round the two pockets over a shared back, binding the lip below the scissor pivot."""
    with b.rigid(recess=68):
        b.plate(rounded(x, -35, 101, 121, 13), 18, 15, SHADE, 0.94)
        scissors(b, x+12)
        comb(b, x-23)
        b.plate(rounded(x, -44, 94, 83, 11), 33, 18, MAIN, 0.92)
        b.plate(rounded(x, -6, 95, 10, 4), 35, 17, DARK)
        b.plate(rounded(x-18, -43, 9, 78, 4), 34, 8, SHADE)
        for dx in (-39, -18, 39):
            b.stud(x+dx, -6, 3.1, CLASP, 37)
        path = rounded(x, -45, 85, 71, 8)
        b.wire(path, 33.25, 0.9, IVORY, 4)
        b.plate(rounded(x+12, -43, 38, 22, 5), 35, 4, SHADE)
        for i in range(-1, 2):
            x0 = x+12+i*9
            b.tape([[x0-4, -50, 36], [x0+4, -36, 36]], 4, CLASP)


def barber(b):
    """Fasten a short apron belt in front and move the holster off the crease of the thigh."""
    b.strap(34)
    b.prong(57, 35, radius=3.5)
    for x in (-54, 51):
        b.keeper(x, 39, 12)
    for x in (-79, -103, -127):
        b.eyelet(x, 0, 4.2)
    holster(b, 132)


CUTS = (cummerbund, barber)

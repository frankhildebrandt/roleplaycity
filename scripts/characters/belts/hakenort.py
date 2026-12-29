"""Fit the transmitter pouch and the climbing rack to the shipped waist blocks."""

import numpy as np

from .pattern import CLASP, DARK, IVORY, LIGHT, MAIN, SHADE, STEEL, rounded


def transmitter(b, x):
    """Keep the tuner, short aerial and signal meter rigid inside the rounded fabric pocket."""
    with b.rigid(recess=18):
        b.plate(rounded(x, -5, 54, 95, 8), 35, 25, DARK, 0.94)
        b.plate(rounded(x, 24, 43, 26, 4), 37, 5, STEEL)
        b.inlay(rounded(x, 29, 34, 9, 2), 37.6, DARK)
        for i in range(5):
            b.inlay(rounded(x-11+5*i, 27+0.5*i, 3, 3+i, 1, 2), 38, LIGHT)
        for y in (16, 20):
            b.inlay(rounded(x, y, 34, 2, 0.8, 2), 38, DARK)
        b.tube(DARK, [[x+15, 41, 22], [x+15, 53, 22]], 6, 9)
        b.tube(DARK, [[x+15, 51, 22], [x+16, 74, 23], [x+19, 102, 24]], 2.8, 8)
        b.tube(CLASP, [[x+19, 100, 24], [x+19, 104, 24]], 3.2, 8)
        for dx in (-15, 0):
            b.tube(STEEL, [[x+dx, 41, 22], [x+dx, 46, 22]], 6, 10)
            b.tube(DARK, [[x+dx, 46, 22], [x+dx, 52, 22]], 6, 10)
        b.plate(rounded(x, -26, 63, 65, 8), 40, 35, SHADE, 0.92)
        b.plate(rounded(x, 4, 64, 8, 3), 41.5, 33, MAIN)
        b.plate(rounded(x, -24, 20, 64, 3), 42, 4, MAIN)
        b.plate(rounded(x, -24, 15, 20, 3), 44, 4, DARK)
        b.inlay(rounded(x, -24, 12, 6, 2), 44.6, CLASP)
        for dx in (-24, 24):
            b.stud(x+dx, -47, 2.8, STEEL, 41)


def radio(b):
    """Clip the receiver in front of the hip and place the release tabs just off centre."""
    b.strap(34)
    for x in (-117, -68, 34, 115):
        b.keeper(x, 38, 13)
    with b.rigid():
        b.plate(rounded(-14, 0, 62, 39, 6), 13, 10, DARK)
        b.plate(rounded(-9, 0, 35, 37, 5), 16, 5, CLASP)
        for y in (-10, 10):
            b.plate(rounded(-32, y, 21, 8, 3), 15, 6, SHADE)
        for x in (-17, -10, -3):
            b.tape([[x-3, -7, 16.8], [x+3, 7, 16.8]], 2.4, DARK)
    transmitter(b, 115)


def carabiner(b, x, tilt, role):
    """Bend a D-shaped spine, leaving a separate gate and a knurled locking collar."""
    c, s = np.cos(tilt), np.sin(tilt)

    def at(u, v):
        return [x+c*u-s*v, -32+s*u+c*v, 23+0.05*v]

    with b.rigid():
        spine = [(13, 5), (15, 11), (14, 18), (9, 23), (2, 24), (-6, 21), (-10, 14),
                 (-14, -11), (-12, -20), (-6, -24), (1, -24), (7, -20), (10, -14)]
        b.tube(role, [at(u, v) for u, v in spine], 3.6, 8)
        b.tube(STEEL, [at(10, -15), at(13, 6)], 2.7, 7)
        b.tube(DARK, [at(11, -9), at(12.6, 2)], 4.1, 8)
        for v in (-7, -4, -1):
            b.tube(CLASP, [at(12+0.14*v, v), at(12.2+0.14*v, v+1.3)], 4.5, 8)


def climb(b):
    """Flare the padded backing towards the hips and hang two clips from one gear loop."""
    def padding(x, half):
        arch = np.sin(x*np.pi/440)**2
        return 6*arch, half+9*arch

    b.strap(38, SHADE, shape=padding)
    b.strap(25, MAIN, z=7.8)
    b.prong(50, 30, x=28, radius=3)
    b.keeper(-26, 34, 17, DARK)
    b.keeper(72, 32, 12, DARK)
    for sign in (-1, 1):
        for x in (94, 184):
            b.keeper(sign*x, 42, 14, DARK)
            b.stud(sign*x, 9, 3, STEEL, 12)
        loop = [(94, -4, 9), (98, -14, 17), (108, -19, 23), (132, -21, 26),
                (162, -19, 24), (176, -13, 19), (184, -4, 9)]
        b.tube(IVORY, [(sign*x, y, z) for x, y, z in loop], 3.8, 7)
    carabiner(b, -151, -0.23, CLASP)
    carabiner(b, -114, 0.19, STEEL)


CUTS = (radio, climb)

"""Leather cuts, from a restrained dress strap to a Western concho."""

import numpy as np

from .pattern import CLASP, DARK, LIGHT, MAIN, SHADE, STEEL, oval


def holes(b, xs, y):
    for x in xs:
        b.inlay(oval(x, y, 5, 5, 8), 6.6, DARK, -0.3)


def bridle(b):
    b.strap(33)
    b.prong(50, 37)
    b.keeper(-44, 38)
    holes(b, (45, 70, 95, 120), 0)
    for y in (-7, 7):
        b.stud(-59, y, 2.6, STEEL)


def fine(b):
    """Two interlocked rings on a thin patent strap with metal tips."""
    b.strap(15)
    for side in (-1, 1):
        angle = np.linspace(0, np.pi * 2, 19)
        ring = np.c_[side * 12 + 17 * np.cos(angle), 14 * np.sin(angle), 10 + side * 3 * np.sin(angle)]
        b.tube(CLASP, ring, 2.8)
        b.keeper(side * 40, 18, 8, CLASP)
        b.stud(side * 52, 0, 2, LIGHT)


def double_pin(b):
    b.strap(47)
    b.prong(59, 49, pins=(-11, 11), radius=3.6)
    b.keeper(-43, 52)
    b.keeper(-61, 52, 7, CLASP)
    for y in (-11, 11):
        holes(b, range(47, 150, 25), y)
        b.stud(-79, y, 3.8, STEEL)


def western(b):
    """A scalloped plate, raised fluting and two smaller side medallions."""
    b.strap(33, shape=lambda x, r: (0, r + 6 * np.exp(-(x / 74)**2)))
    angle = np.arange(32) * np.pi / 16
    rim = oval(0, 0, 82, 57, 32) * (1 + 0.055 * np.cos(angle * 8))[:, None]
    b.plate(rim, 13, 9)
    b.inlay(oval(0, 0, 63, 41), 14.8, SHADE)
    for i in range(8):
        theta = i * np.pi / 4
        rays = np.array([[10, 0], [17, -3], [26, 0], [17, 3]])
        flower = rays @ [[np.cos(theta), np.sin(theta)], [-np.sin(theta), np.cos(theta)]]
        b.inlay(flower * [1, 0.65], 16, CLASP, 2)
    b.stud(0, 0, 7, LIGHT, 18, 12)
    for side in (-1, 1):
        b.plate(oval(side * 78, 0, 26, 22, 12), 10, 6)
        b.stud(side * 78, 0, 6, MAIN, 12)


def braid(b):
    """Weave three rounded leather strands over a narrow backing, captured in leather ends."""
    b.strap(25, SHADE)
    t = np.linspace(0, 9 * np.pi, 69)
    x = np.linspace(54, 826, len(t))
    free = np.clip(np.minimum(x - 54, 826 - x) / 17, 0, 1)
    for phase, role in enumerate((MAIN, SHADE, MAIN)):
        angle = t + phase * 2 * np.pi / 3
        path = np.c_[x, 11 * np.sin(angle), 4 + free * (4 + 3.8 * np.sin(2 * angle))]
        b.tape(path, 12, role, 3)
    b.wire(oval(0, 0, 53, 36, 16), 10, 3.1)
    b.tube(CLASP, [[-26, 0, 10], [26, 0, 11]], 2)
    for side in (-1, 1):
        b.keeper(side * 45, 34, 39, MAIN)
        b.stud(side * 45, 0, 3.4, CLASP, 13)


def roller(b):
    """Saddle-stitched suede with a knurled barrel and side cheeks."""
    b.strap(29)
    b.prong(52, 33, radius=2.8)
    b.tube(STEEL, [[25, -13, 11], [25, 13, 11]], 4.7, 10)
    for y in (-13, -7, 7, 13):
        b.tube(CLASP, [[25, y - 1, 11], [25, y + 1, 11]], 5.2, 8)
    b.keeper(-39, 32, 9)
    holes(b, range(45, 140, 22), 0)
    for side in (-1, 1):
        for x in range(43, 176, 12):
            for y in (-10, 10):
                b.tape([[x * side, y, 6.7], [(x + 7) * side, y, 6.7]], 1.5, LIGHT)

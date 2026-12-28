"""Form a different clasp, keeper and rhythm of hardware for each street belt."""

import numpy as np

from .pattern import CLASP, DARK, LIGHT, MAIN, SHADE, STEEL, oval, rounded


def grommets(b):
    """Roll the rims of a single row of large eyelets into a broad band."""
    b.strap(37)
    b.wire(rounded(-1, 0, 60, 42, 15), 10, 4)
    b.tube(CLASP, [[-31, 0, 10], [0, 0, 13], [32, 0, 12]], 2.8)
    b.keeper(-47, 42, 9, STEEL)
    for x in range(55, 820, 45):
        b.eyelet(x, 0, 8.5)


def studs(b):
    """Stagger two rows of square-based pyramids on either side of the centre ridge."""
    b.strap(43)
    rim = np.array([[35, 0], [22, 23], [-22, 23], [-35, 0], [-22, -23], [22, -23]])
    b.plate(rim, 11, 9)
    b.inlay(rim * 0.79, 12.5, DARK)
    b.inlay(rim * [0.65, 0.67], 14, CLASP, 6, faceted=True)
    for i, x in enumerate(np.linspace(52, 828, 53)):
        y = 9 if i % 2 else -9
        corners = np.array([[-7, -7], [7, -7], [7, 7], [-7, 7]]) + [x, y]
        b.inlay(corners, 5.5, CLASP, 7, faceted=True)
        if i % 2 == 0:
            b.inlay(oval(x, -y, 7, 7, 4), 5.5, STEEL, 4)


def twins(b):
    """Stagger two working buckles across two independently rolled belts."""
    for side in (-1, 1):
        b.strap(13, y=side * 12, count=44)
        b.prong(37, 16, side * 16, side * 12, radius=2.3)
        b.keeper(side * 53, 42, 9)
        for y in (-12, 12):
            b.stud(side * 53, y, 2.8, CLASP, 12)
        b.keeper(side * 297, 41, 12, CLASP)


def chain(b):
    """Alternate tilted oval links and suspend a pointed drop from the central toggle."""
    b.strap(13, SHADE, y=6)
    for side in (-1, 1):
        b.keeper(side * 144, 23, 12, CLASP)
        b.stud(side * 144, 4, 3, STEEL, 12)
        for i in range(7):
            t = (i + 0.5) / 7
            center = np.array([side * (14 + 132 * t), 4 - 22 * np.sin(t * np.pi)])
            a = np.linspace(0, 2 * np.pi, 11)
            tilt = 1.0 if i % 2 else 0
            x, y = 12.5 * np.cos(a), 8 * np.sin(a)
            slope = -side * 0.51 * np.cos(t * np.pi)
            path = np.c_[center[0] + x, center[1] + y * np.cos(tilt) + x * slope, 11 + y * np.sin(tilt)]
            b.tube(CLASP, path, 2.6, 5)
    b.wire(oval(0, 2, 31, 30), 11, 3.2)
    b.tube(LIGHT, [[-20, -4, 16], [20, 10, 16]], 3.2)
    b.plate(np.array([[0, -9], [-10, -24], [0, -43], [10, -24]]), 14, 6)
    b.inlay(oval(0, -24, 10, 17, 8), 15, MAIN, 3)

"""Heel seats, replaceable tips and sculpted supports for Sielmond."""

import numpy as np

from footwear import ACCENT, GOLD, MAIN, SHADE, SOLE
from footwear.extra_parts.heels import stack
from footwear.geometry import strips


def carved(s, *levels, role=MAIN, power=1):
    """Loft sections given as fractional height, fore-aft centre and two half axes."""
    angle = np.arange(16) * (np.pi / 8)
    circle = np.c_[np.sin(angle), np.zeros_like(angle), np.cos(angle)]
    shape = np.sign(circle) * abs(circle) ** power

    def ring(y, z, width, depth):
        return shape * [width * s.width, 1, depth] + [1, y, z]

    rows = [ring(3 + t * (s.heel - 2), z, w, d) for t, z, w, d in levels]
    rows.append(ring(s.heel + 1, 44, 28, 33))
    _, z, w, d = levels[0]
    s.loft(SOLE, [ring(0, z, w * 0.92, d * 0.92), ring(1, z, w, d), rows[0]])
    rounded = [a + (b - a) * t for a, b in zip(rows, rows[1:]) for t in (0.25, 0.75)]
    s.loft(role, [rows[0], *rounded, rows[-1]])


def needle(s, rake=0, radius=4.5, role=MAIN):
    """Sweep a narrow pin forward under the heel pad and broaden at the seat."""
    z = 42 + rake
    r = radius
    carved(s, (0, z, r, r + 0.7), (0.32, z - rake * 0.5, r + 0.1, r + 1),
           (0.6, 40, r + 1, r + 2.5), (0.76, 39, r + 3, r + 6),
           (0.88, 40, 13, 18), (0.96, 42, 21, 26), role=role)


def fan(s):
    """Spread five curved blades between one shared tip and the broad heel seat."""
    h = s.heel
    stack(s, SOLE, (0, 12, 12), (3, 13, 13))
    stack(s, GOLD, (3, 13, 13), (7, 13, 13), (10, 11, 12))
    stack(s, SHADE, (h - 9, 20, 32), (h - 4, 25, 34), (h + 1, 28, 35))
    angle = np.arange(10) * (np.pi / 5)
    for i in range(-2, 3):
        rings = []
        for t in np.linspace(0, 1, 7):
            x = np.sin(angle) * (8 + 9 * t - abs(i))
            y = 8 + (h - 14) * t
            z = 44 + i * (3.3 + 10 * t) - 6 * np.sin(t * np.pi)
            rings.append(np.c_[1 + x, np.full_like(x, y), z + (3 + t) * np.cos(angle)])
        s.loft(ACCENT if i % 2 else MAIN, rings)


def oval(s):
    """Bevel both faces and the gilded inner return of a hollow oval heel."""
    stack(s, SOLE, (0, 13, 14), (3, 14, 15))
    stack(s, SHADE, (3, 14, 15), (10, 14, 16))
    h = s.heel
    stack(s, SHADE, (h - 12, 15, 21), (h - 5, 23, 29), (h + 1, 28, 34))
    a = np.arange(32) * (np.pi / 16)

    def wall(role, *profile):
        rings = [np.c_[1 + x * (12 + 2 * np.cos(a)), h / 2 + r * (h / 2 - 5) * np.cos(a),
                       44 + r * 29 * np.sin(a)] for x, r in profile]
        s.mesh(role, rings, strips(len(rings), len(a), True))

    wall(MAIN, (-1, 0.91), (-0.8, 1), (0.8, 1), (1, 0.91))
    wall(ACCENT, (1, 0.91), (1, 0.71))
    wall(GOLD, (1, 0.71), (0.84, 0.64), (-0.84, 0.64), (-1, 0.71))
    wall(ACCENT, (-1, 0.71), (-1, 0.91))

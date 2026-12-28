"""Bevelled block heels and open frames, in millimetres above the ground."""

import numpy as np

from footwear import ACCENT, MAIN, METAL, SHADE, SOLE
from footwear.geometry import strips


def block(s, role, *levels, power=0.4, twist=0):
    """Turn a rounded rectangle, moving its centre fore or aft at each level."""
    a = np.arange(16) * np.pi / 8
    corners = np.c_[np.sin(a), np.cos(a)].round(8)
    x, z = (np.sign(corners) * abs(corners) ** power).T
    rings = []
    for y, center, width, depth in levels:
        angle = np.deg2rad(twist * y / s.heel)
        c, d = np.cos(angle), np.sin(angle)
        rings.append(np.c_[1 + s.width * (width * x * c - depth * z * d),
                           np.full_like(x, y), center + depth * z * c + width * x * d])
    s.loft(role, rings)
    return np.asarray(rings)


def porthole(s):
    """Join a rubber foot and a broad heel seat with a metal-lined transverse bore."""
    block(s, SOLE, (0, 43, 26, 19), (3, 43, 28, 22), (9, 43, 26, 22))
    block(s, SHADE, (60, 43, 26, 26), (67, 43, 32, 34))
    angles = np.arange(28) * np.pi / 14
    y, z = np.cos(angles), np.sin(angles)

    def shell(role, *profile):
        loops = [np.c_[1 + x + 2 * y, 35 + 32 * r * y, 43 + 37 * r * z] for x, r in profile]
        s.mesh(role, loops, strips(len(loops), len(y), True))

    shell(MAIN, (-23, 0.89), (-21, 0.97), (-16, 1), (16, 1), (21, 0.97), (23, 0.89))
    shell(ACCENT, (23, 0.89), (23, 0.68))
    shell(METAL, (23, 0.68), (21, 0.6), (-21, 0.6), (-23, 0.68))
    shell(ACCENT, (-23, 0.68), (-23, 0.89))


def arch(s):
    """Raise a pointed arch between two broad pillars on a common rubber base."""
    block(s, SOLE, (0, 44, 26, 31), (4, 44, 29, 34), (8, 44, 28, 33))
    for sign in (-1, 1):
        arch = [(7, 17, 33), (17, 17, 31), (30, 16, 29), (40, 13, 30),
                (49, 8, 32), (57, -1, 34), (65, -3, 35)]
        block(s, MAIN, *((y, 44 + sign * (a + b) / 2, 26, (b - a) / 2) for y, a, b in arch))
    block(s, SHADE, (57, 44, 26, 32), (61, 44, 31, 35), (s.heel + 1, 44, 32, 35))
    path = [(8, 23), (17, 23), (30, 22), (40, 20), (49, 15), (57, 6), (60, 0)]
    for side in (-1, 1):
        outline = path + [(y, -z) for y, z in path[-2::-1]]
        s.tube(METAL, [(1 + side * 26 * s.width, y, 44 + z) for y, z in outline], 1.6, 5)

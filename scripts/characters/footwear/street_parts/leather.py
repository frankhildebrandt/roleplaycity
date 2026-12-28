"""Moccasin aprons, rawhide deck lacing and a slotted penny saddle."""

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, MAIN, SHADE, SOLE, THREAD

from .trim import arch, binding, flank, instep, lace, patch, stud


def apron(s, role, cord, radius):
    """Shape the raised plug and return the path of its U-shaped seam."""
    shape = [(0, 29), (0.18, 35), (0.36, 39), (0.54, 41), (0.70, 39),
             (0.82, 35), (0.91, 28), (0.97, 17), (1, 4)]
    rows = []
    for t, angle in shape:
        z = s.throat + 2 + t * (s.length - 21 - s.throat)
        rows.append([arch(s, z, a, 2.5) for a in np.linspace(-angle, angle, 9)])
    patch(s, role, rows, [0, -4, 0])
    seam = np.array([row[0] for row in rows] + [row[-1] for row in reversed(rows)])
    s.tube(cord, seam, radius, sides=5)
    return seam


def overcast(s, seam):
    """Pass each short stitch across the rolled edge and back into the hide."""
    for point, (dx, _, dz) in zip(seam, np.gradient(seam, axis=0)):
        delta = np.array([-dz, 0, dx]) * (6 / np.hypot(dx, dz))
        ends = [(x, s.top(z, x) + 0.5, z) for x, _, z in (point - delta, point + delta)]
        s.tube(THREAD, [ends[0], point + [0, 3.5, 0], ends[1]], 1.65, sides=4)


def moccasin(s):
    s.sole(height=8, width=1.02, toe=-3, role=SOLE, rim=GUM)
    s.upper(collar=90, throat=124, toe=35)
    binding(s, ACCENT)
    overcast(s, apron(s, SHADE, ACCENT, 2.7))
    for i in range(-3, 4):
        x = i * 7
        end = 178 - 3 * abs(i)
        rows = [[instep(s, z, x * scale + dx, h) for dx in (-2.9, 2.9)]
                for z, h, scale in ((140, 4, 1), (155, 6, 1.04), (end, 7, 1.2))]
        patch(s, MAIN, rows, [0, -3, 0])
    for z in (138, 146):
        s.tube(ACCENT, [instep(s, z, x, 8 - 0.008 * x * x) for x in range(-30, 31, 10)], 3, sides=5)
    for sign in (-1, 1):
        for z in (25, 45, 65):
            s.tube(SOLE, [flank(s, sign, z, y, 1) for y in (8, 14, 21)], 3.3, sides=5)


def deck_rope(s):
    """Feed a single leather cord through six brass eyelets around the heel."""
    half = []
    for sign in (-1, 1):
        half.append([flank(s, sign, z, 72, 2) for z in (117, 98, 76, 52, 33, 20, 12, 8)])
        for z in (33, 76, 117):
            ring = [flank(s, sign, z + 6 * np.sin(a), 72 + 6 * np.cos(a), 3)
                    for a in np.arange(8) * (np.pi / 4)]
            s.loft(GOLD, [np.array(ring) - [4 * sign, 0, 0], ring])
    s.tube(GUM, [*half[0], (0, 72, 5), *reversed(half[1])], 2.7, sides=5)


def boat(s):
    s.sole(height=13, width=1.01, role=LIGHT)
    s.upper(collar=91, throat=126, toe=37)
    binding(s, SHADE, 4)
    apron(s, MAIN, THREAD, 2)
    deck_rope(s)
    lace(s, [(138, 23), (156, 21), (174, 18)], GUM, 2.4, GOLD, rise=4, lift=2)
    s.tube(ACCENT, [instep(s, z, 0, 10) for z in (134, 142)], 5.2)
    for sign in (-1, 1):
        loop = [(0, 137, 9), (15, 131, 11), (25, 130, 12), (30, 134, 13),
                (32, 140, 13), (29, 145, 12), (21, 146, 11), (0, 137, 10)]
        s.tube(ACCENT, [instep(s, z, sign * x, h) for x, z, h in loop], 2.4, sides=5)
        tail = [(0, 138, 11), (14, 147, 13), (26, 160, 9), (30, 170, 5)]
        cord = [instep(s, z, sign * x, h) for x, z, h in tail]
        s.tube(ACCENT, cord, 2.4, sides=5)
        s.tube(GOLD, [cord[-1], instep(s, 176, sign * 31, 4)], 2.6, sides=5)
        path = [flank(s, sign, z, y, 3) for z, y in ((117, 72), (123, 75), (130, 82))]
        s.tube(GUM, [*path, instep(s, 138, sign * 23, 4)], 2.5, sides=5)


def penny(s):
    s.sole(height=10, heel=15, width=0.99, toe=7, style="block", rim=SHADE)
    s.upper(collar=103, throat=126, toe=37)
    binding(s, SHADE, 2.5)
    apron(s, MAIN, SHADE, 2.8)
    stud(s, GOLD, 158, 0, 9, 4)
    for side in (-1, 1):
        rings = []
        for a in (-84, -67, -50, -34, -22, -13, -7, 0, 7, 13, 22, 34, 50, 67, 84):
            gap = np.interp(abs(a), [0, 7, 13, 22], [6, 4, 5, 0])
            edge = 14 + abs(a) * 0.10
            rings.append([arch(s, 158 + side * d, a, h) for d, h in
                          ((gap, -1), (gap, 6.5), (edge, 6.5), (edge, -1))])
        s.loft(ACCENT, rings)
        edge = [arch(s, 158 + side * (11 + abs(a) * 0.10), a, 6.8) for a in range(-80, 81, 10)]
        s.tube(MAIN, edge, 1.15, sides=4)
        s.tube(SHADE, [flank(s, side, z, y, 1.5) for z, y in
                       ((22, 86), (36, 74), (62, 64), (85, 63), (110, 67), (138, 76))],
               1.6, sides=4)

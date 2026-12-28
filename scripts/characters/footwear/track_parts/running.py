"""Rocking race foam, a lugged trail shoe and a knitted ankle sleeve."""

from math import cos

import numpy as np

from footwear import ACCENT, LIGHT, LINING, MAIN, SHADE, SOLE
from footwear.street_parts.trim import instep, tongue

from .sleeve import Sleeve
from .soles import lugs, sole
from .trim import pull, tie
from .upper import Upper


def mesh(u, offset, count, angle):
    """Stagger diamond-shaped mesh openings along the first flex line."""
    for side in (-1, 1):
        for i in range(count):
            z = offset + 10 * i
            a = angle + i * 1.25
            diamond = ((-3.5, 0), (0, 3.7), (3.5, 0), (0, -3.7))
            u.s.loft(SHADE, [[u.at(z + d, a + h, side, lift) for d, h in diamond]
                             for lift in (-1.6, 0.85)])


def race(s):
    """Swell the heel into a swept rocker with a thin coloured blade along its waist."""
    sole(s, 31, 11, 1.02, 11,
         [(0, 16), (8, 11), (18, 5), (26, 0), (68, 0), (105, 7), (121, 8), (147, 3), (172, 0),
          (207, 0), (230, 1), (255, 4), (281, 13)], flare=7, belt=ACCENT)
    u = Upper(s, 111, 116, 35, back=9, scoop=16)
    u.roll(LINING, 3.5)
    tie(s, [(117, 18), (129, 18), (144, 18), (160, 17), (175, 15)], ACCENT,
        radius=1.7, eye=MAIN)
    u.panel(ACCENT, [(6, 17, 83), (16, 11, 77), (31, 23, 61), (52, 48, 72), (64, 73, 89)], 3.6)
    u.panel(SHADE, [(37, 79, 90), (64, 60, 90), (84, 39, 78), (104, 14, 53),
                    (119, 19, 41), (139, 20, 27)])
    u.seam(ACCENT, [(41, 88), (60, 86), (78, 82), (94, 73), (108, 58), (122, 52),
                    (139, 56), (156, 72), (171, 89)], 2.3, 3)
    mesh(u, 145, 8, 36)
    mesh(u, 160, 7, 49)
    mesh(u, 175, 6, 62)
    u.cap(SHADE, 260, 42, bias=-9, thread=None)


def trail(s):
    """Anchor a shock cord in the side cage and feed it through a sliding stop."""
    sole(s, 26, 10, 1.065, 6, [(0, 9), (12, 7), (79, 7), (111, 16), (144, 7), (254, 7), (276, 10)],
         flare=2, rim=SHADE)
    lugs(s, (19, 44, 69, 92, 140, 164, 188, 212, 236, 257), 18, 12)
    u = Upper(s, 112, 123, 42, scoop=8, back=8)
    u.roll(SOLE, 5)
    pull(s, 120)
    u.cap(SOLE, 245, 76, bias=-11, thread=ACCENT)
    u.panel(SOLE, [(6, 13, 89), (10, 10, 90), (13, 10, 90), (19, 13, 90), (37, 36, 90), (58, 60, 89), (79, 71, 90),
                   (102, 55, 90), (126, 64, 90), (147, 75, 90), (174, 71, 90), (196, 64, 90)])
    u.panel(ACCENT, [(42, 78, 89), (58, 58, 88), (86, 38, 63), (113, 27, 45),
                     (129, 15, 43), (140, 26, 56), (151, 16, 52), (161, 26, 45),
                     (173, 16, 38), (183, 32, 49), (192, 52, 61)], 3.4)
    u.panel(ACCENT, [(75, 58, 70), (93, 53, 78), (113, 64, 89), (136, 72, 89),
                     (158, 60, 78), (175, 35, 66), (186, 42, 49)], 3.9)
    tongue(s, LINING, [(123, 29, 7), (144, 26, 4), (162, 26, 4), (189, 20, 2)])
    for sign in (-1, 1):
        path = []
        for i, z in enumerate((129, 151, 173)):
            side = sign if i % 2 == 0 else -sign
            path.extend([instep(s, z, 22 * side, 4), instep(s, z + 4, 14 * side, 6),
                         instep(s, z + 9, 0, 9 + 1.8 * side), instep(s, z + 14, -14 * side, 6)])
        path.append(instep(s, 190, -sign * 18, 2))
        s.tube(LIGHT, path, 1.65, 5)
    p = np.array(instep(s, 137, 0, 9))
    s.tube(ACCENT, [p + [d, 0, 0] for d in (-12, 12)], 7, 9)
    s.tube(SOLE, [p + [0, d, 0] for d in (4, 9)], 4.7, 8)


def knit(s):
    """Draw the ribbed sock up the ankle and knit its diagonal bands into flex grooves."""
    sole(s, 18, 7, 1.015, -2,
         [(0, 8), (14, 0), (56, 0), (85, 6), (119, 3), (149, 0), (168, 0), (172, 5),
          (176, 0), (195, 0), (199, 5), (203, 0), (221, 0), (225, 5), (229, 0)], rubber=SHADE)
    u = Upper(s, 103, 120, 39)
    boot = Sleeve(s, [(118, 2), (133, 1), (150, 0), (166, 1)], crown=lambda a: 5 * cos(a)**2)
    boot.band(ACCENT, (138, 0), (141, 2), (162, 2), (166, 0))
    for angle in range(0, 360, 15):
        s.tube(MAIN, [boot.at(y, angle, d) for y, d in ((139, 1), (145, 2.1), (158, 2.1), (165, 1))], 1.3, 4)
    pull(s, 171, back=8)
    for i, z in enumerate((33, 51, 69, 87, 105)):
        span = np.linspace(z, z + 49, 7)
        u.panel(ACCENT if i == 2 else SHADE,
                [(d, a, a + 9) for d, a in zip(span, np.linspace(80, 11, 7))], 1.7)
    for z in (163, 174, 185, 196, 207, 218):
        s.grid(SHADE, [[u.arch(z + d + 14 * cos(a * np.pi / 130), a, lift) for a in range(-65, 66, 10)]
                       for d, lift in ((0, -0.5), (1, 1.5), (4, 1.5), (5, -0.5))])

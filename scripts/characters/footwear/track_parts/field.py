"""Reinforced approach boots, soft water shoes, sprint pins and a knitted pitch boot."""

from math import cos, radians

import numpy as np

from footwear import ACCENT, GUM, LIGHT, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.boots_parts.trim import tab
from footwear.street_parts.trim import instep, patch

from .sleeve import Sleeve
from .soles import lugs, sole, studs
from .trim import tie, vents
from .upper import Upper


def approach(s):
    """Raise a climbing rand over the forefoot and hang hooked lacing from the mid cuff."""
    sole(s, 29, 14, 1.105, 10, [(0, 10), (82, 10), (104, 19), (127, 19), (151, 10)],
         rubber=SOLE, rim=GUM, belt=SHADE)
    lugs(s, (19, 51, 82, 147, 177, 207, 237, 262), 24, 17, rake=6)
    u = Upper(s, 114, 125, 46)
    boot = Sleeve(s, [(126, 5), (141, 6), (158, 7)], crown=lambda a: 12 * cos(a))
    boot.bolster(SHADE, (126, 0), (131, 4), (142, 5), (156, 2), (158, 0))
    boot.panel(ACCENT, [(114, 131, 229), (129, 143, 217), (142, 154, 206),
                        (152, 163, 197)], columns=9, lift=6.5)
    tab(boot, 180, SOLE)
    u.panel(SHADE, [(24, 84, 89), (45, 28, 89), (64, 6, 89), (84, 0, 89), (106, 20, 89),
                    (126, 24, 89), (150, 30, 89), (175, 55, 89), (194, 80, 89)])
    u.panel(SOLE, [(6, 9, 90), (13, 5, 90), (23, 8, 90), (39, 39, 90), (61, 58, 90),
                   (82, 71, 90), (104, 72, 90), (131, 63, 90), (164, 64, 90),
                   (182, 59, 90), (199, 48, 90), (216, 39, 90)], 3.6)
    u.cap(SOLE, 224, 52, thread=None)
    lace(boot, (194, 173, 152, 135), (118, 138, 155), ACCENT, METAL)
    for z in (138, 155, 175):
        u.seam(MAIN, [(z - 24, 67), (z - 16, 51), (z - 8, 38), (z, 24)], 4, 3.5)
        for side in (-1, 1):
            hook = [u.at(z + d, a, side, h) for d, a, h in
                    ((-4, 30, 3), (-5, 24, 7), (0, 19, 8), (5, 24, 7), (4, 30, 3))]
            s.tube(METAL, hook, 2.3, 5)


def sprint(s):
    """Wrap the instep in a smooth asymmetric racing shroud on a thin spike plate."""
    sole(s, 13, 1, 0.957, 7, [(0, 5), (8, 0), (60, 0), (89, 6), (128, 9), (159, 7),
                              (220, 7), (262, 4)], rim=ACCENT, rubber=SOLE)
    studs(s, (166, 194, 219, 243), 7, 4.8, METAL)
    u = Upper(s, 88, 123, 32, scoop=13, back=10)
    u.roll(SHADE, 2.8)
    flap = [[u.arch(z, a, h) for a in np.linspace(left, right, 11)]
            for z, left, right, h in ((123, -31, 14, 5), (132, -35, 18, 7), (153, -39, 22, 6),
                                      (174, -37, 24, 5), (190, -27, 21, 3), (204, -14, 13, 1.5))]
    patch(s, ACCENT, flap, [0, -10, 0])
    s.tube(THREAD, [row[-1] for row in flap], 1.2, 5)
    u.panel(ACCENT, [(7, 16, 40), (15, 20, 61), (32, 13, 65), (55, 15, 43), (81, 5, 25), (104, 0, 8)])
    u.panel(SHADE, [(58, 83, 89), (84, 51, 89), (106, 28, 70), (126, 17, 47),
                    (146, 26, 48), (177, 47, 74), (207, 70, 87), (225, 85, 90)])
    vents(s, 213, rows=2, count=5, radius=1.8)


def football(s):
    """Run the lace off-centre to leave a ribbed medial striking face above the studs."""
    sole(s, 18, 4, 0.977, 3, [(0, 12), (67, 12), (101, 16), (123, 14), (150, 12)],
         rim=SOLE, rubber=ACCENT)
    studs(s, (27, 63, 151, 184, 216, 245), 12, 8, ACCENT)
    u = Upper(s, 103, 120, 35)
    boot = Sleeve(s, [(118, 1), (132, 0), (148, 0)], crown=lambda a: 7 * cos(a)**2)
    boot.band(SHADE, (117, 0), (121, 2), (141, 2), (146, 0))
    boot.band(ACCENT, (137, 2.1), (142, 2.6), (147, 1), (148, 0))
    tie(s, [(128, 17), (141, 17), (154, 16), (167, 14), (180, 13)], LIGHT, offset=8, eye=MAIN)
    u.panel(ACCENT, [(7, 29, 90), (18, 4, 90), (29, 17, 90), (45, 57, 90), (89, 80, 90),
                     (114, 67, 90), (132, 51, 88), (160, 40, 78), (188, 39, 50)])
    for z in range(160, 235, 13):
        row = np.linspace(-75, min(45, z - 180), 12)
        bands = [[u.arch(z + d + 13 * cos(radians(a)), a, lift) for a in row]
                 for d, lift in ((0, -0.5), (2, 1.9), (5, 1.9), (7, -0.5))]
        s.grid(SHADE, bands)


def water(s):
    """Comb a soft rubber toe guard into the neoprene and vent both sides for drainage."""
    s.sole(height=9, width=1.065, toe=-3, role=SOLE, rim=SOLE)
    u = Upper(s, 87, 124, 32, scoop=11, back=7)
    u.roll(ACCENT, 4)
    angles = np.arange(-90, 91, 2)
    fingers = 0.5 + 0.5 * np.cos(angles * np.pi / 13)
    start = 236 - 42 * (angles / 90)**2 - 15 * fingers * np.clip((69 - abs(angles)) / 18, 0, 1)
    u.guard(SOLE, angles, start)
    u.panel(SHADE, [(7, 49, 90), (18, 9, 90), (43, 41, 90), (73, 62, 90),
                    (110, 67, 90), (132, 55, 90), (164, 51, 90), (186, 72, 90)])
    for z in (21, 40, 59, 78, 97, 116, 135, 154, 173):
        u.seam(SOLE, [(z, 84), (z + 4, 78), (z + 10, 72)], 2.3, 2.7)
    for side in (-1, 1):
        path = [u.at(z, a, side, 2) for z, a in
                ((14, 33), (28, 48), (52, 54), (79, 45), (103, 21), (119, 17), (128, 8))]
        s.tube(ACCENT, [*path, instep(s, 132, 0, 4)], 2.4, 6)
    lock = np.array(instep(s, 132, 0, 6))
    s.tube(SOLE, [lock + [x, 0, 0] for x in (-9, 9)], 5.5, 8)
    s.tube(ACCENT, [instep(s, z, x, h) for z, x, h in
                    ((133, -4, 4), (147, -9, 6), (161, -5, 6), (165, 0, 5), (161, 5, 6),
                     (147, 9, 6), (133, 4, 4))], 2.1, 5)

"""A fold-over indoor tongue, a low tennis cup and a high padded basketball boot."""

from math import cos

import numpy as np

from footwear import ACCENT, GUM, LIGHT, MAIN, METAL, SHADE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.street_parts.trim import instep, patch
from footwear.summer_parts.platforms import inlay

from .sleeve import Sleeve
from .soles import sole
from .trim import tie, vents
from .upper import Upper


def indoor(s):
    """Fold a leather tongue over the knot and return the suede T-panel to a gum sole."""
    s.sole(height=14, heel=4, width=0.985, style="wedge", role=GUM, rim=GUM)
    u = Upper(s, 94, 116, 35, scoop=13, back=5)
    u.roll(LIGHT, 3.2)
    u.cap(SHADE, 224, 52)
    bib = [[instep(s, z, t * w, h) for t in np.linspace(-1, 1, 7)]
           for z, w, h in ((185, 13, 1.8), (201, 15, 2), (214, 21, 2.4), (222, 29, 3.3), (229, 30, 3.2))]
    patch(s, SHADE, bib, [0, -4, 0])
    tie(s, [(126, 20), (139, 20), (152, 19), (165, 18), (178, 17), (191, 16)], LIGHT,
        radius=1.9, eye=SHADE, lining=MAIN)
    fold = [(115, 21, 0), (111, 21, 9), (114, 23, 16), (124, 26, 18), (137, 27, 16), (143, 23, 15)]
    rows = [[(x, s.top(max(z, 116), x) + lift, z) for x in np.linspace(-w, w, 9)] for z, w, lift in fold]
    patch(s, ACCENT, rows, [0, -3.2, 0])
    s.tube(THREAD, rows[-1], 1.2, 5)
    u.panel(ACCENT, [(7, 9, 52), (13, 0, 60), (26, 0, 46), (45, 0, 29), (64, 0, 18), (79, 0, 5)])
    u.panel(LIGHT, [(56, 68, 86), (76, 46, 81), (91, 28, 62), (108, 12, 42), (119, 20, 33)])
    u.seam(THREAD, [(68, 87), (81, 81), (97, 63), (110, 50), (121, 42)], lift=0.4)
    for side in (-1, 1):
        inlay(s, side, SHADE, (10, 25, 50, 80, 105, 135, 165, 190, 213, 230, 249),
              lambda z, t: s.bed(z) - 4 + t)


def tennis(s):
    """Seat a low perforated upper in a cup with a broad lateral braking flange."""
    s.sole(height=20, heel=4, width=1.035, toe=4, style="wedge", role=GUM)
    u = Upper(s, 98, 122, 42, back=7, scoop=10)
    u.roll(ACCENT, 4)
    tie(s, [(128, 21), (141, 21), (155, 19), (169, 18), (183, 16)], MAIN,
        radius=2.7, crossed=False, lining=LIGHT, eye=METAL)
    vents(s, 202, rows=4, count=6, radius=2.35)
    u.panel(ACCENT, [(6, 8, 63), (13, 0, 64), (25, 11, 58), (45, 28, 53), (64, 46, 58),
                     (84, 51, 70), (104, 49, 80), (124, 54, 87), (151, 77, 90)])
    u.seam(SHADE, [(18, 74), (41, 65), (62, 70), (81, 81), (91, 89)], 1.4, 0.6)
    u.panel(LIGHT, [(152, 82, 90), (175, 72, 90), (195, 59, 90), (217, 51, 90),
                    (236, 48, 90), (251, 44, 90), (261, 45, 90)], 2.6)
    walls = []
    for z, flare in ((105, 0), (132, 4), (156, 8), (174, 9), (196, 8), (212, 4), (226, 0)):
        walls.append([(s.edge(z) + x, y, z) for x, y in
                      ((-6, 2), (flare - 2, 2), (flare, 6), (flare * 0.6, 12), (-3, 21), (-8, 18))])
    s.loft(ACCENT, walls)


def basketball(s):
    """Cushion the high ankle with two bolsters and run the laces up a padded front."""
    sole(s, 26, 9, 1.095, 8, [(0, 8), (14, 0), (71, 0), (107, 6), (145, 0)], flare=3, rubber=ACCENT)
    u = Upper(s, 112, 121, 46)
    boot = Sleeve(s, [(126, 6), (143, 8), (163, 8), (177, 6)], crown=lambda a: 10 * cos(a) + 6 * cos(a)**4)
    boot.bolster(SHADE, (123, 0), (127, 5), (136, 6), (143, 0))
    boot.bolster(ACCENT, (143, 0), (149, 6), (162, 7), (171, 4), (177, 0))
    for side in (-1, 1):
        boot.panel(MAIN, [(112, 29 * side, 52 * side), (128, 29 * side, 51 * side),
                          (148, 29 * side, 47 * side), (173, 29 * side, 43 * side)], lift=3)
    lace(boot, (193, 176, 159, 142, 131), (119, 139, 158, 174), LIGHT, METAL)
    u.panel(ACCENT, [(7, 22, 89), (17, 4, 89), (35, 4, 87), (59, 19, 84), (80, 48, 87), (111, 79, 90)], 3.5)
    u.panel(SHADE, [(66, 83, 90), (90, 43, 90), (107, 9, 90), (122, 20, 81),
                    (141, 23, 62), (155, 38, 51)])
    u.panel(LIGHT, [(77, 12, 21), (83, 13, 37), (96, 38, 63), (110, 55, 76),
                    (125, 64, 86), (143, 75, 89), (160, 87, 90)], 4.9)
    u.cap(ACCENT, 250, 81, bias=-6)
    vents(s, 207, rows=3)

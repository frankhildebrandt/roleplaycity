"""Mended canvas and a padded mid-top with a zipped ankle pocket."""

from math import cos

import numpy as np

from footwear import ACCENT, GUM, LIGHT, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.boots_parts.trim import tab
from footwear.street_parts.trim import patch
from footwear.track_parts.sleeve import Sleeve
from footwear.track_parts.soles import sole
from footwear.track_parts.trim import tie, vents
from footwear.track_parts.upper import Upper


def mended(s):
    """Piece together leftover canvas with a slanted toe patch and visible darning stitches."""
    sole(s, 15, 0, 1.015, 1, [(0, 3.5), (5, 0)], rubber=GUM, belt=SHADE)
    u = Upper(s, 89, 121, 37, scoop=13, back=6)
    u.roll(ACCENT, 3.2)
    u.panel(SHADE, [(5, 4, 88), (14, 2, 88), (44, 9, 88), (58, 62, 88)])
    u.panel(ACCENT, [(47, 21, 29), (64, 18, 83), (107, 9, 69), (118, 45, 63)], lift=3)
    u.panel(GUM, [(88, 63, 89), (96, 43, 89), (142, 53, 89), (151, 60, 67)], lift=4)
    u.panel(SHADE, [(104, 0, 6), (119, 8, 24), (139, 14, 32), (178, 15, 34), (195, 21, 26)])
    tie(s, [(128, 18), (145, 19), (162, 18), (179, 17)], THREAD, eye=METAL, lining=MAIN)
    for z in range(63, 107, 10):
        u.seam(THREAD, [(z, 10), (z + 2, 24)], 1.35, 3.6)
    for z in range(98, 144, 10):
        u.seam(LIGHT, [(z, 76), (z + 6, 78)], 1.25, 4.5)
    u.cap(SHADE, 242, 18, bias=10, thread=None)
    patch(s, ACCENT, [[u.arch(z + a*0.19, a, 3) for a in range(-19, 52, 7)]
                      for z in (190, 202, 215, 228)], [0, -5, 0])
    for a in range(-14, 49, 10):
        for z in (191, 224):
            s.tube(THREAD, [u.arch(z + d + a*0.19, a + 0.3*d, h) for d, h in
                            ((-6, 1), (-3, 4), (5, 4), (8, 1))], 1.45, 5)


def pocket(s, shaft):
    """Puff the pocket out at the centre, then fit a toothed zip and open pull ring."""
    rows = [(118, 71, 108), (126, 53, 128), (148, 50, 130), (159, 56, 125), (164, 64, 112)]
    shaft.panel(SHADE, rows, columns=9, lift=7)
    for angle in range(64, 119, 6):
        y = 151 - (angle - 64) * 0.15
        s.tube(LIGHT, [shaft.at(y + d, angle, 7.4) for d in (-2.4, 2.4)], 1.4, 5)
    loop = [(67, 151), (60, 147), (62, 133), (72, 131), (75, 135), (73, 147), (67, 151)]
    s.tube(METAL, [shaft.at(y, a, 9.5) for a, y in loop], 1.9)


def court(s):
    """Set a ripstop pocket into the outside bolster of a broad, waisted cupsole."""
    sole(s, 25, 6, 1.085, 5, [(0, 6), (10, 0), (78, 0), (100, 8), (134, 8), (151, 0)],
         flare=4, rubber=SOLE, rim=LIGHT, belt=ACCENT)
    u = Upper(s, 112, 121, 46)
    shaft = Sleeve(s, [(127, 6), (148, 10), (165, 11), (179, 7)], lambda a: 12 * cos(a))
    shaft.bolster(ACCENT, (137, 0), (151, 4), (166, 5), (177, 2), (179, 0))
    tab(shaft, 180, SHADE)
    pocket(s, shaft)
    u.panel(ACCENT, [(5, 12, 86), (18, 4, 90), (50, 26, 90), (71, 68, 89), (93, 82, 89)])
    u.panel(SHADE, [(75, 6, 20), (94, 8, 69), (113, 12, 88), (140, 19, 89),
                    (153, 23, 64), (172, 22, 38), (201, 28, 38)])
    u.seam(ACCENT, [(85, 18), (106, 49), (122, 76), (134, 81), (149, 54), (171, 33)], 3.3, 3.5)
    u.cap(ACCENT, 237, 61, bias=-6)
    vents(s, 204, rows=3, count=4, radius=2.2)
    lace(shaft, (187, 165, 144), (119, 140, 161, 181), LIGHT, METAL)

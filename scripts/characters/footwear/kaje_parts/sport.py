"""A lace-up split between a light boxing shoe and a gusseted trekking boot."""

from math import cos

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.boots_parts.trim import tab
from footwear.track_parts.sleeve import Sleeve
from footwear.track_parts.soles import lugs, sole
from footwear.track_parts.upper import Upper


def ring(s):
    """Run the laces up a thin shin and taper two curved strips into the heel."""
    sole(s, 9, 2, 0.985, 0, [(0, 4), (6, 0), (76, 0), (113, 4), (147, 0)], rubber=GUM, rim=LIGHT)
    u = Upper(s, 97, 122, 38)
    shaft = Sleeve(s, [(112, 3), (132, 4), (159, 4), (187, 4), (212, 4),
                       (241, 5), (270, 5), (286, 6), (302, 7)], lambda a: 12 * cos(a))
    u.cap(MAIN, 226, 37, thread=THREAD)
    u.panel(ACCENT, [(5, 6, 74), (13, 0, 68), (33, 13, 56), (67, 45, 50)])
    u.panel(ACCENT, [(64, 82, 89), (96, 59, 81), (128, 27, 45), (155, 22, 27)])
    u.seam(THREAD, [(19, 77), (42, 68), (68, 61), (98, 36)])
    crest = [(97, 112, 152), (112, 94, 138), (132, 84, 121), (159, 75, 106),
             (187, 74, 97), (212, 82, 99), (241, 104, 119), (270, 130, 139), (286, 142, 148)]
    for sign in (-1, 1):
        shaft.panel(ACCENT, [(y, sign * a, sign * b) for y, a, b in crest], lift=2.2)
        s.tube(LIGHT, [shaft.at(y, sign * (a - 7), 2) for y, a, _ in crest], 2.2, 5)
    shaft.panel(SHADE, [(y, 170, 190) for y in shaft.levels], columns=3)
    shaft.band(ACCENT, (279, 0), (282, 2.5), (298, 2.5), (302, 0))
    shaft.band(LIGHT, (286, 3), (291, 3))
    lace(shaft, [192, 173, 155, 139, 123], [114, 134, 154, 174, 195, 216, 238, 260, 282], LIGHT)


def hooks(shaft):
    """Pin four bent brass hooks beside the raised tongue on each quarter."""
    s = shaft.shoe
    for side in (-1, 1):
        for y in (134, 154, 174, 194):
            def at(angle, rise, lift):
                return shaft.at(y + rise, side * angle, lift)

            anchor = [at(a, dy, 3.2) for a, dy in ((54, -5), (43, -5), (37, -2), (37, 2), (43, 5), (54, 5))]
            s.tube(GOLD, anchor, 2.3, 5)
            s.tube(METAL, [at(55, 0, d) for d in (0, 5)], 4.5, 8)


def alpine(s):
    """Wrap the hiking boot in a raised rand and split the collar at the Achilles."""
    sole(s, 26, 13, 1.075, 7, [(0, 10), (78, 10), (99, 22), (117, 22), (139, 10)],
         flare=2.6, rim=GUM, belt=SHADE)
    lugs(s, (15, 36, 57, 76, 142, 164, 186, 208, 230, 252), 15, 12, rake=6)
    u = Upper(s, 118, 122, 49)
    shaft = Sleeve(s, [(134, 6), (154, 8), (173, 9), (193, 13), (204, 14), (218, 10)],
                   lambda a: 12 * cos(a) - 6 * cos(2 * a))
    u.cap(SOLE, 245, 60, thread=None)
    u.panel(SOLE, [(3, 44, 89), (13, 58, 89), (57, 69, 89), (116, 77, 89), (173, 67, 89), (206, 54, 89)])
    u.panel(SHADE, [(4, 17, 47), (13, 2, 55), (47, 21, 61), (72, 39, 62), (94, 58, 61)])
    u.seam(THREAD, [(4, 23), (13, 9), (47, 28), (72, 46), (89, 58)])
    u.seam(THREAD, [(74, 5), (102, 22), (122, 33), (163, 37), (188, 31), (208, 12), (211, 0)])
    shaft.bolster(LINING, (168, 0), (184, 5), (192, 4), (195, 6), (211, 6), (218, 0))
    shaft.panel(SHADE, [(y, 161, 199) for y in shaft.levels[:4]], lift=2)
    tab(shaft, 180, ACCENT)
    lace(shaft, [194, 175, 154, 135, 122], [134, 154, 174, 194, 211], ACCENT, GOLD)
    hooks(shaft)

"""Ulenruh. Pebbles for driving, soft crepe, wool felt and a cupped foam slide."""

from math import cos

import numpy as np

from footwear import ACCENT, GOLD, GUM, LINING, MAIN, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.breeze_parts.bands import instep, padded
from footwear.salon_parts.openings import leather, vamp
from footwear.summer_parts.dress import binding
from footwear.summer_parts.uppers import bind, quarters
from footwear.track_parts.sleeve import Sleeve
from footwear.track_parts.soles import sole, spring

from .upper import Upper


def driver(s):
    """Wrap the heel in rubber pebbles and raise a cord along the hand-sewn apron."""
    sole(s, 9, 0, 1.015, 5, [(0, 5), (101, 5), (136, 5)], rubber=SHADE, rim=MAIN)
    for z in (14, 39, 64, 141, 164, 187, 210, 233, 254):
        for x in (-22, 0, 22):
            p = np.array([x, spring(s, z), z])
            s.tube(SOLE, [p, p + [0, 6, 0]], 7.5, 6)
    front = vamp(s, lambda t: 128 + 36 * abs(t)**2, 0.72)
    binding(s, front, [(0, 63), (36, 55), (73, 38), (104, 35), (151, 34)], SHADE, 2.4)
    for y in (22, 40, 58):
        for x in (-16, 0, 16):
            s.tube(SOLE, [(x, y, -2 + (x/9)**2), (x, y, 13)], 6, 7)
    for side in (-1, 1):
        run = [(0.23, 137), (0.34, 148), (0.47, 168), (0.52, 198), (0.52, 218),
               (0.47, 232), (0.36, 244), (0.21, 250), (0, 253)]
        s.tube(ACCENT, [leather(s, t * side, z, 0.72) for t, z in run], 2.7, 5)


def desert(s):
    """Set two high pairs of eyes between a soft suede quarter and an unlined tongue."""
    sole(s, 16, 12, 1.016, 10, [(0, 3), (6, 0), (89, 0), (113, 6), (145, 0)], rubber=GUM, rim=GUM)
    u = Upper(s, 107, 124, 44)
    shaft = Sleeve(s, [(126, 4), (147, 6), (163, 7)], lambda a: 10 * cos(a) + 3 * cos(2 * a))
    u.panel(SHADE, [(67, 83, 89), (91, 48, 89), (106, 19, 84), (124, 11, 76),
                    (144, 15, 54), (151, 24, 39)])
    u.seam(THREAD, [(70, 87), (95, 78), (120, 63), (136, 46), (144, 30)], 1.1, 2.4)
    lace(shaft, [], [110, 142], ACCENT, LINING)
    shaft.band(ACCENT, (156, 0), (160, 1.8), (163, 1))


def felt(s):
    """Let the felt fall to a shallow open back and bind the mouth with a broad roll."""
    s.sole(height=21, heel=7, width=1.095, toe=10, style="wedge", role=SOLE, rim=GUM)
    front = vamp(s, lambda t: 128 - 55 * abs(t)**2.4, 0.62)
    rear = quarters(s, front, [(0, 11), (24, 7), (40, 6), (63, 12)], role=SHADE)
    edge = np.vstack((rear, front[-5:2:-1]))
    bind(s, edge, ACCENT, 4.9)
    s.tube(THREAD, front[3:-3] + [0, 1, 7], 1.7, 5)
    tab = front[6]
    s.tube(GOLD, [tab + [0, -3, 10], tab + [0, 1, 13]], 5, 8)


def slide(s):
    """Scoop the heel into a foam cup and emboss a meandering rib across the saddle."""
    sole(s, 33, 4, 1.125, 9, [(0, 9), (15, 0), (90, 0), (111, 6), (146, 0)],
         rubber=SHADE, rim=MAIN, flare=4)
    stations = (116, 95, 70, 43, 21, 10, 4)
    cup = [(s.edge(z, 1), z) for z in stations] + [(0, 1)] + [(s.edge(z, -1), z) for z in reversed(stations)]
    walls = []
    for scale, up in ((0.95, -2), (0.98, 7), (0.92, 12), (0.82, 11), (0.73, -1)):
        walls.append([(x * scale, s.bed(z) + up * (1 - z/116) - z/90, z + (1 - scale)*22) for x, z in cup])
    s.grid(MAIN, walls)

    def saddle(t, d, h):
        z = 169 + d * (0.85 + 0.34 * t*t) - 13 * t*t
        return instep(s, t, z, 0.5 + h)

    run = np.linspace(-1, 1, 21)
    padded(s, MAIN, saddle, run, 84, 9, 7)
    crest = [(-0.88, 14), (-0.77, -2), (-0.65, -12), (-0.55, -12), (-0.48, -4),
             (-0.41, 12), (-0.30, 22), (-0.18, 19), (-0.07, 3), (0.03, -14),
             (0.15, -21), (0.26, -16), (0.35, -1), (0.42, 16), (0.52, 23),
             (0.65, 20), (0.74, 9), (0.83, -7), (0.89, -13)]
    s.tube(ACCENT, [saddle(t, d, 9) for t, d in crest], 5.2, 6)

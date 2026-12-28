"""Knee-length lacing, a bias-cut wedge and a flared platform."""

from math import cos, sin

from footwear import ACCENT, GOLD, GUM, LINING, MAIN, METAL, SHADE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.boots_parts.trim import quarter, toe_arc
from footwear.summer_parts.platforms import inlay

from .shaft import TallShaft
from .trim import heel, piping


def lace_up(s):
    """Lace a full-height front opening over a narrow, waisted walking heel."""
    s.sole(height=10, heel=48, width=0.98, toe=21, style="custom", rim=GUM)
    heel(s, [(0, 20, 20, 39), (5, 21, 21, 39), (12, 19, 20, 39), (23, 16, 18, 38),
             (33, 17, 20, 38), (40, 20, 24, 40), (46, 26, 30, 42), (49, 30, 35, 44)])
    s.upper(collar=129, throat=122, toe=39)
    boot = TallShaft(s, [(145, 3), (166, 4), (186, 4), (211, 5), (237, 6), (266, 6),
                         (296, 8), (327, 10), (361, 12), (395, 12), (428, 11), (456, 11)],
                     crown=lambda a: 12 * cos(a) + 10 * cos(a) ** 4)
    boot.band(LINING, (442, 0), (445, 3), (452, 3), (456, 0))
    for side in (-1, 1):
        boot.panel(SHADE, [(y, side * 31, side * 52) for y in boot.levels], 4, 1.8)
        s.tube(THREAD, [boot.at(y, side * 51, 2.4) for y in boot.levels], 1.25, 5)
    lace(boot, (179, 162, 145), (130, 156, 182, 208, 233, 258, 283, 308, 333, 358, 383, 408, 433),
         ACCENT, GOLD)
    quarter(s, SHADE, [(5, 0, 20), (9, 0, 30), (13, 0, 37), (21, 0, 43), (34, 0, 47),
                       (46, 0, 48), (60, 0, 47), (73, 0, 43), (99, 0, 26), (125, 0, 3)])
    s.tube(ACCENT, toe_arc(s, 210, 1.7, sweep=28), 2.3)


def bias(s):
    """Sweep a zipper across the shin to the high corner of a diagonal wrap."""
    s.sole(height=12, heel=57, width=0.97, toe=32, style="wedge", rim=SHADE)
    s.upper(collar=139, throat=122, toe=37)
    boot = TallShaft(s, [(153, 4), (175, 4), (202, 5), (232, 6), (267, 7), (303, 9),
                         (328, 11), (355, 13), (379, 14), (396, 15)],
                     crown=lambda a: 51 * sin(a) - 22 * cos(a))
    wrap = [(139, 6, 54), (153, 8, 56), (175, 10, 58), (202, 16, 63), (232, 27, 73),
            (267, 42, 87), (303, 59, 103), (328, 70, 114), (355, 78, 124), (379, 84, 132), (396, 86, 136)]
    boot.panel(ACCENT, wrap, 7, 2.5)
    piping(boot, SHADE, 394, 2.5, 2.5)
    s.tube(GOLD, [boot.at(y, a, 3.5) for y, a, _ in wrap], 2.1, 5)
    s.tube(GOLD, [boot.at(383, 84, d) for d in (1, 8)], 4.8, 8)
    path = [(383, 84), (378, 81), (365, 76), (362, 78), (365, 81), (378, 85), (383, 84)]
    s.tube(GOLD, [boot.at(y, a, 8) for y, a in path], 1.6)
    run = (5, 10, 25, 43, 61, 80, 105, 127, 150, 169, 190)
    for side in (-1, 1):
        inlay(s, side, ACCENT, run, lambda z, t: 6 + (s.bed(z) - 6) * (0.32 + t * min(0.12, (z - 4) / 160)))


def platform(s):
    """Carry the bell of the heel into the swooping seams of a stretch boot."""
    s.sole(height=34, heel=62, width=1.04, toe=9, style="custom", rim=ACCENT)
    heel(s, [(0, 33, 35, 43), (6, 34, 36, 43), (11, 33, 34, 43), (22, 27, 29, 42),
             (36, 23, 26, 40), (48, 24, 28, 40), (58, 28, 33, 43), (63, 31, 36, 44)], MAIN)
    s.upper(collar=136, throat=121, toe=44)
    boot = TallShaft(s, [(153, 2), (170, 3), (192, 4), (215, 5), (239, 7), (272, 7), (307, 9),
                         (343, 12), (382, 12), (412, 11), (438, 11)], crown=lambda a: 6 * cos(2 * a))
    boot.band(ACCENT, (416, 0), (419, 3), (434, 3), (438, 0))
    wave = [(136, 129, 131), (153, 98, 120), (170, 83, 106), (192, 64, 92), (215, 49, 82),
            (239, 39, 78), (272, 36, 84), (307, 42, 102), (343, 55, 127), (363, 66, 136),
            (382, 79, 143), (397, 90, 148), (412, 101, 151), (419, 106, 151)]
    for side in (-1, 1):
        boot.panel(ACCENT, [(y, side * a, side * b) for y, a, b in wave], 9, 2.8)
        s.tube(SHADE, [boot.at(y, side * a, 3.3) for y, a, _ in wave], 1.8, 5)
    s.tube(METAL, toe_arc(s, 181, 1.8, sweep=15), 1.7, 5)

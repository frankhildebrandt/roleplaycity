"""Pattern book of the negligees 196–220: short shapes, robes, kimonos and show pieces."""

import numpy as np

from corvane import negligees_details as trim
from corvane.negligees_bodice import (bare, bound, cups, fitted, heart, high, inset, line, princess, scoop,
                                      single, straight, strap, vee, window)
from corvane.negligees_book import (ALINE, COLUMN, FULL, PENCIL, SLIP, TRAPEZE, TRUMPET, front_panel, scalloped,
                                    tilted)
from corvane.negligees_gown import Gown
from underwear.panels import BAND, CLOTH, LACE, STITCH

LAP = ((0.42, 0, -0.42),)
TOGA, BROAD = single(1, 60, 104, 0.8)
FLARED, RUFFLED = single(-1, 90, 35, 0.7)


def kerchief(points, rise):
    """Let the corners of square cloths fall around the hem."""
    return lambda angle: rise * abs(np.sin(points * angle / 2))**0.8


def petals(rise, width=0.75):
    """Curve the front edges of a wrapped skirt upwards."""
    return lambda angle: rise * np.exp(-((np.angle(np.exp(1j * angle)) - 0.2) / width)**2)


def tails(rise):
    """Cut the side seams high, as on a shirt."""
    return lambda angle: rise * np.sin(angle)**6


SHORT = {
    196: Gown(scoop(90, 84, 30), scoop(90, 150, 30), strap(90, 18), hem=0.68, folds=15, ripple=0.013, start=0,
              flare=((0, 0), (0.7, 0.03), (1.35, 0.085), (1.8, 0.07), (2, 0.0)), belt=((26, BAND),), border=((20, BAND),),
              trims=(trim.bow(-0.5, 322, 2.3),)),
    197: Gown(high(16), high(16), fitted(0.40), seam=176, hem=0.70, flare=TRAPEZE, folds=6, ripple=0.007,
              trims=(trim.collar(44), trim.puff(0.18, 0.66, 26, fold=4, count=8), trim.buttons(0, 34, 72, 110, 148),
                     trim.pocket(78, 440, 78, 84))),
    198: Gown(heart(92, 84), straight(122), strap(92, 9), hem=0.80, flare=ALINE, folds=10, ripple=0.008,
              sewn=(princess(86, 60, BAND, 4), princess(126, 100, BAND, 4)),
              trims=(trim.lacing(118, 288, 22, 7),
                     *(trim.flounce(306 + 9 * i, 118 + 24 * i, flare=0.86 - 0.2 * i, fold=9, count=24, lift=0.003,
                                    border=((0.1, LACE),)) for i in range(3)))),
    199: Gown(vee(96, 132), vee(96, 210), strap(96, 12), hem=0.36, flare=ALINE, folds=10, ripple=0.014, start=0.8,
              edge=kerchief(5, 0.17), sewn=(bound(8, STITCH),), trims=(trim.girdle(306, 9), trim.bow(1.2, 308, 1.3, tails=260))),
    200: Gown(scoop(96, 88, 62), vee(96, 236), strap(96, 14), seam=392, hem=0.52, flare=PENCIL, folds=5, ripple=0.003, ease=12,
              belt=((14, STITCH),), trims=tuple(trim.fringe(down, 165, count=84) for down in (415, 560, 705))),
}

ROBES = {
    201: Gown(vee(64, 150), high(8), fitted(0.42), hem=0.05, flare=COLUMN, folds=5, ripple=0.004, slits=LAP, ease=6,
              sewn=(bound(36, raised=2),), trims=(trim.crossover(150, 262, 34), trim.obi(300, 104),
                     trim.sleeve(0.32, 1.86, ((0.32, 3), (0.9, 14), (1.86, 17)), hang=12, back=125, flat=1,
                                 border=((26, BAND),)))),
    202: Gown(vee(66, 126), high(8), fitted(0.42), hem=0.50, flare=PENCIL, folds=4, ripple=0.003, slits=LAP, ease=7,
              border=((44, BAND),), sewn=(bound(22, STITCH, raised=2),),
              trims=(trim.crossover(126, 300, 20, role=STITCH), trim.sash(318, 24, angle=1.1, tails=240),
                     trim.sleeve(0.32, 1.12, ((0.32, 3), (0.7, 16), (1.12, 21)), hang=8, back=58, flat=1))),
    203: Gown(vee(66, 196), high(6), fitted(0.42), hem=0.11, flare=COLUMN, folds=6, ripple=0.007, slits=LAP, ease=11,
              sewn=(bound(9),), trims=(trim.shawl(66, 196, 62), trim.sash(312, 40, angle=0.4, tails=460, scale=2.6),
                     trim.sleeve(0.32, 1.84, ((0.32, 3), (1, 15), (1.84, 19)), border=((92, BAND), (84, BAND))),
                     trim.pocket(92, 440, 104, 118))),
    204: Gown(vee(52, 142), high(10), fitted(0.42), hem=0.06, flare=TRAPEZE, folds=6, ripple=0.012, start=0.3, ease=20,
              slits=((np.pi / 2, 1.35, 0.16), (-np.pi / 2, 1.35, 0.16)), border=((62, BAND), (22, STITCH), (15, BAND)),
              sewn=(bound(24), line(lambda v: v["neck"] - 32, 5)),
              trims=(trim.tapes(((0, 146), (0, 300)), width=26, mirror=False),
                     trim.sleeve(0.32, 1.55, ((0.32, 3), (0.8, 38), (1.55, 58)), hang=26, back=60, border=((40, BAND),)))),
    205: Gown(vee(88, 166), vee(88, 84), strap(88, 46), hem=0.46, flare=SLIP, folds=7, ripple=0.010,
              slits=((0.55, 0, -0.5),), edge=petals(0.14), sewn=(line(lambda v: v["y"] + 166 + 1.1 * v["x"] + 400 * v["back"], 5),),
              trims=(trim.cape(150, "arm", 4, lambda v: v["y"] > -56, fold=8, pitch=52, border=CLOTH),
                     trim.sash(314, 30, angle=0.95, tails=330, scale=1.9))),
    206: Gown(vee(60, 178), high(6), fitted(0.42), hem=0.52, flare=COLUMN, folds=4, ripple=0.004, slits=((0.36, 0, -0.36),), ease=12,
              border=((9, STITCH),), sewn=(bound(8, STITCH),),
              trims=(trim.shawl(60, 178, 70, notch=24, role=STITCH), trim.girdle(316, 34),
                     trim.buttons(44, 250, 286, radius=9), trim.buttons(-24, 250, 286, radius=9), trim.pocket(90, 420, 112, 104),
                     trim.sleeve(0.32, 1.86, ((0.32, 3), (1, 13), (1.86, 13)), border=((70, STITCH), (62, STITCH))))),
    207: Gown(vee(44, 58), high(8), fitted(0.42), hem=0.045, flare=ALINE, folds=9, ripple=0.014, start=0.4, ease=16,
              sewn=(bound(16),), trims=(trim.hood(), trim.sash(322, 13, angle=0.5, tails=520, scale=1.3),
                     trim.girdle(338, 13, tilt=8, role=STITCH),
                     trim.sleeve(0.32, 1.92, ((0.32, 3), (1, 22), (1.92, 48)), hang=30, back=54, fold=5, count=6))),
    208: Gown(high(5), high(5), fitted(0.42), hem=0.22, flare=PENCIL, folds=5, ripple=0.003, ease=13,
              slits=((np.pi / 2, 1.05, 0.10), (-np.pi / 2, 1.05, 0.10)), sewn=(bound(20),), border=((14, STITCH),),
              trims=(trim.tapes(((0, -30), (0, 262)), width=30, mirror=False),
                     *(trim.tapes(((-30, y), (30, y)), width=6, mirror=False, role=STITCH, lift=5) for y in (-6, 46, 98, 150, 202)),
                     trim.buttons(0, -6, 46, 98, 150, 202, radius=7, lift=7),
                     trim.sleeve(0.32, 1.86, ((0.32, 3), (1, 16), (1.86, 18)), border=((24, BAND),)))),
    209: Gown(vee(58, 84), high(8), fitted(0.42), hem=0.09, flare=ALINE, folds=8, ripple=0.010, ease=9,
              gores=front_panel(0.40), sewn=(inset(lambda v: v["ax"] - 40 + 0.07 * v["y"] + 300 * v["back"], BAND),),
              trims=(*(trim.band([(side * 0.36, 210), (side * 0.41, 330), (side * 0.40, 560), (side * 0.40, 1240)], 30, role=STITCH, lift=0.006)
                       for side in (-1, 1)), trim.tapes(((50, 10), (52, 120), (58, 214)), width=30, role=STITCH, lift=5),
                     trim.buttons(0, 110, 150, 190, 230, 270, radius=5),
                     trim.sleeve(0.32, 1.7, ((0.32, 3), (1, 18), (1.45, 24), (1.7, 34)), back=26, border=((104, STITCH),)))),
    210: Gown(vee(70, 128), high(8), fitted(0.42), hem=0.12, flare=SLIP, folds=6, ease=8,
              gores=lambda angle: np.full(len(angle), BAND), sewn=(inset(lambda v: v["ax"] - 46 - 0.05 * v["y"] + 300 * v["back"], BAND),),
              trims=(trim.overskirt(300, 330, 0.26, flare=0.14, count=7, fold=4, lift=0.008, border=((0.12, BAND),)),
                     trim.tapes(((62, 4), (56, 130), (46, 300)), width=26, role=STITCH, lift=5),
                     trim.tapes(((-50, 236), (50, 236)), width=7, mirror=False, lift=9), trim.bow(0, 238, 1.1, tails=70, lift=0.012),
                     trim.sleeve(0.32, 1.3, ((0.32, 3), (0.8, 18), (1.3, 23)), hang=8, back=80, flat=1, border=((20, BAND),)))),
}

SHOW = {
    211: Gown(straight(94), straight(116), bare(), hem=0.44, folds=7, ripple=0.012, start=0.2,
              flare=((0, 0), (0.7, 0.045), (1.1, 0.055), (2, -0.004)), slits=((0.2, 0.1, -0.55),), edge=petals(0.20, 0.55),
              trims=(trim.girdle(134, 62, lift=0.006, arch=0.006), trim.girdle(314, 26))),
    212: Gown(heart(96, 92, 22, 30), heart(95, 120, 0, 0), fitted(0.43), hem=0.60, flare=TRAPEZE, folds=9, ripple=0.013,
              edge=scalloped(14, 0.010), sewn=(cups(210), bound(16, LACE), princess()),
              trims=(trim.sleeve(0.32, 1.55, ((0.32, 2), (0.85, 5), (1.55, 34)), fold=11, count=8, back=26, role=CLOTH,
                                 border=((46, LACE),)),)),
    213: Gown(FLARED, FLARED, RUFFLED, hem=0.10, flare=TRUMPET, folds=9, ripple=0.012, start=1.1, train=0.10,
              trims=(trim.cape(86, fold=7, pitch=40, rows=7, border=CLOTH),
                     *(trim.flounce(lambda a, at=at: at - 105 * np.sin(a + 0.4), 175, flare=0.34, fold=12, count=22)
                       for at in (690, 850, 1010)))),
    214: Gown(scoop(80, 60, 50), scoop(80, 190, 50), strap(80, 15), hem=0.05, flare=ALINE, folds=12, ripple=0.010, ease=9,
              sewn=(line(lambda v: v["neck"] - 12, 4),),
              trims=(trim.bow(0, 82, 1.2, tails=150), trim.tapes(((84, 40), (0, 116), (-88, 200)), back=True),
                     *(trim.flounce(down, 218, flare=0.13 + 0.03 * i, fold=9, count=14 + 3 * i, lift=0.004 + 0.002 * i)
                       for i, down in enumerate((330, 515, 700, 885))))),
    215: Gown(high(10), high(10), fitted(0.24), hem=0.32, flare=FULL, folds=12, ripple=0.016, start=0.2, edge=tilted(0.24),
              belt=((22, BAND),), sewn=(window(lambda v: np.hypot(v["x"], 0.9 * (v["y"] + 84)) - 30 + 300 * v["back"], 6), bound(12)),
              trims=(trim.cape(66, "arm", 3, fold=4, pitch=34, rows=6), trim.buttons(0, 34, radius=9, lift=5))),
    216: Gown(scoop(88, 60, 26), scoop(88, 236, 30), strap(88, 30), hem=0.06, flare=SLIP, folds=6, slits=((0, 1.1, 0.24),),
              sewn=(window(lambda v: np.hypot((v["ax"] - 146) / 0.85, 0.72 * (v["y"] + 244)) - 37, 7),),
              trims=(trim.girdle(304, 22),)),
    217: Gown(scoop(128, 30, 30), vee(120, 190), strap(122, 24), hem=0.20, flare=PENCIL, folds=4, ripple=0.003,
              slits=((np.pi, 1.4, 0.15),), belt=((24, BAND),), sewn=(princess(),),
              gores=lambda angle: np.full(len(angle), BAND),
              trims=(trim.flounce(318, lambda a: 150 - 66 * np.cos(a), flare=0.40, fold=12, count=13, columns=104),)),
    218: Gown(scoop(92, 98, 5), scoop(92, 40, 5), fitted(0.86), hem=0.07, flare=FULL, folds=9, ripple=0.010, train=0.10,
              sewn=(line(lambda v: v["ax"] - 44 + 0.08 * v["y"] + 300 * v["back"], 4, BAND),),
              gores=front_panel(0.55),
              trims=(trim.flounce(92, 1120, span=(np.pi - 0.62, np.pi + 0.62), flare=0.10, fold=16, count=7, columns=48,
                                  rows=20, lift=0.006),
                     *(trim.bow(0, down, scale) for down, scale in ((132, 1.5), (184, 1.25), (232, 1.0), (276, 0.8))),
                     trim.cape(120, "arm", 3, fold=8, pitch=42, rows=7))),
    219: Gown(TOGA, TOGA, BROAD, hem=0.48, flare=COLUMN, folds=13, ripple=0.010, start=0.2, ease=8, edge=tilted(0.05, -1.2),
              border=((30, BAND),),
              trims=(*(trim.girdle(196 + 15 * i, 17, tilt=88 + 4 * i, role=CLOTH if i else BAND, lift=0.004 + 0.002 * i, arch=0.005)
                       for i in range(4)),
                     trim.girdle(318, 22, tilt=6), trim.buttons(112, 6, radius=15))),
    220: Gown(high(4), high(4), fitted(0.42), hem=0.50, flare=PENCIL, folds=5, ripple=0.004, ease=13, edge=tails(0.13),
              sewn=(bound(17),),
              trims=(trim.bib(62, -8, 236, 5), trim.collar(22, gap=2, point=30),
                     trim.tapes(((0, -20), (0, 296)), width=20, mirror=False, role=STITCH, lift=8),
                     trim.buttons(0, 12, 60, 108, 156, 204, 252, radius=6, lift=10),
                     trim.sleeve(0.32, 1.88, ((0.32, 3), (1, 17), (1.72, 17), (1.88, 6)), border=((58, BAND),)))),
}

PATTERNS = SHORT | ROBES | SHOW

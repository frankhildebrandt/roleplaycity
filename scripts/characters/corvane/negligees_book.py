"""Pattern book of the negligees 171–195: satin slips, evening gowns and babydolls."""

import numpy as np

from corvane import negligees_details as trim
from corvane.negligees_bodice import (bare, bound, cups, fitted, halter, heart, high, inset, line, middle, nape, princess,
                                      scoop, single, straight, strap, vee, window)
from corvane.negligees_gown import Gown
from underwear.panels import BAND, CLOTH, LACE, STITCH

SLIP = ((0, 0), (1, 0), (2, 0.07))
COLUMN = ((0, 0), (1, 0.005), (1.5, 0.022), (2, 0.035))
TRUMPET = ((0, 0), (1, 0), (1.45, 0.008), (2, 0.17))
ALINE = ((0, 0), (1, 0.02), (2, 0.14))
FULL = ((0, 0), (0.5, 0.03), (1, 0.045), (2, 0.20))
TRAPEZE = ((0, 0), (1, 0.035), (2, 0.11))
PENCIL = ((0, 0), (1, 0), (1.5, 0.012), (2, 0.017))
LACED = ((58, STITCH), (52, LACE))


def tilted(rise, turn=0.0):
    """Let the hem climb by a number of metres towards one direction."""
    return lambda angle: rise * np.cos(angle - turn)


def scalloped(count, rise=0.007):
    return lambda angle: rise * np.cos(count * angle)


def gores(count, share):
    """Alternate the material of the panels around the skirt."""
    return lambda angle: np.where(np.cos(count * angle) > share, BAND, CLOTH)


def front_panel(half, role=BAND):
    """Set a contrasting panel into the front of the skirt."""
    return lambda angle: np.where(np.cos(angle) > np.cos(half), role, CLOTH)


def shirring(top, low, pitch):
    """Draw the cloth together with rows of elastic thread."""
    return tuple(line(lambda v, at=level: v["y"] + at, 2.5) for level in np.arange(top, low, pitch))


ROBE, SHOULDER = single(1, 72, 62)
ASYMMETRIC, STRAP = single(-1, 98, 26, 0.55)

SLIPS = {
    171: Gown(vee(100, 122), vee(100, 160), strap(100, 9), hem=0.42, flare=SLIP),
    172: Gown(scoop(94, 128), scoop(94, 285, 70), strap(94, 10), hem=0.13, flare=SLIP, slits=((1.05, 1.18, 0.34),),
              trims=(trim.cowl(107, 6, 176, 66), trim.tapes(((92, 30), (0, 118), (-84, 206)), back=True))),
    173: Gown(heart(97, 106, 26, 20), straight(168), strap(97, 11), hem=0.66, flare=SLIP, edge=scalloped(18),
              slits=((np.pi / 2, 1.42, 0.13), (-np.pi / 2, 1.42, 0.13)), border=((74, STITCH), (68, LACE)),
              sewn=(cups(210), inset(lambda v: -(v["y"] + 178 - 0.1 * v["ax"]) + 300 * v["back"]), middle())),
    174: Gown(scoop(82, 74, 7), scoop(82, 104, 7), strap(82, 36), hem=0.33, flare=TRUMPET, folds=8, ripple=0.013,
              start=1.0, gores=gores(8, 0.62), sewn=(princess(), princess(84, 70), bound(12))),
    175: Gown(scoop(58, 32, 40), nape(60, 24), halter(60, 24, 262), hem=0.60, flare=PENCIL, folds=5, ripple=0.004,
              slits=((0.62, 1.12, 0.16), (-0.62, 1.12, 0.16)),
              sewn=(window(lambda v: np.hypot(v["x"] * (1.25 + 0.012 * (v["y"] + 92)), 0.62 * (v["y"] + 92)) - 24
                           + 300 * v["back"]), bound(8, STITCH, ("arm",))), trims=(trim.nape(2.1, 160, 12),)),
    176: Gown(ROBE, ROBE, SHOULDER, seam=300, hem=0.05, flare=((0, 0), (1, 0.008), (1.5, 0.030), (2, 0.042)), folds=15, ripple=0.012, start=0.1,
              edge=tilted(0.03, 1.2), sewn=tuple(line(lambda v, k=k: 0.75 * v["x"] - 36 - k - v["y"], 4) for k in (22, 44, 66)),
              trims=(trim.girdle(292, 16, tilt=-10, role=STITCH), trim.girdle(268, 8, tilt=12))),
    177: Gown(straight(82), straight(110), bare(), seam=262, hem=0.46, flare=PENCIL, folds=13, ripple=0.007, start=0,
              columns=78, sewn=shirring(118, 258, 23), trims=(trim.flounce(84, 40, flare=0.25, fold=5, count=34),)),
    178: Gown(high(14), high(14), lambda v: strap(58, 34)(v) - v["back"] * 40 * np.exp(-((v["y"] + 70) / 62)**2),
              hem=0.62, flare=ALINE, folds=7, ripple=0.009,
              sewn=(window(lambda v: np.maximum(abs(v["x"]) - 9, abs(v["y"] + 78) - 66) + 300 * v["back"], 5),
                    inset(lambda v: np.interp(v["y"], [-310, -200, -110], [104, 88, 120]) - v["ax"], BAND)),
              gores=gores(2, -0.55)),
    179: Gown(heart(0, 78), straight(120), bare(), hem=0.47, flare=PENCIL, folds=4, ripple=0.003,
              slits=((np.pi, 1.45, 0.17),), belt=((9, STITCH),), border=((34, BAND), (22, STITCH)),
              sewn=(cups(210), princess(83, 58, BAND, 5), middle(5, BAND)),
              trims=(trim.lacing(132, 292, 26, 6, back=True), trim.bow(np.pi, 300, 1.3, tails=170))),
    180: Gown(scoop(96, 104, 60), scoop(96, 190, 60), strap(96, 13), hem=0.42, flare=SLIP,
              edge=tilted(0.105, 1.35), border=((66, STITCH), (60, LACE)),
              sewn=(inset(lambda v: abs(v["y"] + 176 + 0.95 * v["x"]) * 0.72 - 23 + 300 * v["back"], BAND),)),
}

GOWNS = {
    181: Gown(vee(92, 208, -9), vee(92, 230, -12), strap(92, 40), hem=0.045, flare=TRUMPET, folds=10, ripple=0.016,
              start=1.05, train=0.20, edge=tilted(0.03), sewn=(bound(9), line(lambda v: v["neck"] - 34, 3)),
              trims=(trim.cape(120, "arm", 4, lambda v: v["y"] > -56, fold=6, pitch=44, border=CLOTH),
                     trim.girdle(262, 34, dip=34))),
    182: Gown(scoop(122, 24, 34), scoop(108, 296, 74), strap(116, 20), hem=0.05, flare=TRUMPET, folds=7, ripple=0.013,
              start=1.2, train=0.12, trims=(trim.cowl(123, 118, 330, 88, back=True, folds=2, depth=22),
                                           trim.tapes(((108, 40), (-108, 40)), width=7, back=True, mirror=False))),
    183: Gown(vee(74, 92), high(12), fitted(1.88), hem=0.07, flare=ALINE, folds=11, ripple=0.013, start=0.7,
              sewn=(inset(lambda v: np.minimum(176 - v["ax"], -(v["y"] + 118 - 0.32 * v["ax"]))), bound(9)),
              border=((150, STITCH), (144, LACE), (72, LACE)), trims=(trim.girdle(306, 12),)),
    184: Gown(scoop(88, 112, 34), scoop(88, 130, 40), strap(87, 33), seam=208, hem=0.08, flare=FULL, folds=17,
              ripple=0.012, start=0, sewn=(cups(214, 74), middle()),
              trims=(trim.sash(206, 26, angle=0, tails=560, scale=2.0),)),
    185: Gown(scoop(94, 92, 6), scoop(94, 64, 6), fitted(0.42), seam=196, hem=0.17, flare=COLUMN, folds=13, ripple=0.010,
              start=0, train=0.05, belt=((13, BAND),), sewn=(line(lambda v: v["neck"] - 9), princess(62, 62)),
              trims=(trim.puff(0.16, 0.74, 34, fold=5, count=9), trim.flounce(lambda a: 850 + 0 * a, 110, count=34))),
    186: Gown(straight(36), straight(42), fitted(0.54), hem=0.06, flare=FULL, folds=15, ripple=0.014, start=0,
              belt=((38, BAND),), sewn=(cups(210),),
              trims=(trim.cape(118, fold=8, pitch=52, border=LACE), trim.flounce(860, 200, fold=10, count=24, flare=0.18))),
    187: Gown(vee(104, 188), vee(104, 226), strap(104, 26), seam=300, hem=0.05, flare=((0, 0), (1, 0.008), (1.5, 0.030), (2, 0.042)), folds=18, ripple=0.010,
              start=0.05, columns=90, slits=((np.pi / 2, 1.0, 0.20), (-np.pi / 2, 1.0, 0.20)),
              trims=(trim.girdle(222, 10, tilt=0), trim.girdle(262, 10, tilt=26), trim.girdle(262, 10, tilt=-26, lift=0.006),
                     trim.girdle(300, 14), trim.buttons(116, 6, radius=13), trim.buttons(-116, 6, radius=13))),
    188: Gown(high(12), high(12), strap(108, 40), hem=0.05, flare=SLIP, train=0.08, folds=6,
              trims=(trim.cape(330, inset=2, fold=8, pitch=96, flare=0.30, rows=13, border=BAND), trim.girdle(306, 20),
                     trim.buttons(0, 18, radius=11, lift=6))),
    189: Gown(vee(98, 150), scoop(98, 120), strap(98, 22), hem=0.20, flare=ALINE, folds=9, ripple=0.012,
              trims=(trim.fur("neck", 15), trim.hem_fur(26, 6), trim.sash(304, 18, angle=-0.6, tails=300, scale=1.7))),
    190: Gown(heart(94, 98), scoop(94, 140), strap(94, 12), seam=212, hem=0.09, flare=COLUMN, folds=8, ripple=0.007,
              gores=lambda angle: np.full(len(angle), BAND), sewn=(cups(214), middle()),
              trims=(trim.overskirt(214, 900, 0.30, flare=0.12, count=18, fold=8), trim.sash(212, 18, angle=0, tails=240))),
}

BABYDOLLS = {
    191: Gown(vee(88, 170, 11), straight(176), strap(86, 11), seam=212, hem=0.77, flare=TRAPEZE, folds=14, ripple=0.012,
              start=0, border=((46, STITCH), (40, LACE)), sewn=(cups(219, 76), bound(13, LACE)),
              trims=(trim.bow(0, 208, 1.7),)),
    192: Gown(heart(0, 78), straight(120), bare(), seam=214, hem=0.80, flare=SLIP, folds=6,
              gores=lambda angle: np.full(len(angle), BAND), sewn=(cups(214), inset(lambda v: v["ax"] - 11 + 60 * v["back"], BAND)),
              trims=(trim.overskirt(212, 290, 0.34, flare=0.20, count=17, fold=9, border=((0.10, LACE),)),
                     trim.buttons(0, 98, 124, 150, 176, radius=5), trim.fur("neck", 9, 1))),
    193: Gown(scoop(92, 92), scoop(92, 126), strap(92, 24), seam=214, hem=0.75, flare=SLIP, folds=8,
              trims=(trim.cape(58, "arm", 3, lambda v: v["y"] > -56, fold=5, pitch=30, rows=6),
                     *(trim.flounce(down, 118, flare=0.42, fold=9, count=26, lift=0.004) for down in (212, 300, 388, 476)))),
    194: Gown(straight(34), straight(38), fitted(0.52), seam=330, hem=0.68, flare=ALINE, folds=15, ripple=0.011, start=0,
              ease=11, sewn=(line(lambda v: v["neck"] - 14, 4), line(lambda v: v["neck"] - 26, 4)),
              trims=(trim.cape(58, fold=6, pitch=34, rows=6, border=CLOTH), trim.sash(326, 13, angle=0.75, tails=190, scale=1.4))),
    195: Gown(high(24), nape(66, 26), halter(66, 26, 176), seam=188, hem=0.68, flare=TRAPEZE, folds=26, ripple=0.007, start=0,
              pleat=True, columns=130, sewn=(bound(9, BAND),), belt=((16, BAND),),
              trims=(trim.nape(2.1, 260, 15), trim.tapes(((0, 30), (0, 176)), width=9, mirror=False), trim.buttons(0, 52, 92, 132, 172, lift=5))),
}

PATTERNS = SLIPS | GOWNS | BABYDOLLS

"""Bodies 348–357 whose peplum, skirt, loose legs or bloomers change the outline below the waist."""

import numpy as np

from complexion import fade
from corvane.corsages_cut import CLASSIC, HIGH, classic, flat, halter, heart, shorts, shoulders, strapless, vee
from corvane.corsages_design import Design
from corvane.corsages_finery import nape, pointed, trailing
from corvane.corsages_seams import (FRONT, above, below, bones, centre, chest, cups, edging, rows, seam,
                                    slash, waist)
from underwear.panels import BAND, LACE, STITCH

HIPS = waist(-98, -92, -98)
EMPIRE = chest(214, 196, 196, reach=90)


def tiers(*skirts, **options):
    """Hang one strip after another. Each takes its height above the ring and its length."""
    def step(t, f):
        for height, length in skirts:
            t.hang(f.h - height, length, **options)
    return step


def leg_frill(inside, outside, **options):
    """Widen the leg with a loose frill that stays short between the thighs."""
    def length(values):
        return inside + (outside - inside) * fade(55, 135, abs(values["wide"]))
    return lambda t, f: t.hang(f.hem - 3, length, **options)


def bloomers(f):
    """Puff both legs between the waist and the cuff."""
    v = f.piece.values
    angle = np.arctan2(f.piece.points[:, 2] + 0.03, abs(f.piece.points[:, 0]) - 0.09)
    puff = fade(12, 74, f.hem) * fade(-14, -96, f.h) * fade(8, 60, abs(f.wide))
    if f.hem.min() < 0.5 * f.hem.max() < 400:
        v["outer"] += (puff * (0.026 + 0.005 * np.cos(17 * angle)))[:, None] * v["normal"]


def button_row(top, bottom, count, x=0, scale=0.7):
    def step(t, f):
        for y in np.linspace(top, bottom, count):
            t.stud(x, y, scale)
    return step


DESIGNS = {
    348: Design(classic("square", 96, 70, 104, 34), HIGH,
                (seam(waist(19, 19, 19), 9, BAND), bones(58, width=3, role=STITCH)),
                (tiers((17, 116), flare=0.62, fold=7, pitch=52, rows=6, knife=True), button_row(-120, -278, 6))),
    349: Design(classic("camisole", 92, 118, 96, 10), CLASSIC,
                (edging("neck", 22), centre(15, LACE), bones(68, width=3, role=STITCH, place=FRONT)),
                (), (tiers((-17, 168), flare=0.34, fold=10, pitch=74, rows=9, swing=0.018),
                     lambda t, f: t.cord(f.h + 17, 7, 3))),
    350: Design(strapless(88, 100, heart(20, 14)), HIGH,
                (cups(66, level=-108, width=5, role=BAND), rows(waist(20, 20, 20), 0, 30, 60, width=7, role=BAND)),
                (), (tiers((-17, 88), (-40, 80), (-64, 72), flare=0.85, fold=9, pitch=30, rows=5, role=LACE),
                     lambda t, f: t.cord(f.h + 17, 9, 3.4))),
    351: Design(classic("plunge", 128, 150, 100, 9), shorts(-32, -138),
                (slash(44, -0.22, 3),),
                (lambda t, f: t.tie(0, -150, 1.0),),
                (leg_frill(12, 62, flare=0.30, fold=7, pitch=58, rows=7, swing=0.016),)),
    352: Design(shoulders(flat(86), flat(86), 96, 9), shorts(-52, -142),
                (below(HIPS, STITCH), above(chest(116, 116, 116), LACE), seam(HIPS, 24, BAND)),
                (), (lambda t, f: t.hang(HIPS(f) + 12, 62, flare=0.22, fold=5, pitch=26, knife=True, rows=5),
                     lambda t, f: t.tie(88, -404, 2.4, ribbons=92, width=1.3))),
    353: Design(classic("wrap", 118, 104, 88, 34), shorts(-112, -168),
                (edging("neck", 26), centre(13, BAND), bones(74, width=3, role=STITCH)),
                (button_row(-150, -300, 5),),
                (leg_frill(18, 30, flare=0.40, fold=4, pitch=30, role=LACE, rows=4), button_row(-336, -400, 3))),
    354: Design(halter(flat(38), 120, 40, 40), HIGH,
                (centre(3, STITCH), rows(waist(-1, -1, -1), 0, 9, 18, width=4, role=BAND)),
                (nape,), (lambda t, f: t.hang(f.h + 18, pointed(64, 190, 6), flare=0.28, fold=7, pitch=62, rows=8,
                                                  swing=0.018),)),
    355: Design(strapless(66, 92, lambda f: 34 * fade(8, 120, f.side) - 14), CLASSIC,
                (bones(20, 58, width=4, role=STITCH), seam(waist(-17, -17, -17), 6, BAND)),
                (), (lambda t, f: t.hang(f.h + 20, trailing(26, 300), flare=0.34, fold=11, pitch=66, rows=10,
                                         keep=f.back > 0.04, swing=0.02),
                     lambda t, f: t.hang(f.h + 18, trailing(18, 150), flare=0.55, fold=9, pitch=48, rows=7,
                                         keep=f.back > 0.04),
                     lambda t, f: t.tie(0, -334, 3.6, back=1, ribbons=120))),
    356: Design(shoulders(vee(112, 0.5), vee(148, 1.1), 84, 26), shorts(-206, -222),
                (seam(waist(30, 30, 30), 26, BAND), bones(46, 92, width=4, role=STITCH), bloomers), (), (), 11),
    357: Design(classic("sweetheart", 92, 104, 0, 0), HIGH,
                (above(EMPIRE, LACE), seam(EMPIRE, 12, BAND)),
                (lambda t, f: t.hang(EMPIRE(f) + 7, 232, flare=0.20, fold=8, pitch=60, rows=10, swing=0.018),
                 lambda t, f: t.tie(0, -213, 2.2, ribbons=110))),
}

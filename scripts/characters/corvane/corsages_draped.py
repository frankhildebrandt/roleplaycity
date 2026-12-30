"""Bodies 368–377 with ruffles, folds, cowls and asymmetric lines."""

import numpy as np

from complexion import fade
from corvane.corsages_cut import (CLASSIC, FULL, HIGH, classic, crossed, flat, heart, hollow, lopsided, shoulders,
                                  slanted, strapless, vee, windowed)
from corvane.corsages_design import Design
from corvane.corsages_seams import (FRONT, REAR, bones, centre, chest, cups, folds, rows, seam, slash, waist)
from underwear.panels import BAND, LACE, STITCH

KNOT = (-96, 14)


def slope(shift, lean=1.15):
    """Fall from the right shoulder to the left hip."""
    return lambda f: (f.y + shift - lean * f.x) / np.hypot(1, lean)


def ruffles(t, f):
    """Let three frills cross the front diagonally."""
    for shift, length in ((118, 58), (176, 62), (234, 58)):
        t.hang(slope(shift)(f), length, keep=(f.back < 0.35) & (f.side < 158), flare=0.34, fold=6, pitch=42, taper=0.07)


def fan(f):
    """Measure the angle around the knot at the hip as a distance."""
    return 105 * np.arctan2(f.h - KNOT[1], f.x - KNOT[0])


def wrapped(f):
    return np.minimum.reduce((np.hypot(f.x - KNOT[0], f.h - KNOT[1]) - 22, 210 - f.h - 0.9 * abs(f.x), f.h - 5,
                              f.neck - 8, f.arm - 8)) - 400 * f.back


def shirred(f):
    """Gather both sides and leave the centre smooth."""
    return np.minimum.reduce((f.side - 60, f.h + 86, 122 - f.h, f.neck - 8, f.arm - 8, f.hem - 12))


def helix(f):
    """Climb to the left in front and to the right behind."""
    return (f.h - 0.55 * f.x * (1 - 2 * f.back)) / 1.14


def swags(*steps, back=0):
    """Hang folds of growing depth between two heights of the straps."""
    def step(t, f):
        for half, y, sag, width in steps:
            t.swag((-half, y), (half, y), sag, width, back=back)
    return step


def flutter(t, f):
    """Set two wide frills into the armholes."""
    for depth, length in ((3, 82), (13, 56)):
        t.flounce(f.arm - depth, length, keep=f.y > -108, out=0.72, flare=0.42, fold=6, pitch=38, rows=5, taper=0.09,
                  step=0.008)


def bows(t, f):
    for y, scale in ((-96, 2.6), (-152, 2.3), (-206, 2.0), (-258, 1.7)):
        t.tie(0, y, scale, back=1, width=1.2)
    t.tie(0, -302, 1.5, back=1, ribbons=170)


DESIGNS = {
    368: Design(slanted(38, 104, 66), CLASSIC, (seam(waist(-14, -14, -14), 4),), (ruffles,)),
    369: Design(strapless(76, 84), HIGH, (seam(waist(2, 2, 2), 4), bones(80, width=3, role=STITCH)),
                (lambda t, f: t.hang(f.neck - 4, 128, flare=0.17, fold=7, pitch=52, rows=7, step=0.009),
                 lambda t, f: t.hang(f.neck - 3, 74, flare=0.22, fold=6, pitch=46, rows=5, step=0.009, role=LACE),
                 lambda t, f: [t.rose(x, y, r, role=BAND) for x, y, r in ((66, -282, 27), (98, -256, 20), (32, -300, 18))])),
    370: Design(classic("wrap", 128, 96, 88, 46), FULL,
                (folds(wrapped, fan, 33, 6.5), seam(waist(-8, -8, -8), 3)),
                (lambda t, f: t.tie(KNOT[0], -298, 2.8, ribbons=130, width=1.4),)),
    371: Design(shoulders(flat(20), vee(272, 2.3), 78, 46, round=(40, 30)), CLASSIC,
                (bones(66, width=3, role=STITCH, place=FRONT),),
                (swags((90, -70, 24, 34), (84, -108, 34, 38), (64, -150, 38, 40), (50, -196, 34, 36), back=1),)),
    372: Design(shoulders(flat(104), flat(150), 92, 11, round=(30, 40)), HIGH,
                (seam(waist(-20, -20, -20), 3),),
                (swags((97, -70, 14, 40), (99, -84, 32, 44), (102, -100, 52, 48), (106, -118, 72, 50)),)),
    373: Design(strapless(80, 90, heart(18, 10)), HIGH,
                (folds(shirred, lambda f: f.h, 17, 5.0), bones(45, width=4, role=BAND)), ()),
    374: Design(slanted(58, 120, 118, 0.5), lopsided(),
                (rows(helix, *np.arange(-240, 241, 80), width=26, role=BAND),), (),
                (lambda t, f: t.hang(f.hem - 3, lambda v: 16 + 34 * fade(60, 130, v["wide"]),
                                      keep=f.wide > 4, flare=0.42, fold=5,
                                     pitch=34),)),
    375: Design(shoulders(flat(26), vee(84, 0.4), 82, 44, round=(50, 24)), CLASSIC,
                (centre(26, LACE, place=REAR), bones(34, width=5, place=REAR), slash(118, 0.18, 3)), (bows,)),
    376: Design(windowed(shoulders(flat(14), flat(24), 62, 62, round=(48, 48)),
                         lambda f: hollow(0, -104, 19, 40)(f)), HIGH,
                (seam(chest(196, 196, 196), 14, BAND), bones(56, width=3, role=STITCH)),
                (flutter, lambda t, f: t.stud(0, -50, 1.1))),
    377: Design(crossed(96, 176, 94, 38, "cross_front"), HIGH,
                (cups(72, level=-122, width=4), seam(chest(226, 196, 196), 26, BAND)),
                (lambda t, f: t.rose(0, -222, 26, role=BAND),)),
}

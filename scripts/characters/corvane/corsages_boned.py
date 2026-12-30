"""Corsages 338–347 with bones, busks and laces. A corsage and its brief are drawn as one piece."""

import numpy as np

from corvane.corsages_cut import (CLASSIC, FULL, HIGH, classic, flat, halter, heart, shorts, shoulders, steps,
                                  strapless, vee)
from corvane.corsages_design import Design
from corvane.corsages_finery import nape
from corvane.corsages_seams import (FRONT, REAR, below, bones, centre, cups, edging, girdle, rays, rows, seam,
                                    sides, slash, waist)
from underwear.panels import BAND, BUTTON, LACE, STITCH

BASQUE = waist(-92, -17, -44, power=0.8)
STRAIGHT = waist(-62, -52, -62)
ARROW = waist(-104, 6, -84, reach=120)
LONG = waist(-88, -70, -86)
CORSELET = waist(-66, -40, -52)
CINCH_TOP, CINCH_LOW = waist(92, 34, 58), waist(-58, -22, -34)
DIRNDL = waist(-46, -20, -24)
PANELLED = waist(-34, -34, -34)
DECO = waist(-74, -26, -26, power=1.6)


def studs(x, top, bottom, count, scale=0.7, *, back=0):
    """Set a row of studs, such as a busk, hooks or buttons."""
    def step(t, f):
        for y in np.linspace(top, bottom, count):
            t.stud(x, y, scale, back=back)
    return step


def piping(level, width=5, height=2.6, role=BAND):
    """Finish the lower edge of a corsage with a raised cord."""
    return lambda t, f: t.cord(level(f), width, height, role)


def buckles(t, f):
    """Close a waist cincher with three short straps."""
    for y in (-250, -278, -302):
        t.draw([(-30, y), (30, y)], 9, 2.4, STITCH)
        t.stud(0, y, 0.9)


def side_laces(top, bottom):
    """Close two inserts beside the bust with short crossed laces."""
    def step(t, f):
        for side in (-1, 1):
            for y in np.arange(bottom, top, 25):
                for start in (y, y + 14):
                    t.draw([(side * 74, start), (side * 108, 2 * y + 14 - start)], 3.6, 1.8, BUTTON)
    return step


DESIGNS = {
    338: Design(strapless(84, 118, heart(27, 32)), CLASSIC,
                (below(BASQUE, LACE), edging("neck", 15), bones(38, 76, 114), centre(9, STITCH)),
                (studs(0, -140, -305, 6),), (piping(BASQUE),)),
    339: Design(strapless(74, 66), HIGH,
                (below(STRAIGHT), centre(21, LACE, place=REAR), bones(52, 104, width=3, role=STITCH)),
                (lambda t, f: t.lacing(-84, -300, 23, back=1), lambda t, f: t.tie(0, -300, 1.7, ribbons=130, back=1)),
                (piping(STRAIGHT),)),
    340: Design(shoulders(flat(122), flat(64), 70, 46), FULL,
                (below(DIRNDL, STITCH), centre(26, LACE), cups(70, level=-131, role=BAND), bones(63, place=FRONT)),
                (lambda t, f: t.lacing(-146, -300, 29, pitch=30, slope=0.45),),
                (lambda t, f: t.hang(DIRNDL(f), 34, flare=0.6, fold=3, pitch=30, rows=4),)),
    341: Design(strapless(44, 52, lambda f: -14 * np.cos(f.side / 26)), HIGH,
                (below(ARROW, STITCH), sides(62), bones(32, width=3, role=STITCH), centre(6, STITCH, place=REAR)),
                (studs(-12, -74, -300, 8, 0.55), studs(12, -74, -300, 8, 0.55), piping(ARROW, 6, 3)),
                 (piping(ARROW, 6, 3),)),
    342: Design(halter(vee(142, 1.45), 168, 36, 34), HIGH,
                (below(CORSELET, LACE), cups(70, level=-126), slash(24, -0.16, 4, BAND), slash(62, -0.10, 4, BAND)),
                (nape, lambda t, f: t.tie(0, -150, 1.4)),
                (lambda t, f: t.hang(CORSELET(f), 30, flare=0.25, fold=3, pitch=24, role=LACE, rows=4),)),
    343: Design(classic("balconette", 84, 134, 112, 13), HIGH,
                (cups(70, level=-112), centre(34, LACE), rows(LONG, 0, width=4), bones(74, 116, place=REAR),
                 bones(78, place=FRONT)),
                (studs(0, -150, -304, 9, 0.45, back=1),),
                (lambda t, f: t.hang(LONG(f), 44, flare=0.30, fold=4, pitch=30, role=LACE, rows=5),)),
    344: Design(shoulders(vee(128, 0.75), flat(112), 78, 34, round=(24, 60)), shorts(-84, -158),
                (cups(38, level=-128, middle=80), cups(68, level=-128, middle=80, width=6),
                 girdle(50, 76, -108, 138, LACE), seam(PANELLED, 4), bones(100, width=3, role=STITCH)),
                (), ()),
    345: Design(shoulders(flat(100), flat(82), 82, 40, round=(64, 58)), CLASSIC,
                (lambda f: f.paint(np.maximum(-CINCH_LOW(f), CINCH_TOP(f)), BAND), ),
                (piping(CINCH_TOP, 5, 2.6, STITCH), buckles), (piping(CINCH_LOW, 5, 2.6, STITCH),)),
    346: Design(classic("wire", 92, 96, 92, 26), FULL,
                (lambda f: f.paint(np.maximum(abs(f.side - 91) - 18, f.y + 154) + 400 * f.back, LACE),
                 seam(waist(-30, -30, -30), 4, BAND)),
                (side_laces(-160, -305),), (side_laces(-332, -375),)),
    347: Design(shoulders(steps(124, (30, 22), (56, 22)), flat(118), 78, 24), HIGH,
                (below(DECO, BAND), rays(-340, 7, spread=0.60, start=70, width=4, role=BAND)),
                (), (piping(DECO, 6, 3, STITCH),)),
}

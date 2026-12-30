"""Bodies 358–367 after waistcoats, uniforms and jackets. They suit both figures alike."""

import numpy as np

from complexion import fade
from corvane.corsages_cut import CLASSIC, FULL, HIGH, classic, collar, flat, shorts, shoulders, vee
from corvane.corsages_design import Design
from corvane.corsages_seams import (FRONT, REAR, below, bib, bones, centre, edging, everywhere, folds, rows, seam,
                                    waist)
from underwear.panels import BAND, BUTTON, LACE, STITCH

TROUSERS = waist(44, 44, 44)
BELT = waist(32, 32, 32)
SHIRT = bib(50, -286, -30, spread=-0.12)


def points(f):
    """Cut the lower edge of a waistcoat into two points."""
    return f.h + 34 + 40 * np.maximum(0, 1 - abs(f.side - 34) / 34) * (1 - f.back)


def sash(f):
    """Run from the right shoulder to the left hip on both sides of the body."""
    return (f.y + 168 - 1.42 * f.x) / 1.74


def bolero(f):
    """Measure the rounded front edge and the short hem of an open jacket."""
    inner = 34 + 60 * fade(-120, -214, f.y)
    return np.maximum(inner - f.side - 200 * f.back, -(f.y + f.split(214, 196)))


def lapel(f):
    """Widen a shawl collar over the chest and end it at the waist."""
    inner = np.interp(f.y, [-300, -40, 40], [18, 52, 60])
    outer = np.interp(f.y, [-300, -230, -110, -20, 40], [8, 40, 92, 84, 74])
    return np.maximum.reduce((inner - f.side, f.side - outer, 5 - f.arm)) + 400 * f.back


def notched(f):
    """Lay two unequal lapels beside a slanted zip."""
    zip_line = f.x - 30 - 0.42 * (f.y + 120)
    left = np.maximum(-zip_line, f.x - np.interp(f.y, [-230, -118, -100, -30], [2, 104, 70, 84]))
    right = np.maximum(zip_line, -f.x - np.interp(f.y, [-230, -118, -100, -30], [2, 88, 58, 78]))
    return np.maximum.reduce((np.minimum(left, right), 5 - f.arm, -236 - f.y)) + 400 * f.back


def sailor(f):
    """Measure a collar that follows the neckline in front and falls over the shoulder blades as a square."""
    return f.split(f.neck - 36, np.maximum(f.side - 98, -(f.y + 128)))


def buttons(points, scale=0.8, *, back=0):
    def step(t, f):
        for x, y in points:
            t.stud(x, y, scale, back=back)
    return step


def frogs(t, f):
    """Close the front with looped cords that get narrower towards the waist."""
    for i, y in enumerate(np.linspace(-62, -262, 6)):
        reach = 84 - 6.5 * i
        for side in (-1, 1):
            loop = [(8, y + 5), (reach - 14, y + 5), (reach, y + 10), (reach + 7, y), (reach, y - 10),
                    (reach - 14, y - 5), (8, y - 5)]
            t.draw([(side * x, height) for x, height in loop], 4.2, 2.6, BAND, step=6)
            t.stud(side * (reach - 4), y, 0.75)
        t.stud(0, y, 1.0)


def braces(t, f):
    """Lead two straps over the shoulders and cross them behind."""
    high = f.h > 44
    t.cord(f.side - 58 - 0.10 * (f.y + 150) + 400 * f.back, 17, 1.6, STITCH, keep=high & (f.y < 40))
    for side in (-1, 1):
        t.cord(side * f.x + 12 - 0.40 * (f.y + 172) + 400 * (1 - f.back), 17, 1.6, STITCH, keep=high & (f.y < 40))


def cascade(t, f):
    """Stack narrow frills from the collar to the waist."""
    for y, half in ((-222, 24), (-190, 34), (-156, 43), (-116, 48), (-76, 45), (-38, 34)):
        t.frill([(-half, y - 5), (0, y), (half, y - 5)], 62, role=BAND)


DESIGNS = {
    358: Design(shoulders(vee(150, 1.35), flat(16), 68, 72, round=(40, 40)), FULL,
                (below(points, STITCH), lambda f: f.paint(60 - 120 * f.back, BAND), centre(2, STITCH),
                 bones(82, width=3, role=STITCH, place=FRONT), seam(points, 5)),
                (buttons([(0, y) for y in (-168, -200, -232, -264, -296)], 1.0),
                 lambda t, f: [t.draw([(side * 46, -262), (side * 92, -254)], 10, 2.2, BAND) for side in (-1, 1)],
                 lambda t, f: t.draw([(-70, -262), (70, -262)], 11, 2.0, STITCH, back=1),
                 lambda t, f: t.stud(0, -262, 1.6, back=1))),
    359: Design(collar(None), HIGH,
                (folds(SHIRT, lambda f: f.side, 11, 3.2, knife=True), lambda f: f.paint(-SHIRT(f), BAND),
                  lambda f: f.line(lapel(f), 3),
                 edging("neck", 21, LACE)),
                (buttons([(0, y) for y in (-80, -130, -180, -230)], 0.7), lambda t, f: t.tie(0, -14, 2.7, width=1.25)), ()),
    360: Design(classic("tank", 118, 40, 66, 74), CLASSIC,
                (folds(everywhere(14, 120), lambda f: f.h - 17, 20, 5.0), lambda f: f.line(f.h - 67, 102, BAND),
                 bones(20, 34, width=3, role=STITCH, spread=0, place=FRONT)),
                (buttons([(0, y) for y in (-136, -158, -180)], 0.9),)),
    361: Design(shoulders(flat(52), flat(44), 64, 74, round=(58, 52)), shorts(-88, -160),
                (folds(lambda f: np.minimum.reduce((31 - abs(sash(f)), f.neck - 6, f.arm - 6)), sash, 15, 5.0),
                 lambda f: f.line(sash(f), 62, BAND), edging("hem", 16, STITCH)),
                (lambda t, f: t.tie(-104, -292, 3.0, ribbons=150, width=1.5), lambda t, f: t.rose(-104, -290, 13, role=BAND))),
    362: Design(collar(None), CLASSIC,
                (edging("neck", 26, BAND), centre(3, STITCH), seam(BELT, 16, BAND), edging("arm", 14, BAND)),
                (frogs,)),
    363: Design(shoulders(flat(74), flat(34), 68, 82, round=(46, 40)), HIGH,
                (lambda f: f.paint(bolero(f), BAND), seam(waist(38, 38, 38), 44, STITCH), centre(2, STITCH, high=900)),
                (lambda t, f: t.cord(bolero(f) + 3, 7, 3.4, LACE), lambda t, f: t.cord(bolero(f) + 15, 4, 2.2, LACE),
                 lambda t, f: t.fringe(f.arm - 5, 46, keep=f.y > -34, role=LACE),
                 buttons([(0, y) for y in (-110, -150, -190, -230)], 0.9))),
    364: Design(shoulders(flat(56), flat(40), 58, 84, round=(50, 50)), shorts(-150, -172),
                (below(TROUSERS), seam(TROUSERS, 6), centre(2, STITCH), edging("hem", 12, STITCH)),
                (braces, buttons([(side * x, -278) for side in (-1, 1) for x in (44, 60)], 1.0),
                  buttons([(0, -286)], 0.8),
                 buttons([(-34, -278), (34, -278)], 0.9, back=1))),
    365: Design(collar(None), FULL,
                (edging("neck", 18, BAND), seam(waist(26, 26, 26), 20, BAND), bones(96, width=3, role=STITCH)),
                (cascade, lambda t, f: t.hang(f.neck - 5, 17, flare=0.9, fold=3, pitch=17, rows=3))),
    366: Design(shoulders(vee(146, 1.3), flat(24), 70, 56, round=(40, 40)), FULL,
                (lambda f: f.paint(sailor(f), BAND), rows(waist(42, 42, 42), 0, 12, 24, width=5, role=LACE),
                  edging("hem", 14, BAND)),
                (lambda t, f: t.cord(sailor(f), 6, 3.0, LACE), lambda t, f: t.cord(sailor(f) + 11, 3.5, 1.6, LACE),
                 lambda t, f: t.tie(0, -160, 2.8, ribbons=92, width=1.3))),
    367: Design(shoulders(vee(112, 0.85), flat(22), 70, 74, round=(40, 40)), HIGH,
                (lambda f: f.paint(notched(f), BAND), seam(BELT, 30, STITCH), bones(84, width=3, role=STITCH, place=REAR)),
                (lambda t, f: t.cord(f.x - 30 - 0.42 * (f.y + 120) + 400 * f.back, 7, 3.0, BUTTON, keep=f.y < -118),
                 buttons([(66, -150), (-62, -150), (72, -128), (-68, -128)], 0.8),
                 lambda t, f: [t.draw([(-100, y), (-62, y - 12)], 6, 2.6, BUTTON) for y in (-210, -250)],
                 lambda t, f: t.stud(12, -282, 2.2))),
}

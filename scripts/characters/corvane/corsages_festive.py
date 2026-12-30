"""Bodies 378–387 for the stage and the ball: feathers, fringes, pearls, petals, roses and tiered skirts."""

import numpy as np

from corvane.corsages_cut import CLASSIC, FULL, HIGH, classic, collar, flat, halter, heart, hollow, strapless, windowed
from corvane.corsages_design import Design
from corvane.corsages_finery import nape
from corvane.corsages_seams import FRONT, REAR, above, bones, centre, chest, cups, edging, seam, waist
from underwear.panels import BAND, LACE, STITCH

YOKE = chest(118, 92, 92, reach=100, power=0.8)


def feathers(line, *layers, **options):
    """Sew several rows of feathers close to one line. Each takes its distance and its length."""
    def step(t, f):
        for gap, length in layers:
            t.plume(line(f) - gap, length, **options)
    return step


def fringes(line, length):
    return lambda t, f: t.fringe(line(f), length, gap=0.0138, width=0.0095)


def quilt(f):
    """Draw both diagonals of the lattice down to the waist."""
    for lean in (-1, 1):
        for offset in np.arange(-5, 6) * 66:
            f.line((f.x + lean * (f.y + 293) - offset) / np.sqrt(2), 2.5,
                   inside=np.minimum(f.h - 8, 109 - f.side) - 400 * f.back)


def lattice(t, f):
    """Set a pearl wherever two seams of the lattice cross."""
    for row, y in enumerate(np.arange(-293, -110, 33)):
        for x in np.arange(-132 + 33 * (row % 2), 140, 66):
            if abs(x) < 112:
                t.stud(x, y, 1.1)


def ruffled_straps(t, f):
    """Run wide frills from the waist over both shoulders."""
    line = f.side - 42 - 0.22 * (f.y + 312)
    for gap, length in ((0, 58), (7, 38)):
        t.flounce(line - gap, length, keep=(f.y > -300), out=0.78, flare=0.42, fold=5, pitch=36, rows=5, taper=0.10, step=0.009)


def garland(t, f):
    """Wind a branch with roses across the front."""
    stem = [(-96, -296), (-70, -262), (-30, -246), (8, -216), (34, -178), (72, -156), (96, -120)]
    t.draw(stem, 4, 2.2, STITCH)
    for (x, y), radius in zip(stem, (25, 36, 28, 40, 29, 35, 24)):
        t.rose(x, y, radius)
    for x, y in ((-50, -278), (-12, -254), (24, -222), (52, -180), (86, -168)):
        t.draw([(x, y), (x + 12, y - 16)], 7, 1.8, BAND, step=5)


def flamenco(f):
    return f.h + 66 - 0.30 * f.x


DESIGNS = {
    378: Design(strapless(90, 100, heart(16, 8)), HIGH, (bones(72, width=3, role=STITCH),),
                (feathers(lambda f: f.neck, (3, 44), (12, 50), lift=0.55, gap=0.012, width=16),),
                (feathers(lambda f: f.h, (-34, 66), (-58, 62), lift=0.45, gap=0.013, width=17),)),
    379: Design(classic("halter_v", 134, 172, 78, 16), CLASSIC, (seam(waist(20, 20, 20), 9, BAND),),
                (nape, fringes(chest(196, 150, 150), 74)),
                (fringes(waist(-46, -18, -18), 74), fringes(waist(-96, -66, -66), 74))),
    380: Design(strapless(96, 104), HIGH, (centre(30, BAND, low=2), seam(waist(20, 20, 20), 10, BAND)),
                (lambda t, f: t.tie(0, -150, 4.6, depth=0.45, width=1.5, ribbons=150),)),
    381: Design(classic("camisole", 72, 86, 88, 22), CLASSIC,
                (above(chest(94, 94, 94), BAND),
                 quilt),
                (lattice,)),
    382: Design(collar(178), HIGH, (above(YOKE, LACE), edging("neck", 24, BAND), bones(44, 88, width=3, role=STITCH)),
                (lambda t, f: t.cord(YOKE(f), 6, 3),
                  lambda t, f: t.hang(f.neck - 4, 13, flare=0.8, fold=2.5, pitch=15, rows=3, role=LACE),
                 lambda t, f: t.stud(0, -28, 1.5))),
    383: Design(strapless(104, 108, lambda f: 9 * np.cos(f.x / 8)), HIGH, (seam(waist(-20, -20, -20), 6, BAND),),
                (feathers(lambda f: f.neck, (6, 62), lift=0.20, gap=0.034, width=52),
                 feathers(lambda f: f.y + 150, (0, 62), lift=0.16, gap=0.034, width=52)),
                (feathers(lambda f: f.h, (-17, 92), (-34, 84), lift=0.42, gap=0.036, width=58),)),
    384: Design(windowed(halter(flat(30), 150, 44, 44), hollow(104, -258, 26, 34, tilt=0.1)), HIGH,
                (centre(24, BAND, place=FRONT), edging("window", 11, BAND)),
                (nape, lambda t, f: [t.stud(0, y, 1.2) for y in (-90, -130, -170, -210, -250, -290)])),
    385: Design(classic("square", 112, 104, 78, 36), FULL,
                (seam(waist(30, 30, 30), 26, BAND), centre(28, LACE, low=12)),
                (ruffled_straps, lambda t, f: t.tie(0, -282, 3.8, back=1, ribbons=150, width=1.3))),
    386: Design(classic("plunge", 116, 142, 98, 12), CLASSIC, (bones(86, width=3, role=STITCH, place=REAR),), (garland,)),
    387: Design(classic("sweetheart", 88, 106, 0, 0), CLASSIC,
                 (cups(70, level=-112, width=4), bones(38, width=3, role=STITCH)), (),
                (lambda t, f: [t.hang(flamenco(f) + gap, lambda v: 84 + 0.34 * v["x"], flare=0.40, fold=8, pitch=52, rows=6,
                                      swing=0.016) for gap in (0, 32, 64)],
                 lambda t, f: t.rose(-104, -402, 30, role=BAND))),
}

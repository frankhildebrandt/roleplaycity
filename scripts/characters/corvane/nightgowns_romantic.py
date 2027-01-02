"""Trims of the romantic gowns, cuts 161 to 170."""

import numpy as np

from complexion import fade
from underwear.panels import BAND, CLOTH, LACE, STITCH

from .nightgowns_work import buttons


def dirndl(w):
    """A laced bib above the waist ribbon."""
    w.frill(w.arms, .020, 11, .006, role=LACE)
    front, back = w.panels()
    front.bib(112, 290, 76, gap=26)
    front.lace_up(132, 268, 27, 5)
    front.ribbon([(-104, 292), (0, 300), (104, 292)], 15, BAND, 9)
    front.knot(-60, 298, .85)
    back.lace_up(110, 270, 24, 6)


def jabot(w):
    """Two falls of ruffles from a bow."""
    w.frill(w.arms, .055, 12, .020, tip=BAND)
    front, _ = w.panels()
    width = 42 if w.block.model.gender == "female" else 46
    for side in (-1, 1):
        front.ruffle([(side * 20, 98), (side * 24, 200), (side * 34, 372)], width, 46, CLOTH, BAND, 9)
    front.tape([(0, 96), (0, 372)], 20, CLOTH, 9)
    front.knot(0, 88, .6)


def doubled(w):
    """Scalloped piping on the upper layer."""
    front, back = w.panels()
    front.scallops(96, 2, 18)
    for y in (0, 1, 2):
        front.stud(0, 120 + 22 * y, 5, 10)
    back.knot(0, 96, .7)


def bubble(w):
    """Two fabric flowers."""
    front, _ = w.panels()
    front.flower(-64, 100, 26, 6)
    front.flower(-28, 118, 17, 5)


def godet(w):
    """Shaped darts above the swirling panels."""
    front, back = w.panels()
    front.darts(120, 300, 42)
    back.darts(140, 300, 40)
    front.knot(0, 122, .5)


def pleated(w):
    """A round yoke that holds the pleats."""
    w.layer(74 - w.v["neck"], .004, BAND, border=5)
    _, back = w.panels()
    buttons(back, 0, 20, 90, 18, 5)


def bow_back(w):
    """One large bow below the open back."""
    front, back = w.panels()
    back.knot(0, 176, 1.5)
    front.tape([(-96, 60), (96, 60)], 6, STITCH)
    front.tape([(-98, 76), (98, 76)], 6, STITCH)


def capelet(w):
    """A waved capelet tied at the throat."""
    def lift(v):
        return .004 + .014 * fade(10, 92, v["neck"]) * (1 + .35 * np.cos(.13 * v["x"]))

    w.layer(92 - w.v["neck"], lift, CLOTH, hem=BAND, border=6)
    w.frill(w.necks, .016, 13, .005, role=BAND)
    front, _ = w.panels()
    front.knot(0, 12, .62)


def quilt(w):
    """Two pockets on the patches."""
    front, _ = w.panels()
    for side in (-1, 1):
        front.patch_pocket(side * 84, 340, 84, 92, 0, BAND, CLOTH)


def ruched(w):
    """Lens shaped folds along a drawstring."""
    front, _ = w.panels()
    x = np.linspace(-1, 1, 11)
    for i, y in enumerate(range(244, 510, 22)):
        reach, half = 74 - 16 * (i % 2), 1 + 10 * (1 - x**2)
        line = y - 26 * x**2
        front.patch(np.column_stack((reach * x, line - half)), np.column_stack((reach * x, line + half)), CLOTH, 6, 5)
    front.tape([(0, 226), (0, 510)], 9, BAND, 8)
    front.knot(0, 516, .55)


TRIMS = (dirndl, jabot, doubled, bubble, godet, pleated, bow_back, capelet,
         quilt, ruched)

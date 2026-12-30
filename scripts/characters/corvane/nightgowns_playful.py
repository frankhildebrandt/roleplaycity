"""Trims of the unusual and the practical gowns, cuts 141 to 160."""

import numpy as np

from complexion import fade
from underwear.panels import BAND, CLOTH, LACE, STITCH

from .nightgowns_work import buttons, rolled, soft, stand


def dropped(w):
    """Long tucks above a low flounce."""
    front, _ = w.panels()
    front.tucks((-60, -40, -20, 0, 20, 40, 60), 116, 330, 4, STITCH, 4)
    for x in (-70, 70):
        front.knot(x, 500, .6)


def sailor(w):
    """A square collar on the back that narrows to a knot."""
    v = w.v
    bib = np.minimum(150 - v["drop"], 132 - w.side)
    lapel = 40 * fade(130, 60, v["drop"]) + 6 - v["neck"]
    w.layer(np.minimum(w.ahead * lapel + v["back"] * bib, 140 - w.side), .005, BAND, border=6)
    front, _ = w.panels()
    front.knot(0, 122, .95)


def pyjama(w):
    """A notched lapel with piping and three pockets."""
    v = w.v
    width = 16 + 44 * np.sin(np.pi * np.clip((v["drop"] + 30) / 178, 0, 1))**0.8
    notch = 5 * abs(v["drop"] - 34 - .25 * (w.side - 70)) - 5
    distance = width * w.ahead + 46 * v["back"] - v["neck"]
    w.layer(np.minimum(distance, notch + 300 * v["back"] + 900 * fade(20, 8, v["neck"])), rolled(.008, .005, 50), CLOTH, hem=BAND)
    front, _ = w.panels()
    stand(front, 0, 158, w.hem - 40, 78, 24, CLOTH)
    front.patch_pocket(68, 124, 72, 76)
    for side in (-1, 1):
        front.patch_pocket(side * 76, 366, 84, 100)


def plastron(w):
    """A starched shirt front with wing tips."""
    v = w.v
    w.frill(w.necks, .026, 8, .001, role=BAND, lift=.001)
    w.layer(soft(66 - w.side, np.minimum(300 - v["drop"], 180 - v["drop"]) + 300 * -v["back"], 20) - 400 * v["back"], .004, BAND)
    front, _ = w.panels()
    front.tucks((-54, -43, -32, -21, 21, 32, 43, 54), 30, 174, 4, STITCH, 8)
    buttons(front, 0, 24, 176, 30, 5, 10)
    front.tape([(0, 186), (0, 330)], 22, CLOTH, 5)
    buttons(front, 0, 214, 330, 44, 5, 10)
    for side in (-1, 1):
        front.patch([(side * 6, -4), (side * 34, 34)], [(side * 44, -6), (side * 36, 36)], CLOTH, 12, 3)


def tank(w):
    """One pocket on a striped vest."""
    front, _ = w.panels()
    front.patch_pocket(-62, 170, 66, 70)


def handkerchief(w):
    """Princess seams and a laced back."""
    front, back = w.panels()
    for side in (-1, 1):
        front.ribbon([(side * 92, 104), (side * 62, 196), (side * 72, 330)], 5, STITCH)
    front.knot(0, 150, .5)
    back.lace_up(172, 270, 26, 5)


def keyhole(w):
    """A bow above the opening."""
    front, _ = w.panels()
    front.knot(0, 16, .78)
    for x in (-74, -56, 56, 74):
        front.tape([(x * .8, 34), (x, 150)], 4, STITCH, 4)


def boatneck(w):
    """Three buttons on one shoulder."""
    front, _ = w.panels()
    for x in (108, 96, 84):
        front.stud(x, 6 + .1 * (108 - x), 5, 9)
    front.patch_pocket(-60, 350, 88, 96)


def lace_yoke(w):
    """A round lace yoke buttoned at the back."""
    w.layer(94 - w.v["neck"] + 6 * np.cos(.16 * w.v["x"]), .003, LACE, hem=BAND, border=5)
    _, back = w.panels()
    buttons(back, 0, 16, 180, 22, 5)


def angel(w):
    """A laced bodice with a bow behind."""
    front, back = w.panels()
    front.lace_up(124, 216, 17, 4)
    back.knot(0, 238, .9)


def nursing(w):
    """Clipped panels under a side bow."""
    front, _ = w.panels()
    for x in (-78, 78):
        front.tape([(x, 74), (x * .92, 220)], 5, STITCH)
        front.stud(x, 78, 7, 10)
    front.knot(88, 246, .8)


def pinafore(w):
    """Large buttons on both straps and a front closure."""
    front, _ = w.panels()
    stand(front, 0, 100, w.hem - 60, 70, 30, BAND)
    for x in (-96, 96):
        front.stud(x, 60, 11, 10)
    for side in (-1, 1):
        front.patch_pocket(side * 82, 380, 86, 104, 0, BAND, CLOTH)


def cowl(w):
    """Soft folds below a draped neckline."""
    w.roll(.020, .050, rear=.30, fall=1.4, edge=CLOTH)
    front, _ = w.panels()
    x = np.linspace(-1, 1, 13)
    for reach, top, deep in ((96, 70, 44), (88, 92, 52), (78, 116, 60)):
        front.tape(np.column_stack((reach * x, top + deep * (1 - x**2))), 17, CLOTH, 8)


def turtle(w):
    """A folded polo neck over fine ribs."""
    w.roll(.062, .020, rear=1, fall=.1, role=CLOTH, edge=CLOTH)
    front, back = w.panels()
    for panel in (front, back):
        for x in (-75, -50, -25, 0, 25, 50, 75):
            panel.tape([(x, 50), (x, 420)], 4, STITCH, 3)


def zipped(w):
    """A long zip between two large pockets."""
    w.points_collar(38, 16, 9)
    front, _ = w.panels()
    front.zip((0, 30), (0, w.hem - 150))
    for side in (-1, 1):
        front.patch_pocket(side * 80, 330, 96, 128, 0, BAND, CLOTH)


def kosovorotka(w):
    """A closure on one side and a cord with tassels."""
    w.frill(w.necks, .034, 8, .001, role=BAND, lift=.002)
    front, _ = w.panels()
    front.tape([(-52, 6), (-52, 210)], 34, BAND)
    front.tape([(-72, 6), (-72, 212)], 4, STITCH, 8)
    front.tape([(-32, 6), (-32, 212)], 4, STITCH, 8)
    buttons(front, -52, 26, 204, 34, 5, 11)
    for drop, x in ((470, 78), (440, 88)):
        front.tape([(82, 316), (x, drop)], 7, BAND, 12)
        front.stud(x, drop, 9, 14)


def muscle(w):
    """Sporty chevrons on both sides."""
    front, back = w.panels()
    for panel in (front, back):
        panel.chevron(150, 196, 24)
        panel.chevron(184, 230, 10, STITCH)


def djellaba(w):
    """Braid around the slit and two pocket openings."""
    front, _ = w.panels()
    for i, width in enumerate((12, 5)):
        x, low = 28 + 14 * i, 250 + 20 * i
        path = [(-x - 30, 40), (-x, 160), (-x, low), (0, low + 50), (x, low), (x, 160), (x + 30, 40)]
        front.tape(path, width, BAND if not i else STITCH)
    front.tape([(0, 136), (0, 296)], 5, STITCH)
    buttons(front, 0, 144, 250, 22, 5)
    for side in (-1, 1):
        front.tape([(side * 98, 330), (side * 98, 460)], 9, BAND)


def polo(w):
    """A knitted collar with a short placket."""
    w.points_collar(40, 22, 4)
    front, _ = w.panels()
    stand(front, 0, 30, 190, 44, 28, CLOTH)


def troyer(w):
    """A zipped stand collar on a contrasting yoke."""
    w.yoke(150, 130, BAND, .003)
    w.roll(.048, .016, fall=.2, role=BAND, edge=BAND)
    front, _ = w.panels()
    front.zip((0, 34), (0, 186))
    front.patch_pocket(62, 176, 72, 72)


TRIMS = (dropped, sailor, pyjama, plastron, tank, handkerchief, keyhole, boatneck,
         lace_yoke, angel, nursing, pinafore, cowl, turtle, zipped, kosovorotka,
         muscle, djellaba, polo, troyer)

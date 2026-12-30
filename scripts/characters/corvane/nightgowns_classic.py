"""Trims of the light gowns, the flannels and the sporty shirts, cuts 121 to 140."""

import numpy as np

from underwear.panels import BAND, CLOTH, STITCH

from .nightgowns_work import buttons, stand


def slip_gown(w):
    """Three small bows on a straight neckline."""
    front, _ = w.panels()
    front.knot(0, 100, .42)
    for x in (-86, 86):
        front.knot(x, 66, .30)


def victorian(w):
    """A yoke with pintucks, a ruffled placket and frills at neck and wrists."""
    w.yoke(118, 96, CLOTH, 0.005, hem=BAND, border=7)
    w.frill(w.necks, .034, 12, .009, role=CLOTH, tip=BAND)
    w.frill(w.arms, .040, 9, .013, role=CLOTH, tip=BAND)
    front, back = w.panels()
    front.tucks((-68, -53, -38, 38, 53, 68), 34, 112, 4, STITCH, 8)
    front.ruffle([(-19, 24), (-19, 170)], 20, 36)
    front.ruffle([(19, 24), (19, 170)], 20, 36)
    buttons(front, 0, 28, 170, 32, 5)
    back.tucks((-30, 0, 30), 30, 92, 4, STITCH, 8)


def tee(w):
    """A patch pocket on a plain jersey."""
    front, back = w.panels()
    front.patch_pocket(62, 100, 70, 78, 10)
    back.tape([(-60, 22), (60, 22)], 6, STITCH)


def boyfriend(w):
    """Shirt collar, long button stand and a back pleat."""
    w.points_collar()
    front, back = w.panels()
    stand(front, 0, 30, w.hem - 40, 74)
    front.patch_pocket(66, 104, 78, 88, 14, CLOTH, CLOTH)
    back.tape([(-96, 78), (96, 78)], 5, STITCH)
    back.tucks((-9, 9), 80, 300, 5, STITCH)


def farmer(w):
    """A framed slit with a loose lace."""
    front, _ = w.panels()
    for i, x in enumerate((24, 42)):
        for side in (-1, 1):
            front.tape([(side * (x + 15), 24), (side * x, 88), (side * x, 176)], 10 - 4 * i, BAND if i else STITCH)
    front.tape([(-45, 178), (45, 178)], 10, BAND)
    front.ribbon([(-8, 58), (6, 92), (-7, 126), (0, 150)], 5, BAND, 9)
    for x, y in ((-10, 58), (10, 58), (-9, 92), (9, 92)):
        front.stud(x, y, 4, 9)


def grandad(w):
    """A short stand collar over a half placket."""
    w.frill(w.necks, .022, 8, .001, role=BAND, lift=.001)
    front, back = w.panels()
    stand(front, 0, 22, 236, 46, 28, BAND)
    front.tape([(-14, 238), (14, 238)], 7, STITCH, 8)
    back.tape([(-96, 72), (96, 72)], 5, STITCH)


def babydoll(w):
    """Gathered cups above a ribbon."""
    front, back = w.panels()
    front.ribbon([(-98, 214), (0, 208), (98, 214)], 15)
    front.knot(0, 208, .75)
    for x in (-78, -62, -46, 46, 62, 78):
        front.tape([(x, 150), (x * .97, 204)], 3, STITCH, 4)
    back.ribbon([(-92, 214), (0, 214), (92, 214)], 15)


def smocked(w):
    """Rows of elastic thread under a wide flounce."""
    w.frill(w.necks, .058, 26, .016, stand=0, tip=BAND)
    front, back = w.panels()
    for panel in (front, back):
        for y in range(150, 212, 12):
            panel.tape([(-108, y), (0, y + 2), (108, y)], 5, STITCH, 3)
    front.knot(0, 122, .5)


def prairie(w):
    """Shoulder ruffles that meet at the waistband."""
    w.frill(w.arms, .026, 11, .009, tip=BAND)
    front, back = w.panels()
    for side in (-1, 1):
        front.ruffle([(side * 82, 62), (side * 76, 140), (side * 40, 244)], 34, 26, CLOTH, BAND)
        back.ruffle([(side * 84, 74), (side * 66, 150), (side * 36, 244)], 34, 26, CLOTH, BAND)
    front.tape([(-100, 250), (0, 252), (100, 250)], 13, BAND)
    buttons(front, 0, 112, 240, 26, 5)


def racer(w):
    """A seam down the racer back."""
    _, back = w.panels()
    back.tape([(0, 62), (0, 300)], 5, STITCH)


def flannel(w):
    """A contrasting yoke with a round collar."""
    w.yoke(112, 104, BAND, 0.004)
    w.round_collar(52, role=CLOTH)
    w.frill(w.arms, .022, 9, .006, role=BAND)
    front, _ = w.panels()
    stand(front, 0, 24, 330, 50, 26, CLOTH)


def raglan(w):
    """Three printed bars."""
    front, _ = w.panels()
    for y in (120, 150, 180):
        front.tape([(-52, y), (52, y - 16)], 12, BAND)


def henley(w):
    """A button placket without a collar."""
    front, _ = w.panels()
    stand(front, 0, 26, 168, 34, 32, CLOTH)
    front.tape([(-16, 170), (16, 170)], 6, STITCH, 8)


def halter(w):
    """Straps that end in a bow at the nape."""
    w.nape()
    front, back = w.panels()
    for x in (-42, -21, 0, 21, 42):
        front.tape([(x * .9, 34), (x * 1.8, 186)], 4, STITCH, 4)
    back.knot(0, 214, .85)


def toga(w):
    """A deep flounce along the single shoulder."""
    w.frill(w.necks, .070, 20, .016, stand=0, tip=BAND)
    front, _ = w.panels()
    front.flower(92, 6, 26, 7)


def wrapped(w):
    """A crossed front tied at the side."""
    front, _ = w.panels()
    front.ribbon([(2, 156), (-56, 262)], 6, STITCH)
    front.knot(-74, 262, 1.0)
    front.tape([(-74, 280), (-80, w.hem - 130)], 7, STITCH, 5)


def flutter(w):
    """An inset front panel under a small bow."""
    front, _ = w.panels()
    front.tape([(-80, 197), (80, 197)], 11)
    front.knot(0, 140, .5)
    for x in (-34, 34):
        front.tape([(x, 206), (x * 2.2, w.hem - 90)], 4, STITCH, 4)


def tied(w):
    """Bows on both straps."""
    front, back = w.panels()
    for x in (-90, 90):
        front.knot(x, 30, .72)
    front.ribbon([(-88, 96), (0, 100), (88, 96)], 5, STITCH)
    back.ribbon([(-88, 110), (0, 114), (88, 110)], 5, STITCH)


def yukata(w):
    """An overlapping front and a flat knot on the sash."""
    front, back = w.panels()
    front.tape([(-52, 390), (-60, w.hem - 60)], 26, BAND, 5)
    back.patch([(-52, 288), (-52, 374)], [(52, 288), (52, 374)], BAND, 16, 5)
    back.tape([(0, 286), (0, 376)], 20, STITCH, 20)


def hooded(w):
    """A lowered hood with cords and a pouch."""
    w.roll(.034, .030, rear=1.9, fall=1.1)
    front, _ = w.panels()
    front.cords()
    a = np.array([(-62, 318), (-88, 400), (-88, 452)])
    front.patch(a, a * [-1, 1], CLOTH, 7, 9)
    for side in (-1, 1):
        front.tape(a * [side, 1], 9, BAND, 11)
    front.tape([(-62, 318), (62, 318)], 5, STITCH, 10)


TRIMS = (slip_gown, victorian, tee, boyfriend, farmer, grandad, babydoll, smocked,
         prairie, racer, flannel, raglan, henley, halter, toga, wrapped,
         flutter, tied, yukata, hooded)

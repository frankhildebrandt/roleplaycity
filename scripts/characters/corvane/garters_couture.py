"""Draft the suspender belts 296-307 on the same full briefs."""

import numpy as np

from corvane.garters_belts import above, below, edged, front, rear, ribs, side, straps, within
from underwear.panels import BAND, CLOTH, STITCH


def sash(piece, trim):
    """Wrap a wide sash around the waist and tie it at the side."""
    belt = trim.panel(below(116, lambda v: -0.10 * v["x"]), above(58, lambda v: 0.16 * v["x"]), role=CLOTH)
    for lift, start in ((3.6, 84), (4.8, 62)):
        trim.band(lambda v: v["y"] - start + 0.34 * v["x"], 25, front, lift=lift)
    trim.tie(84, 46, 3.0, ribbons=120, depth=0.4, lift=5)
    straps(trim, belt, 40, 120)


def cummerbund(piece, trim):
    """Fold a cummerbund above a pleated front with two rows of studs."""
    for x in (10, 20, 30, 40):
        v = piece.values
        piece.seam(side(v) - x + 300 * v["back"], 2)
    for i, height in enumerate((66, 80, 94, 108)):
        fold = trim.band(lambda v: v["y"] - height, 18, lift=2.2 + 1.1 * i)
        belt = belt if i else fold
    trim.buttons(*((x, y) for x in (-52, 52) for y in (42, 18, -6)), lift=1)
    straps(trim, belt, 30, 85, 145)


def sailor(piece, trim):
    """Button a broad fall front to the waistband of short drawers."""
    belt = trim.panel(below(108), above(82))
    edge = lambda v: 74 - 0.12 * (v["y"] - 40) - side(v)
    hem = above(-34)
    trim.panel(below(100), hem, edge, front, role=CLOTH, lift=4.2,
               details=lambda panel: panel.seam(np.minimum(edge(panel.values), hem(panel.values)) - 8, 3))
    trim.buttons(*((x, y) for x in (-55, 55) for y in (88, 58, 28)), lift=4.2)
    straps(trim, belt, 62, 125)


def waistcoat(piece, trim):
    """End a buttoned belt in the two points of a waistcoat, with welt pockets and a cinch behind."""
    def points(v):
        ahead = 1.15 * abs(side(v) - 38) - 18 * np.exp(-(side(v) / 22)**2)
        return np.minimum(ahead, 62) * (1 - v["back"]) + 52 * v["back"]
    edge = above(-8, points)
    belt = trim.panel(below(114), edge, role=CLOTH, details=edged(edge, 6, BAND))
    trim.buttons((0, 98), (0, 74), (0, 50))
    trim.band(lambda v: v["y"] - 76 - 0.16 * side(v), 9, within(lambda v: side(v) - 74, 26), front, lift=3.6)
    trim.band(lambda v: v["y"] - 84, 13, rear, lift=3.6)
    trim.ring(0, 84, 22, back=True, lift=5)
    straps(trim, belt, 60, 120, width=14)


def athletic(piece, trim):
    """Set a broad striped waistband above a front with crossing facings."""
    stripe = -7
    for depth in (11, 22, 33):
        piece.cut(piece.values["rise"] - depth - 2.5, stripe, BAND)
        piece.cut(piece.values["rise"] - depth + 2.5, BAND, stripe)
        piece.material[piece.material == stripe] = STITCH
    trim.band(lambda v: v["x"], 11, below(52), above(8), front, lift=2)
    for hand in (-1, 1):
        trim.band(lambda v: 0.8 * (hand * v["x"] - 0.55 * (14 - v["y"])), 11, below(14), above(-70), front, lift=2.6)
    belt = below(90), above(56)
    straps(trim, belt, 58, 122, width=19, slider=0.42)


def peplum(piece, trim):
    """Flare a short skirt from a narrow belt."""
    belt = trim.panel(below(110), above(84))
    trim.flounce(piece.values["y"] - 86, 88, flare=0.42, fold=9, pitch=58, rows=7)
    trim.buttons((-12, 97), (12, 97), scale=1)
    straps(trim, belt, 42, 110)


def aprons(piece, trim):
    """Join a front and a back panel over the open hip with three toggled cords."""
    def rounded(v, inside):
        reach = np.maximum(0, 40 - inside)
        fall = np.maximum(0, 26 - v["y"])
        return 40 - np.hypot(reach, fall)
    ahead = lambda v: rounded(v, 2.6 * (56 - v["turn"]))
    behind = lambda v: rounded(v, 2.6 * (v["turn"] - 116))
    for height in (96, 68, 40):
        trim.band(lambda v: v["y"] - height, 5, within(lambda v: v["turn"] - 86, 40), lift=1.8, role=STITCH, elastic=0.0012)
    belts = [trim.panel(below(112), field, role=CLOTH, lift=3.2, details=edged(field, 8, BAND)) for field in (ahead, behind)]
    straps(trim, belts[0], 34)
    straps(trim, belts[1], 146)


def low_back(piece, trim):
    """Follow a high front down to a deep point behind and tie it there."""
    def piping(panel):
        for depth in (10, 37):
            panel.seam(panel.values["rise"] - depth, 3)
    belt = trim.panel(lambda v: v["rise"], lambda v: 47 - v["rise"], details=piping)
    trim.tie(0, 20, 2.6, ribbons=110, back=True)
    straps(trim, belt, 45, 128)


def lattice(piece, trim):
    """Lay a lattice of satin ribbons over the briefs and let every upright run on as a strap."""
    turns = 28, 72, 128
    for height in (98, 58, 18):
        trim.band(lambda v: v["y"] - height, 10, lift=2)
    for turn in turns:
        belt = trim.band(lambda v: 1.7 * (v["turn"] - turn), 11, below(103), above(13), lift=3.4)
        straps(trim, belt, turn, slider=0)
    for hand in (-1, 1):
        trim.tie(hand * 53, 18, 1.5, lift=4.4)


def suspended(piece, trim):
    """Hang the briefs and four long straps from a slim cord at the waist."""
    cord = trim.band(lambda v: v["y"] - 120, 11, lift=3)
    for facing in (front, rear):
        trim.band(lambda v: v["x"], 15, below(118), above(44), facing, lift=2)
    trim.ring(0, 118, 24, lift=4)
    straps(trim, cord, 42, 130, width=15, slider=0.2)


def swiss(piece, trim):
    """Point a boned waist up and down and lace it in front."""
    def peak(v):
        return np.exp(-(side(v) / 46)**2) * (1 - v["back"])
    gap = lambda v: side(v) - 15 + 400 * v["back"]
    bones = ribs(44, 78, 114, lean=-0.16, width=4)
    belt = trim.panel(below(100, lambda v: 26 * peak(v)), above(42, lambda v: -48 * peak(v)), gap, details=bones)
    for middle in (12, 36, 60, 84, 108):
        for lean in (-1, 1):
            trim.band(lambda v: v["y"] - middle - 0.6 * lean * v["x"], 4.5, lambda v: 20 - side(v), front,
                      lift=3 + 0.6 * lean, role=STITCH, elastic=0.0009)
    trim.tie(0, 118, 1.6, ribbons=70, lift=4)
    straps(trim, belt, 45, 85, 145)


def flapper(piece, trim):
    """Fold a belt into deco chevrons and hang a long fringe from its lowest edge."""
    def chevron(v):
        return 0.55 * np.minimum(side(v), 84)
    edge = above(6, chevron)
    belt = trim.panel(below(102), edge, details=edged(edge, 7))
    for height in (30, 50):
        trim.band(lambda v: v["y"] - height - chevron(v), 7, below(102), lift=3.4, role=CLOTH)
    v = piece.values
    trim.fringe(v["y"] - 9 - chevron(v), 74)
    straps(trim, belt, 48, 118)


BELTS = {
    296: sash, 297: cummerbund, 298: sailor, 299: waistcoat, 300: athletic, 301: peplum, 302: aprons,
    303: low_back, 304: lattice, 305: suspended, 306: swiss, 307: flapper,
}

"""Finish the tops 276-287, each in the idea of the suspender belt it is sold with."""

import numpy as np

from corvane.garters_belts import above, below, edged, front, rear, ribs, side, within
from corvane.garters_bodices import bridge, track
from corvane.garters_tops import raised
from underwear import ties
from underwear.panels import BAND, CLOTH, STITCH


def wrapped(piece, trim):
    """Wrap one front over the other and tie the sash at the side."""
    over = lambda v: 0.72 * (v["x"] - np.minimum((v["y"] + 128) / 1.35, 80))
    trim.panel(raised, over, front, role=CLOTH, lift=2.2, details=edged(over, 9, BAND))
    for lift, start in ((3.4, 178), (4.4, 198)):
        trim.band(lambda v: v["y"] + start + 0.10 * v["x"], 23, raised, lift=lift)
    trim.tie(-82, -186, 2.4, ribbons=90, depth=0.4, lift=5)


def tuxedo(piece, trim):
    """Pleat a bib below a stand-up collar and tie a bow at the throat."""
    bib = lambda v: 60 - side(v) - np.maximum(0, -150 - v["y"]) * 0.8

    def pleats(panel):
        for x in (14, 26, 38, 50):
            panel.seam(side(panel.values) - x, 2)
    trim.panel(raised, bib, above(-196), front, role=CLOTH, lift=2, details=pleats)
    trim.panel(lambda v: v["neck"] - 1, lambda v: 17 - v["neck"], lift=3)
    trim.tie(0, 6, 1.9, lift=5)
    trim.buttons((0, -52), (0, -86), (0, -120), (0, -154), scale=0.7, lift=2)


def sailor(piece, trim):
    """Lay a striped sailor collar over the shoulders and knot it in front."""
    def collar(v):
        ahead = 30 - v["neck"]
        behind = np.minimum(v["y"] + 122, 104 - side(v))
        return ahead + v["back"] * (behind - ahead)

    def stripes(panel):
        for depth in (7, 14):
            panel.seam(collar(panel.values) - depth, 2.5)
    trim.panel(lambda v: v["neck"], lambda v: v["arm"] - 3, collar, role=BAND, lift=3, details=stripes)
    trim.tie(0, -134, 2.3, ribbons=80, lift=4)
    trim.buttons((-52, -168), (52, -168), (-52, -190), (52, -190), lift=1)


def waistcoat(piece, trim):
    """Button a deep front, set two welt pockets and cinch the back."""
    piece.seam(side(piece.values) - 76 - 0.10 * (piece.values["y"] + 130) + 300 * piece.values["back"], 2.5)
    trim.buttons((0, -178), (0, -196), (0, -214), scale=0.9, lift=1)
    trim.band(lambda v: v["y"] + 196 - 0.16 * side(v), 9, within(lambda v: side(v) - 84, 24), front, lift=1.8)
    trim.band(lambda v: v["y"] + 196, 14, rear, raised, lift=2)
    trim.metal(*trim.place(0, -196, True, 3.4), (24, 22))
    trim.panel(raised, lambda v: 20 - v["neck"], front, above(-150), role=CLOTH, lift=2)


def singlet(piece, trim):
    """Stripe the broad waistband of a racing singlet and set darker sides into it."""
    stripe = -7
    for depth in (11, 22, 33):
        piece.cut(piece.values["hem"] - depth - 2.5, stripe, BAND)
        piece.cut(piece.values["hem"] - depth + 2.5, BAND, stripe)
        piece.material[piece.material == stripe] = STITCH
    v = piece.values
    piece.cut(76 + 0.0052 * (v["y"] + 195)**2 - side(v), BAND)


def winged(piece, trim):
    """Set flared ruffles into the straps and a short peplum below the band."""
    v = piece.values
    trim.flounce(v["arm"] - 4, 46, keep=v["y"] > -84, out=0.9, flare=0.5, fold=5, pitch=30, rows=6)
    trim.flounce(v["hem"] - 6, 52, flare=0.40, fold=7, pitch=48, rows=6)
    trim.tie(0, -88, 1.3, ribbons=40, lift=1)


def mandarin(piece, trim):
    """Close a slanted front with toggles below a small stand-up collar and open a drop behind."""
    opening = lambda v: v["y"] + 26 + 0.0052 * np.maximum(v["x"], 0)**2 + 3 * np.minimum(v["x"], 0)
    trim.panel(lambda v: v["neck"] - 1, lambda v: 16 - v["neck"], lift=2.6)
    piece.seam(opening(piece.values) - 300 * piece.values["back"], 5, BAND)
    for x, y in ((12, -27), (58, -44), (92, -71)):
        trim.band(lambda v: v["y"] - y - 0.009 * x * (v["x"] - x), 6, within(lambda v: v["x"] - x, 19), front, lift=2)
        trim.buttons((x, y), scale=0.7, lift=2)
    v = piece.values
    v["window"] = np.hypot(v["x"] * 0.9, 0.55 * (v["y"] + 74)) - 27 + 300 * (1 - v["back"])
    piece.cut(v["window"], -1)
    piece.binding(piece.values["window"], 6, BAND)


def low_back(piece, trim):
    """Pipe a straight boat neck and tie the deep back at its point."""
    for depth in (16, 24):
        piece.seam(piece.values["neck"] - depth + 300 * piece.values["back"], 2.5)
    trim.tie(0, -188, 2.6, ribbons=100, back=True, lift=1)
    v = piece.values
    piece.seam(side(v) - 70 - 0.25 * (v["y"] + 130) + 300 * v["back"], 3)


def lattice(piece, trim):
    """Cross ribbons over a strapless top and let its uprights run on as straps."""
    for height in (-118, -156, -194):
        trim.band(lambda v: v["y"] - height, 10, raised, lift=2)
    for start, lean in ((34, 0.5), (100, 0)):
        line = lambda v: side(v) - start - lean * np.maximum(0, v["y"] + 90)
        trim.band(line, 11, lambda v: v["hem"] - 2, lambda v: v["neck"] + 6, lift=3.2)
        bridge(piece, *track(line, 11), lambda v: v["y"] + 118)
    for hand in (-1, 1):
        trim.tie(hand * 98, -78, 1.5, lift=4)


def suspended(piece, trim):
    """Hang a strapless top from one upright strap that parts below the throat and ties at the nape."""
    bridge(piece, *track(lambda v: v["x"], 15), below(-30), above(-110), front, role=CLOTH)
    bridge(piece, *track(lambda v: 0.72 * (side(v) - (v["y"] + 38)), 13), above(-38), below(22), front, role=CLOTH)
    bridge(piece, *track(lambda v: side(v) - 57, 14), above(16), front, role=CLOTH)
    bridge(piece, *(lambda v, i=i: ties.strap(side(v), v["y"], 50, 64)[i] for i in (0, 1)), rear, above(4),
           role=CLOTH)
    trim.ring(0, -34, 24, lift=1.6)
    ties.bow(trim)


def swiss(piece, trim):
    """Lace a pointed bodice below a gathered chemise with a ruffled neckline."""
    peak = lambda v: np.exp(-(side(v) / 46)**2) * (1 - v["back"])
    gap = lambda v: side(v) - 14 + 400 * v["back"]
    top = below(-176, lambda v: 24 * peak(v))
    trim.panel(top, lambda v: v["hem"] - 1, gap, details=ribs(40, 76, 112, lean=-0.1, width=4), lift=3)
    for middle in (-170, -198, -226):
        for lean in (-1, 1):
            trim.band(lambda v: v["y"] - middle - 0.6 * lean * v["x"], 4.5, lambda v: 20 - side(v), front,
                      lift=3.4 + 0.6 * lean, role=STITCH, elastic=0.0009)
    trim.band(lambda v: side(v) - 110, 14, above(-200), lambda v: v["arm"] - 6, lift=2)
    v = piece.values
    trim.flounce(v["neck"] - 3, 26, keep=v["y"] < -30, flare=0.35, fold=4, pitch=26, step=0.006, rows=3)
    trim.tie(0, -148, 1.5, ribbons=60, lift=4)


def flapper(piece, trim):
    """Lay deco chevrons over a loose bodice and hang a long fringe from the lowest."""
    chevron = lambda v: 0.42 * np.minimum(side(v), 100)
    for height in (-140, -160, -180):
        trim.band(lambda v: v["y"] - height - chevron(v), 8, raised, lift=2.4)
    v = piece.values
    trim.fringe(v["y"] + 186 - chevron(v), 72)


BLOUSES = {
    276: wrapped, 277: tuxedo, 278: sailor, 279: waistcoat, 280: singlet, 281: winged, 282: mandarin,
    283: low_back, 284: lattice, 285: suspended, 286: swiss, 287: flapper,
}

"""Draft the tops of sets 11 to 19. Each one carries its ornament in the cut."""

import numpy as np

from corvane.lace_notions import bow, crossings, ellipse, fold, motif, pearls, spokes
from corvane.lace_pattern import (above, ahead, armhole, below, both, bridge, classic, front, hole, level, line,
                                  panel, rear, refine, scoop, top)
from underwear.atelier import throat
from underwear.flounces import Trim
from underwear.panels import BAND, CLOTH, LACE, STITCH


def pinafore(piece, block):
    """Bib front between straps that carry one long ruffle from the hem over the shoulder to the back."""
    top(piece, block, neck=both(scoop(66, 66, 6), scoop(66, 118, 6)), arm=armhole(104, power=2.6), hem=level(218),
        bind=(9, LACE), band=(18, BAND))
    seam = lambda v: 88 + 14 * v["back"] - v["a"]
    refine(piece, seam)
    trim, v = Trim(piece, block), piece.values
    trim.flounce(seam(v), 40, keep=v["y"] > -196, out=0.92, flare=0.42, fold=4.5, pitch=26)
    line(piece, seam, 4, BAND)
    return trim


def crossed(piece, block):
    """Plunge top that hangs together with a second band through crossed ribbons."""
    neck, arm = classic("plunge", 132, 128, 98, 20, 280, 15, 9)
    top(piece, block, neck=neck, arm=arm, hem=level(280), bind=(8, BAND), band=(15, BAND), step=9)
    bridge(piece, (lambda v: v["y"] + 188, lambda v: -262 - v["y"]), crossings(-266, -184), 11)
    line(piece, lambda v: v["y"] + 181, 11, BAND)
    line(piece, lambda v: v["a"] - 30 - 0.72 * (v["y"] + 176), 3, within=(front, above(-174)))


def tulip(piece, block):
    """Two broad petals cross over the breastbone and close like a tulip."""
    shell = lambda v, side: ellipse(side * v["x"], v["y"], 48, -158, 108, 92, -14)
    strap = lambda v: np.minimum(v["a"] - 96, v["y"] + 175)
    cups = lambda v: np.maximum.reduce((shell(v, 1), shell(v, -1), strap(v), -150 - v["y"]))
    top(piece, block, neck=both(cups, scoop(96, 112, 60)), arm=armhole(119),
        hem=level(200, lambda v: -(1 - v["back"]) * 54 * np.sqrt(np.maximum(0, 1 - (v["a"] / 118)**2))),
        bind=(5, BAND), band=(5, BAND), step=8)
    over = (front, lambda v: v["neck"] - 6, lambda v: v["hem"] - 6, lambda v: 60 - v["x"])
    line(piece, lambda v: shell(v, 1), 7, BAND, within=over, step=7)
    line(piece, lambda v: shell(v, 1) - 30, 2, within=over)
    line(piece, lambda v: shell(v, -1) - 30, 2, within=(front, lambda v: v["x"] + 60, lambda v: -shell(v, 1) - 5))


def wings(v):
    """Draw a butterfly between the shoulder blades."""
    a, y = v["a"], v["y"]
    return np.maximum.reduce((ellipse(a, y, 60, -54, 68, 40, 32), ellipse(a, y, 44, -130, 52, 42, -30),
                              np.minimum.reduce((9 - a, y + 190, -8 - y))))


def butterfly(piece, block):
    """High plain front. The whole back is a butterfly held by straps and a narrow band."""
    inner = lambda v: np.maximum.reduce((wings(v), np.minimum(v["a"] - 82, v["y"] + 78), -176 - v["y"]))
    outer = lambda v: np.maximum.reduce((wings(v), np.minimum(112 - v["a"], v["y"] + 78), -170 - v["y"]))
    top(piece, block, neck=both(scoop(82, 46, 60), inner), arm=both(armhole(112), outer), hem=level(204),
        bind=(4, STITCH), band=(13, BAND), step=7)
    line(piece, lambda v: v["a"] - 5, 4, BAND, within=(rear, above(-168)), step=7)
    panel(piece, ahead(lambda v: 8 - wings(v), 1), LACE)
    panel(piece, ahead(lambda v: 104 + 0.10 * (v["y"] + 130) - v["a"]), LACE)


def vintage(piece, block):
    """Full longline of the fifties with lace cups, darts, bones and hooks at the back."""
    neck, arm = classic("longline", 70, 104, 92, 36, 288, 29, 6)
    top(piece, block, neck=neck, arm=arm, hem=level(288, lambda v: 0.10 * v["a"]), bind=(12, LACE), band=(11, BAND))
    ring = lambda v: np.hypot(v["a"] - 77, 0.94 * (v["y"] + 116))
    line(piece, lambda v: ring(v) - 66, 5, BAND, within=(front, below(-70)), step=7)
    for dart in spokes(lambda v: v["a"] - 77, lambda v: v["y"] + 108, (-34, 0, 34)):
        line(piece, dart, 3, BAND, within=(front, below(-127), lambda v: 63 - ring(v)))
    line(piece, lambda v: v["y"] + 108, 4, BAND, within=(front, lambda v: 63 - ring(v)))
    panel(piece, ahead(lambda v: np.maximum(ring(v) - 63, -108 - v["y"])), LACE)
    for start in (46, 92):
        line(piece, lambda v: v["a"] - start - 0.10 * (v["y"] + 180), 5, BAND,
             within=(front, below(-130), lambda v: ring(v) - 69))
    line(piece, lambda v: v["a"] - 9, 2.5, within=(rear,))
    trim = Trim(piece, block)
    pearls(trim, [(0, y) for y in range(-126, -276, -24)], 0.8, back=True)
    return trim


def collar(piece, block):
    """Publish the distance to the edge that the torso shares with the head."""
    piece.values["y"] = 1000 * (piece.points[:, 1] - block.shoulder)
    piece.values["throat"] = throat(piece)


def collared(piece, block):
    """Sleeveless front under a high lace collar, with pintucks and a wide open back."""
    collar(piece, block)
    neck = lambda v: v["throat"] - 5
    cutaway = armhole(92, power=1.6)
    top(piece, block, neck=neck, arm=lambda v: np.maximum(cutaway(v), 12 - v["throat"]), hem=level(236),
        bind=(25, LACE), band=(16, LACE))
    hole(piece, lambda v: np.hypot(np.maximum(0, v["a"] - 26), np.maximum(0, abs(v["y"] + 74) - 58)) - 32
         + 400 * (1 - v["back"]), 6, BAND)
    for start in (8, 20, 32, 44):
        line(piece, lambda v: v["a"] - start, 1.8, within=(front,))
    line(piece, lambda v: v["a"] - 54, 4, BAND, within=(front,))
    trim = Trim(piece, block)
    motif(trim, 0, -4, bow(), 1.0)
    return trim


def tiers(piece, block):
    """Three wide lace bands with waved edges, joined by satin ribbons."""
    wave = lambda v: 8 * abs(np.cos(np.pi * v["u"] / 68))
    neck = lambda v: np.maximum(-86 + wave(v) - v["y"], np.minimum(v["a"] - 96, v["y"] + 130))
    top(piece, block, neck=neck, arm=armhole(136), hem=level(282, lambda v: 7 - wave(v)), bind=(4, BAND), band=(4, BAND))
    ribbons = [lambda v, u=u: v["u"] - u for u in range(0, 409, 102)]
    for middle in (-184, -232):
        below, above = (lambda v: v["y"] - middle - 13 + wave(v)), (lambda v: middle - 13 + wave(v) - v["y"])
        for edge in (below, above):
            refine(piece, edge)
        bridge(piece, (below, above), ribbons, 11)
    piece.material[piece.material == CLOTH] = LACE


def picot(piece, block):
    """Racerback with upright picot frills on both sides of the front."""
    neck, arm = classic("racer", 58, 26, 74, 46, 222, 24, 9)
    rows = (16, 36, 56)
    top(piece, block, neck=neck, arm=arm, hem=level(222), bind=(7, BAND), band=(20, BAND))
    seams = [lambda v, row=row: row + 0.10 * (v["y"] + 200) - v["a"] for row in rows]
    for seam in seams:
        refine(piece, seam)
    trim, v = Trim(piece, block), piece.values
    for seam in seams:
        trim.flounce(seam(v), 15, keep=(v["back"] < 0.3) & (v["y"] < -56) & (v["neck"] > 5) & (v["hem"] > 22),
                     out=1, flare=0.75, fold=2, pitch=12, rows=3, role=LACE, step=0.004, taper=0.01)
    for seam in seams:
        line(piece, seam, 3, BAND, within=(front,))
    return trim


def lozenges(piece, block):
    """Square neck and a midriff with a row of diamond windows."""
    top(piece, block, neck=scoop(92, 74, 5), arm=armhole(112), hem=level(276), bind=(6, BAND), band=(14, BAND))
    diamond = lambda v: (fold(v["u"], 68) / 24 + abs(v["y"] + 224) / 26 - 1) * 16
    hole(piece, diamond, 4, BAND, 6)
    line(piece, lambda v: v["y"] + 184, 6, BAND)
    line(piece, lambda v: v["a"] - 76, 3, within=(front, above(-183)))


DRAFTS = (pinafore, crossed, tulip, butterfly, vintage, collared, tiers, picot, lozenges)

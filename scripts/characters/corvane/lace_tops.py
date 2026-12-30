"""Draft the tops of sets 1 to 10. Each one carries its ornament in the cut."""

import numpy as np

from complexion import fade
from corvane.lace_notions import (blossom, bow, boxes, edging, ellipse, leaf, motif, pearls, rays, spokes, swell,
                                  threaded)
from corvane.lace_pattern import (ahead, armhole, below, both, classic, clear, crease, front, hole, level, line,
                                  panel, rear, refine, relief, scoop, top, vee)
from underwear import ties
from underwear.flounces import Trim
from underwear.panels import BAND, LACE, STITCH


def lashes(piece, block):
    """Triangle bralette with a deep V on both sides and eyelash lace along every edge."""
    top(piece, block, neck=both(vee(92, 128, 0.80), vee(92, 158, 0.55)), arm=armhole(107, power=1.25),
        hem=level(202), bind=(9, LACE), band=(17, LACE))
    trim, v = Trim(piece, block), piece.values
    edging(trim, v["neck"] - 1, 13, "lash", pitch=9, keep=v["y"] < 0)
    edging(trim, v["hem"] - 1, 15, "lash", pitch=9)
    return trim


PETALS = ((0.0, 24), (0.62, 78), (1.0, 128))


def petals(v):
    """Return the depth inside the inner, middle and outer petal of a cup."""
    a, y = v["a"], v["y"]
    return (ellipse(a, y, 31, -132, 33, 62, 12), ellipse(a, y, 80, -128, 36, 72), ellipse(a, y, 127, -135, 32, 56, -10))


def magnolia(piece, block):
    """Strapless cups made of three overlapping petals each."""
    flower = lambda v: np.maximum(np.maximum.reduce(petals(v)), -122 - v["y"])
    top(piece, block, neck=both(flower, lambda v: -124 - v["y"]), arm=lambda v: 179 - v["a"], hem=level(206),
        bind=(4, STITCH), band=(15, BAND), step=7)
    relief(piece, lambda v: (1 - v["back"]) * (4.5 * swell(petals(v)[1], 16) + 2.0 * swell(petals(v)[0], 14)
                                                + 2.0 * swell(petals(v)[2], 14)), 9)
    line(piece, lambda v: petals(v)[1], 3, BAND, within=(front, lambda v: v["neck"] - 5), step=7)
    for index in (0, 2):
        line(piece, lambda v: petals(v)[index], 2.5, within=(front, lambda v: v["neck"] - 5,
                                                               lambda v: -petals(v)[1] - 1.5), step=7)


IVY = ((-112, 52, 118), (-70, 50, 62), (-34, 56, 122), (6, 52, 68), (44, 54, 126))


def spray(piece, x, y):
    """Sew three veined leaves onto the front, spread out from one stem."""
    for turn in (165, 235, 305):
        c, s = np.cos(np.radians(turn)), np.sin(np.radians(turn))
        shape = lambda v: leaf(v["x"], v["y"], x + 7 * c, y + 7 * s, 46, 24, turn)
        line(piece, lambda v: c * (v["y"] - y) - s * (v["x"] - x), 2.2,
             within=(front, lambda v: shape(v) - 1, lambda v: c * (v["x"] - x) + s * (v["y"] - y) - 10), step=12)
        panel(piece, ahead(lambda v: -shape(v)), BAND, 9, 12)


def ivy(piece, block):
    """One-shoulder top whose slanted edge grows out into ivy leaves."""
    edge = lambda x: np.maximum(0.62 * x - 84, -112)
    leaves = lambda v: np.maximum.reduce([leaf(v["x"], v["y"], x, edge(x) - 13, size, 27, turn)
                                          for x, size, turn in IVY]) - 400 * v["back"]
    plain = lambda v: np.maximum(v["x"] - clear(62, v), edge(v["x"]) - v["y"])
    top(piece, block, neck=lambda v: np.maximum(plain(v), leaves(v)), arm=armhole(118), hem=level(214),
        bind=(2.5, STITCH), band=(12, BAND), step=11, detail=14)
    panel(piece, lambda v: 1.5 - leaves(v), LACE, 10, 14)
    line(piece, lambda v: plain(v) - 3, 4, BAND, within=(front,))
    spray(piece, 100, -128)


def fan(piece, block):
    """Bandeau shaped like an open fan, pleated out of the centre of the underbust."""
    radius = lambda v: np.hypot(v["a"], v["y"] + 222)
    turn = lambda v: np.arctan2(v["x"], v["y"] + 222)
    paper = lambda v: 172 + 7 * np.cos(24 * turn(v)) - radius(v)
    strap = lambda v: np.minimum(v["a"] - 98, v["y"] + 160)
    opened = lambda v: np.maximum(np.maximum(paper(v), strap(v)), -132 - v["y"])
    behind = lambda v: np.maximum(strap(v), -128 - v["y"])
    top(piece, block, neck=both(opened, behind), arm=armhole(110), hem=level(207), band=(13, BAND), step=7)
    pleats = lambda v: (1 - v["back"]) * fade(30, 90, radius(v)) * fade(174, 150, radius(v)) * fade(20, 90, v["y"] + 222)
    centre = (lambda v: v["x"], lambda v: v["y"] + 222)
    crease(piece, ahead(lambda v: radius(v) - 170), spokes(*centre, np.arange(-67.5, 68, 7.5)),
           spokes(*centre, np.arange(-67.5, 68, 15)))
    relief(piece, lambda v: 2.6 * pleats(v) * (1 + np.cos(24 * turn(v))))
    panel(piece, ahead(lambda v: radius(v) - 44), BAND, 6)


STEPS = ((22, -58), (48, -76), (82, -94), (400, -122))


def sunburst(piece, block):
    """Longline with a stepped neckline and wedges that fan out from the underbust like an Art Deco sun."""
    strap = lambda v: v["a"] - 103
    stepped = lambda v: np.maximum(boxes(v["a"], v["y"], STEPS), strap(v))
    top(piece, block, neck=both(stepped, scoop(103, 132, 8)), arm=armhole(123),
        hem=level(224, lambda v: -46 * np.maximum(0, 1 - v["a"] / 95) * (1 - v["back"])),
        bind=(4, BAND), band=(9, BAND), step=7)
    sun = lambda v: np.hypot(v["x"], v["y"] + 208)
    beam = lambda v: np.maximum(rays(v["x"], v["y"] + 208, 10), 34 - sun(v))
    panel(piece, ahead(lambda v: np.maximum(beam(v), sun(v) - 142)), BAND)
    line(piece, lambda v: sun(v) - 30, 3, BAND, within=(front,), step=6)


def yoke(piece, block):
    """High round neck with a pointed lace yoke and a drop-shaped opening in the back."""
    top(piece, block, neck=scoop(58, 12, 48), arm=armhole(134), hem=level(232), bind=(5, BAND), band=(20, LACE))
    join = lambda v: v["y"] + 62 + (52 - 30 * v["back"]) * np.maximum(0, 1 - v["a"] / 88)
    hole(piece, lambda v: np.hypot(v["x"] * (1 - 0.009 * (v["y"] + 74)), 0.60 * (v["y"] + 74)) - 25
         + 400 * (1 - v["back"]), 5, BAND)
    refine(piece, join)
    trim = Trim(piece, block)
    edging(trim, -join(piece.values), 13, pitch=20)
    panel(piece, lambda v: -join(v), LACE)
    return trim


def ribboned(piece, block):
    """Square neckline between broad straps, with satin ribbon woven along the edges."""
    neck = lambda v: scoop(80, 84 + 12 * v["back"], 5)(v)
    top(piece, block, neck=neck, arm=armhole(126), hem=level(216), bind=(3, STITCH), band=(5, LACE))
    trim, v = Trim(piece, block), piece.values
    threaded(trim, v["neck"] - 13, 11)
    threaded(trim, v["hem"] - 20, 13, pitch=40)
    edging(trim, v["hem"] - 1, 16, pitch=22)
    for side in (-1, 1):
        motif(trim, 93 * side, -98, bow(), 0.85, turn=8 * side)
    return trim


def tied(piece, block):
    """Wide low balconette. Bows close both straps on the shoulders and the band at the back."""
    neck, arm = classic("balconette", 88, 140, 118, 15, 206, 14, 24)
    top(piece, block, neck=neck, arm=arm, hem=level(206), bind=(4, BAND), band=(13, BAND))
    line(piece, lambda v: np.hypot(v["a"] - 76, np.minimum(0, v["y"] + 108)) - 68, 4, BAND, within=(front,))
    trim = Trim(piece, block)
    for side in (-1, 1):
        motif(trim, 125 * side, -14, bow(), 1.35)
    motif(trim, 0, -168, bow(), 2.4, back=True)
    motif(trim, 0, -124, bow(), 0.9)
    return trim


def roses(piece, block):
    """Halter with a wide open V set with fabric roses. Both straps end in a bow at the nape."""
    neck, arm = classic("halter_v", 122, 158, 74, 30, 210, 21, 8)
    top(piece, block, neck=neck, arm=arm, hem=level(208, lambda v: 16 * np.exp(-(v["a"] / 46)**2) * (1 - v["back"])),
        bind=(7, BAND), band=(16, BAND))
    trim = Trim(piece, block)
    for x, y, scale in ((52, -58, 0.8), (38, -84, 1.0), (21, -109, 1.15)):
        for side in (-1, 1):
            motif(trim, side * x, y, blossom(), scale, turn=20 * side)
    motif(trim, 0, -139, blossom(), 1.5)
    ties.bow(trim)
    return trim


def buttoned(piece, block):
    """Long camisole with a pearl button row. The hem opens below the last button."""
    top(piece, block, neck=both(vee(74, 96, 0.72), scoop(74, 74, 40)), arm=armhole(112),
        hem=level(290, lambda v: 74 * np.maximum(0, 1 - v["a"] / 58) * (1 - v["back"])), bind=(8, LACE), band=(12, LACE))
    line(piece, lambda v: v["a"] - 12, 2, within=(front,))
    line(piece, lambda v: v["a"] - 80 - 0.0011 * (v["y"] + 200)**2, 3, BAND, within=(front, below(-128)))
    line(piece, lambda v: v["a"] - 66, 3, BAND, within=(rear,))
    trim = Trim(piece, block)
    pearls(trim, [(0, y) for y in range(-107, -212, -17)], 1.05)
    return trim


DRAFTS = (lashes, magnolia, ivy, fan, sunburst, yoke, ribboned, tied, roses, buttoned)

"""Draft the briefs of sets 1 to 19, which repeat the ornament of the matching top in their own cut."""

import numpy as np

from complexion import fade
from corvane.lace_notions import (blossom, bow, boxes, crossings, edging, ellipse, fold, leaf, motif, pearls, rays,
                                  spokes, swell, threaded)
from corvane.lace_pattern import (above, ahead, below, both, bottom, bridge, crease, front, highleg, hole, leg, line,
                                  panel, rear, refine, relief, waistline)
from corvane.lace_tops import spray
from underwear.flounces import Trim
from underwear.panels import BAND, CLOTH, LACE, STITCH


def lashes(piece, block):
    """Low Brazilian briefs with eyelash lace along the waist and both legs."""
    bottom(piece, block, rise=waistline(62, 42, 54), leg=highleg((56, 92, 150), (32, 88, 132, 160)),
           band=(18, LACE), bind=(9, LACE))
    trim, v = Trim(piece, block), piece.values
    edging(trim, v["hem"] - 1, 13, "lash", pitch=9, keep=abs(v["a"]) > 42)
    edging(trim, v["rise"] - 1, 11, "lash", pitch=9)
    return trim


def petals(v):
    a, y = v["a"], v["y"]
    return (ellipse(a, y, 0, 6, 46, 104), ellipse(a, y, 66, 0, 44, 98, -12), ellipse(a, y, 132, 8, 48, 84, -10))


def magnolia(piece, block):
    """Waist of rounded petals that grow out of the gusset."""
    flower = lambda v: np.maximum(np.maximum.reduce(petals(v)), 66 - v["y"])
    bottom(piece, block, rise=both(flower, lambda v: 88 - 14 * np.cos(np.pi * v["a"] / 80) - v["y"]),
           leg=highleg((60, 104, 172), (54, 112, 158, 186)), band=(4, BAND), step=8)
    relief(piece, lambda v: (1 - v["back"]) * 3.5 * swell(petals(v)[1], 16) * fade(8, 30, v["rise"]), 9)
    line(piece, lambda v: petals(v)[1], 3, BAND, within=(front, above(-72), lambda v: v["rise"] - 5), step=8)
    for index in (0, 2):
        line(piece, lambda v: petals(v)[index], 2.5, step=8,
             within=(front, above(-72), lambda v: v["rise"] - 5, lambda v: -petals(v)[1] - 1.5))


IVY = ((-96, 54, 118), (-52, 52, 62), (-14, 56, 122), (32, 52, 64), (74, 56, 122), (112, 46, 78))


def ivy(piece, block):
    """Slanted waist from which ivy leaves climb, and one spray across the front."""
    edge = lambda x: 66 + 0.16 * x
    leaves = lambda v: np.maximum.reduce([leaf(v["x"], v["y"], x, edge(x) - 14, size, 27, turn)
                                          for x, size, turn in IVY]) - 400 * v["back"]
    bottom(piece, block, rise=lambda v: np.maximum(edge(v["x"]) - v["y"], leaves(v)),
           leg=highleg((56, 96, 164), (50, 106, 150, 180)), band=(2.5, STITCH), step=8, detail=13)
    panel(piece, lambda v: 1.5 - leaves(v), LACE, 8, 12)
    line(piece, lambda v: v["y"] - edge(v["x"]) + 12, 4, BAND)
    spray(piece, 80, 34)


def fan(piece, block):
    """High waist with an open pleated fan spreading from each hip over the thigh."""
    across = lambda v: 1000 * v["points"][:, 2] + 26
    radius = lambda v: np.hypot(across(v), v["y"] - 112)
    turn = lambda v: np.arctan2(across(v), 112 - v["y"])
    side = lambda v: fade(70, 112, v["a"])
    paper = lambda v: 168 + 6 * np.cos(20 * turn(v)) - radius(v) - 400 * (1 - side(v))
    brief = highleg((60, 104, 150), (56, 110, 150, 168))
    bottom(piece, block, rise=waistline(118, 100, 108), leg=lambda v: np.maximum(brief(v), paper(v)), band=(15, BAND))
    within = lambda v: side(v) * fade(24, 70, radius(v)) * fade(170, 150, radius(v)) * fade(8, 24, v["rise"])
    centre = (across, lambda v: 112 - v["y"])
    crease(piece, lambda v: np.maximum.reduce((94 - v["a"], radius(v) - 165, 34 - radius(v))),
           spokes(*centre, np.arange(-90, 90, 180 / 20)),
           spokes(*centre, np.arange(-90 + 180 / 20, 90, 360 / 20)))
    relief(piece, lambda v: within(v) * (2.4 * (1 + np.cos(20 * turn(v))) + 0.05 * radius(v)))
    panel(piece, lambda v: np.maximum(radius(v) - 36, 90 - v["a"]), BAND, 7)


STEPS = ((26, 124), (58, 106), (92, 88), (400, 66))


def sunburst(piece, block):
    """Stepped waist above wedges that rise from the gusset, on a straight short leg."""
    stepped = lambda v: boxes(v["a"], v["y"], STEPS)
    bottom(piece, block, rise=both(stepped, lambda v: 92 - v["y"]), leg=leg(-142, -40), band=(5, BAND), bind=(9, BAND),
           step=8)
    beam = lambda v: rays(v["x"], v["y"] + 104, 14)
    panel(piece, ahead(lambda v: np.maximum(beam(v), 74 - np.hypot(v["x"], v["y"] + 104))), BAND)


def yoke(piece, block):
    """Hipster with a pointed lace yoke around the hips."""
    bottom(piece, block, rise=waistline(94, 82, 90), leg=highleg((58, 100, 176), (64, 122, 166, 190)), band=(6, BAND))
    join = lambda v: v["y"] - 46 + (58 - 22 * v["back"]) * np.maximum(0, 1 - v["a"] / 128)
    refine(piece, join)
    trim = Trim(piece, block)
    edging(trim, join(piece.values), 13, pitch=20, keep=piece.values["hem"] > 6)
    panel(piece, lambda v: -join(v), LACE)
    return trim


def ribboned(piece, block):
    """Low straight hipster with satin ribbon woven through the waist and above both legs."""
    bottom(piece, block, rise=lambda v: 58 - v["y"], leg=leg(-146, -56), band=(3, STITCH), bind=(4, LACE))
    trim, v = Trim(piece, block), piece.values
    threaded(trim, v["rise"] - 14, 13, pitch=40)
    threaded(trim, v["hem"] - 16, 10)
    edging(trim, v["hem"] - 1, 13, pitch=22)
    motif(trim, 0, 41, bow(), 1.2)
    return trim


def tied(piece, block):
    """Plain front. A large bow closes the triangle left open at the back of the waist."""
    bottom(piece, block, rise=waistline(96, 74, 98), leg=highleg((54, 86, 142), (42, 92, 130, 156)), band=(13, BAND))
    hole(piece, lambda v: np.maximum(0.86 * v["a"] - 0.5 * (v["y"] - 6), v["y"] - 76) + 400 * (1 - v["back"]), 5, BAND)
    trim = Trim(piece, block)
    motif(trim, 0, 88, bow(), 2.1, back=True)
    motif(trim, 0, 66, bow(), 0.9)
    return trim


def roses(piece, block):
    """Waist dipping to a deep V, with a bunch of fabric roses on each hip."""
    bottom(piece, block, rise=lambda v: 100 - (52 - 26 * v["back"]) * np.maximum(0, 1 - v["a"] / 132) - v["y"],
           leg=highleg((52, 80, 122), (38, 84, 112, 128)), band=(16, BAND), bind=(5, BAND))
    trim = Trim(piece, block)
    for side in (-1, 1):
        for x, y, scale in ((112, 82, 1.35), (88, 72, 0.95), (100, 58, 0.85)):
            motif(trim, side * x, y, blossom(), scale, turn=25 * side)
    return trim


def buttoned(piece, block):
    """High sailor front whose square flap closes with two rows of pearl buttons."""
    bottom(piece, block, rise=lambda v: 124 - v["y"], leg=highleg((62, 108, 182), (68, 126, 168, 192)), band=(17, BAND),
           bind=(9, LACE))
    line(piece, lambda v: np.maximum(v["a"] - 58 - 0.08 * v["y"], -14 - v["y"]), 4, BAND, within=(front,))
    trim = Trim(piece, block)
    pearls(trim, [(side * 47, y) for side in (-1, 1) for y in range(92, -10, -20)], 1.25)
    return trim


def pinafore(piece, block):
    """High leg with a long ruffle standing off each hip like a wing."""
    bottom(piece, block, rise=waistline(98, 74, 82), leg=highleg((54, 84, 126), (44, 92, 124, 140)), band=(18, BAND))
    trim, v = Trim(piece, block, follow=False), piece.values
    trim.flounce(v["hem"] - 3, 40, keep=v["y"] > -62, out=0.92, flare=0.34, fold=4.5, pitch=26)
    return trim


def crossed(piece, block):
    """Full front and seat, joined over both hips by crossed ribbons."""
    bottom(piece, block, rise=waistline(114, 106, 110), leg=highleg((58, 98, 190), (56, 112, 170, 196)), band=(14, BAND),
           step=9)
    beyond = lambda v: 98 + 10 * v["back"] - v["a"]
    bridge(piece, (beyond, lambda v: v["y"] - 97, lambda v: 22 - v["y"]), crossings(18, 101), 11)
    line(piece, lambda v: beyond(v) + 5, 8, BAND, within=(above(23), below(100)))


def tulip(piece, block):
    """Loose shorts whose curved panels overlap and open over the outer thigh."""
    curve = lambda v: -176 + 172 * fade(84, 182, v["a"])**1.3
    bottom(piece, block, rise=waistline(96, 88, 94), leg=lambda v: v["y"] - curve(v), band=(22, BAND), bind=(8, BAND))
    line(piece, lambda v: v["x"] - 76 + 0.0195 * (v["y"] - 78)**2, 6, BAND, within=(front,))


tulip.ease = 7


def butterfly(piece, block):
    """Plain dipped front. Two pairs of wings shape the lace seat."""
    seat = lambda v: np.interp(v["y"], [-125, -103, -76, -44, -12, 10, 40, 100], [15, 34, 78, 112, 104, 84, 140, 172])
    plain = highleg((54, 88, 146), (20, 60, 100, 138))
    wings = lambda v: np.minimum(v["y"] + 119, seat(v) - v["a"])
    bottom(piece, block, rise=lambda v: 80 - (28 + 14 * v["back"]) * np.maximum(0, 1 - v["a"] / 120) - v["y"],
           leg=both(plain, wings), band=(9, BAND), step=8)
    line(piece, lambda v: v["a"] - 5, 4, BAND, within=(rear, above(-90)))
    for slope, base in ((0.62, 4), (-0.30, -2)):
        line(piece, lambda v: v["y"] - base - slope * v["a"], 3, BAND, within=(rear, lambda v: v["a"] - 8))
    panel(piece, ahead(lambda v: 7 - v["hem"], 1), LACE, 8)


def vintage(piece, block):
    """Panty girdle of the fifties with a long leg, a diamond front panel and bones."""
    bottom(piece, block, rise=lambda v: 127 - v["y"], leg=leg(-186, -176), band=(11, BAND), bind=(20, LACE))
    diamond = lambda v: v["a"] + 0.62 * abs(v["y"] - 20) - 58
    panel(piece, ahead(diamond), BAND)
    line(piece, lambda v: diamond(v) - 9, 2, within=(front,))
    line(piece, lambda v: v["a"] - 104 - 0.0006 * (v["y"] - 20)**2 + 6 * v["back"], 5, BAND)
    line(piece, lambda v: v["a"] - 46, 5, BAND, within=(rear, above(-30)))


def collared(piece, block):
    """Tall lace waistband on short legs, with pintucks down the front."""
    bottom(piece, block, rise=lambda v: 126 - v["y"], leg=leg(-140, -52), band=(56, LACE), bind=(10, LACE))
    line(piece, lambda v: v["rise"] - 59, 5, BAND)
    for start in (8, 20, 32, 44):
        line(piece, lambda v: v["a"] - start, 1.8, within=(front, above(-58)))
    trim = Trim(piece, block)
    motif(trim, 0, 68, bow(), 1.0)
    return trim


def tiers(piece, block):
    """Boy shorts built from three tiers of lace that overlap like roof tiles."""
    bottom(piece, block, rise=lambda v: 64 - v["y"], leg=leg(-150, -86), band=(12, BAND), bind=(4, BAND))
    seams = [lambda v, height=height: v["y"] - height - 0.0008 * v["a"]**2 for height in (14, -28)]
    trim = Trim(piece, block)
    for seam in seams:
        refine(piece, seam)
        edging(trim, seam(piece.values), 15, pitch=30, keep=piece.values["hem"] > 6, lift=0.18)
    edging(trim, piece.values["hem"] - 1, 14, pitch=30)
    for seam in seams:
        line(piece, seam, 5, BAND)
    piece.material[piece.material == CLOTH] = LACE
    return trim


def picot(piece, block):
    """Loose French knickers with upright picot frills down both sides and a frilled hem."""
    bottom(piece, block, rise=waistline(112, 100, 108), leg=leg(-186, -136), band=(17, BAND), bind=(5, BAND))
    trim, v = Trim(piece, block, follow=False), piece.values
    for start in (70, 90):
        trim.flounce(start - v["a"], 15, keep=(v["back"] < 0.3) & (v["hem"] > 8) & (v["rise"] > 20), out=1, flare=0.75,
                     fold=2, pitch=12, rows=3, role=LACE, step=0.0045, taper=0.01)
    trim.flounce(v["hem"] - 3, 18, flare=0.25, fold=2.2, pitch=18, role=LACE, rows=3)
    return trim


picot.ease = 12


def lozenges(piece, block):
    """High waist with a belt of diamond windows that leaves the front panel closed."""
    bottom(piece, block, rise=lambda v: 124 - v["y"], leg=highleg((60, 102, 168), (58, 116, 160, 184)), band=(16, BAND),
           bind=(6, BAND))
    diamond = lambda v: (fold(v["u"] - 34, 68) / 23 + abs(v["y"] - 76) / 25 - 1) * 16
    hole(piece, lambda v: np.maximum.reduce((diamond(v), 68 - v["u"], v["u"] - 340)), 4, BAND)
    line(piece, lambda v: v["y"] - 40, 6, BAND)


DRAFTS = (lashes, magnolia, ivy, fan, sunburst, yoke, ribboned, tied, roses, buttoned, pinafore, crossed, tulip,
          butterfly, vintage, collared, tiers, picot, lozenges)

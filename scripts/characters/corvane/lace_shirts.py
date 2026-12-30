"""Draft the undershirts of sets 20 to 25 for every figure, cut like menswear."""

import numpy as np

from complexion import fade
from corvane.lace_notions import bow, motif, pearls
from corvane.lace_pattern import (ahead, armhole, below, both, crease, front, level, line, panel, rear, relief, scoop,
                                  top, vee)
from corvane.lace_camisoles import collar
from underwear.flounces import Trim
from underwear.panels import BAND, LACE, STITCH


def dinner(piece, block):
    """Undershirt with the pleated bib, the pearl buttons and the bow tie of a dinner shirt."""
    top(piece, block, neck=scoop(64, 22, 44), arm=armhole(136), hem=level(286), bind=(8, BAND), band=(9, STITCH))
    bib = lambda v: np.hypot(v["a"], np.minimum(0, v["y"] + 160)) - 66 + 400 * v["back"]
    crease(piece, bib, [lambda v, x=x: v["a"] - x for x in range(12, 66, 12)],
           [lambda v, x=x: v["a"] - x for x in range(6, 66, 12)], 1.6)
    relief(piece, lambda v: 1.7 * fade(0, -12, bib(v)) * (1 + np.cos(2 * np.pi * v["a"] / 12)))
    line(piece, bib, 4, BAND, step=7)
    trim = Trim(piece, block)
    pearls(trim, [(0, y) for y in range(-58, -216, -30)], 1.0)
    motif(trim, 0, -26, bow(), 1.5)
    return trim


def piped(piece, block):
    """Boxy pyjama shirt with cap shoulders, a notched V, a breast pocket and side vents."""
    top(piece, block, neck=both(vee(66, 104, 1.05), scoop(66, 14, 50)), arm=armhole(170, power=3),
        hem=level(290, lambda v: 40 * fade(118, 158, v["a"])), bind=(5, BAND), sleeve=(9, BAND), band=(5, BAND))
    line(piece, lambda v: 0.7 * (1.05 * v["a"] - 118 - v["y"]) - 14, 3, STITCH, within=(front, below(10)))
    line(piece, lambda v: v["a"], 3, within=(front, below(-112)))
    pocket = lambda v: np.maximum(abs(v["x"] - 82) - 26, abs(v["y"] + 130) - 27)
    line(piece, pocket, 2.5, BAND, within=(front,), step=7)
    line(piece, lambda v: v["y"] + 110, 6, BAND, within=(front, lambda v: 24 - abs(v["x"] - 82)))
    trim = Trim(piece, block)
    pearls(trim, [(0, y) for y in (-134, -178, -222, -266)], 1.1)
    return trim


def cummerbund(piece, block):
    """Deep round undershirt that runs into the crosswise pleats of a cummerbund."""
    top(piece, block, neck=both(scoop(76, 132, 74), scoop(76, 92, 74)), arm=armhole(128), hem=level(290),
        bind=(4, STITCH), band=(3, STITCH))
    sash = lambda v: v["y"] + 196 - 16 * np.exp(-(v["a"] / 60)**2) * (1 - v["back"])
    crease(piece, sash, [lambda v, gap=gap: sash(v) + gap for gap in range(12, 95, 18)],
           [lambda v, gap=gap: sash(v) + gap for gap in range(3, 95, 18)])
    relief(piece, lambda v: 1.3 * fade(0, -6, sash(v)) * (1 - np.cos(2 * np.pi * (sash(v) + 3) / 18)))
    panel(piece, sash)


def waistcoat(piece, block):
    """Double-breasted waistcoat with peaked satin lapels and two points at the hem."""
    top(piece, block, neck=both(vee(58, 172, 1.75, 0.55), scoop(58, 20, 40)), arm=armhole(116, power=1.7),
        hem=level(256, lambda v: -(1 - v["back"]) * 34 * np.maximum(0, 1 - abs(v["a"] - 44) / 44)),
        bind=(2.5, STITCH), sleeve=(4, BAND), band=(3, STITCH))
    edge = lambda v: 0.55 * (1.75 * v["a"] - 172 - v["y"])
    lapel = lambda v: (edge(v) - 30 * np.clip((v["y"] + 176) / 96, 0, 1)**0.7
                       - 14 * fade(-92, -64, v["y"]) * (v["y"] < -62))
    panel(piece, ahead(lapel), BAND, 7)
    line(piece, lambda v: v["a"] - 82, 3, within=(front, below(-186)))
    line(piece, lambda v: v["y"] + 214 + 0.2 * (v["a"] - 84), 6, BAND, within=(front, lambda v: 22 - abs(v["a"] - 88)))
    line(piece, lambda v: v["a"] - 5, 3, within=(rear,))
    trim = Trim(piece, block)
    pearls(trim, [(side * x, y) for side in (-1, 1) for x, y in ((36, -190), (30, -215), (24, -240))], 1.5)
    return trim


def chevron(piece, block):
    """Boat-neck muscle shirt with broad chevron stripes and a cropped straight hem."""
    top(piece, block, neck=both(scoop(108, 14, 14), scoop(108, 34, 30)), arm=armhole(168, power=2.4), hem=level(246),
        bind=(9, BAND), sleeve=(9, BAND), band=(9, BAND))
    for middle, width in ((-168, 30), (-128, 14), (-104, 6)):
        line(piece, lambda v: v["y"] - 0.62 * v["a"] * (1 - v["back"]) - middle, width, BAND)


def fencer(piece, block):
    """Stand-up collar and a slanted closure from the shoulder to the hip, as on a fencing jacket."""
    collar(piece, block)
    top(piece, block, neck=lambda v: v["throat"] - 4, arm=lambda v: np.maximum(armhole(148)(v), 9 - v["throat"]),
        hem=level(288, lambda v: 0.16 * v["x"] + 14), bind=(20, BAND), band=(8, BAND))
    slant = lambda v: v["x"] - 84 - 0.48 * (v["y"] + 60) - 0.0012 * np.minimum(0, v["y"] + 60)**2
    panel(piece, ahead(lambda v: -slant(v)), LACE)
    line(piece, lambda v: slant(v) + 5, 5, BAND, within=(front,))
    line(piece, lambda v: v["a"] - 62 + 0.12 * (v["y"] + 150), 3, within=(rear,))
    trim = Trim(piece, block)
    places = [(84 + 0.48 * (y + 60) + 0.0012 * (y + 60)**2 - 14, y) for y in range(-50, -260, -34)]
    pearls(trim, places, 1.3)
    return trim


DRAFTS = (dinner, piped, cummerbund, waistcoat, chevron, fencer)

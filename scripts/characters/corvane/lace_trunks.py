"""Draft the trunks and briefs of sets 20 to 25 for every figure."""

import numpy as np

from complexion import fade
from corvane.lace_notions import pearls
from corvane.lace_pattern import above, ahead, below, bottom, crease, front, highleg, leg, line, panel, rear, relief
from underwear.flounces import Trim
from underwear.panels import BAND, LACE, STITCH


def dinner(piece, block):
    """Trunks with pleated panels beside a buttoned fly."""
    bottom(piece, block, rise=lambda v: 82 - v["y"], leg=leg(-196, -186), band=(26, BAND), bind=(9, BAND))
    pleated = lambda v: np.maximum(abs(v["a"] - 72) - 36, -168 - v["y"]) + 400 * v["back"]
    crease(piece, pleated, [lambda v, a=a: v["a"] - a for a in range(48, 108, 12)],
           [lambda v, a=a: v["a"] - a for a in range(42, 108, 12)], 1.8)
    relief(piece, lambda v: 1.7 * fade(0, -10, pleated(v)) * fade(28, 40, v["rise"])
           * (1 + np.cos(2 * np.pi * v["a"] / 12)))
    line(piece, pleated, 3)
    line(piece, lambda v: np.maximum(v["a"] - 15, -72 - v["y"]), 2.5, BAND, within=(front,))
    trim = Trim(piece, block)
    pearls(trim, [(0, y) for y in (38, 10, -18, -46)], 1.0)
    return trim


def piped(piece, block):
    """Wide satin boxers with contrast piping and rounded side vents."""
    vent = lambda v: 62 * fade(146, 196, v["a"])
    bottom(piece, block, rise=lambda v: 84 - v["y"], leg=lambda v: v["y"] + 246 - vent(v), band=(28, BAND),
           bind=(8, BAND))
    line(piece, lambda v: v["x"] - 12, 3, BAND, within=(front, above(-64)))
    line(piece, lambda v: v["a"] - 104 - 0.26 * (56 - v["y"]), 5, BAND, within=(front, above(-50)))
    trim = Trim(piece, block, follow=False)
    pearls(trim, [(0, y) for y in (72, 28, -12)], 1.1)
    return trim


piped.ease = 15


def cummerbund(piece, block):
    """Retro trunks under a tall waistband with crosswise pleats."""
    bottom(piece, block, rise=lambda v: 126 - v["y"], leg=leg(-172, -128), band=(4, STITCH), bind=(12, BAND))
    sash = lambda v: 58 + 12 * np.exp(-(v["a"] / 60)**2) * (1 - v["back"]) - v["y"]
    crease(piece, sash, [lambda v, gap=gap: sash(v) + gap for gap in range(9, 80, 18)],
           [lambda v, gap=gap: sash(v) + gap for gap in range(18, 80, 18)])
    relief(piece, lambda v: 1.2 * fade(2, 8, v["rise"]) * fade(0, -6, sash(v)) * (1 - np.cos(np.pi * sash(v) / 9)))
    panel(piece, sash, BAND)
    line(piece, lambda v: v["a"] - 40 - 0.10 * v["y"], 3, within=(front, below(56)))


def waistcoat(piece, block):
    """Long trunks with pressed creases, side stripes and a double-breasted front."""
    bottom(piece, block, rise=lambda v: 106 - v["y"], leg=leg(-292, -288), band=(24, BAND), bind=(18, BAND))
    line(piece, lambda v: v["a"] - 88 - 0.06 * v["y"], 2.5, within=(front,))
    line(piece, lambda v: 1000 * v["points"][:, 2] + 22, 13, BAND, within=(lambda v: v["a"] - 100,))
    line(piece, lambda v: np.maximum(v["a"] - 48, -30 - v["y"]), 2.5, within=(front,))
    trim = Trim(piece, block)
    pearls(trim, [(side * 34, y) for side in (-1, 1) for y in (62, 30, -2)], 1.5)
    return trim


def chevron(piece, block):
    """Classic Y-front brief with a chevron waistband and broad leg bindings."""
    bottom(piece, block, rise=lambda v: 88 - 22 * np.maximum(0, 1 - v["a"] / 120) * (1 - v["back"]) - v["y"],
           leg=highleg((60, 104, 176), (72, 130, 172, 194)), band=(12, BAND), bind=(11, BAND))
    line(piece, lambda v: v["rise"] - 24, 7, BAND)
    line(piece, lambda v: v["a"] - 7 - 0.62 * np.maximum(0, v["y"] + 26), 8, BAND, within=(front,))
    line(piece, lambda v: v["rise"] - 78 - 0.35 * v["a"], 7, BAND, within=(rear,))


def fencer(piece, block):
    """Trunks with a slanted waist, one lace side panel and buttons along the closure."""
    bottom(piece, block, rise=lambda v: 82 + 0.13 * v["x"] - v["y"], leg=lambda v: leg(-168, -108)(v) - 0.12 * v["x"],
           band=(20, BAND), bind=(8, BAND))
    slant = lambda v: v["x"] - 62 + 0.30 * (v["y"] - 60)
    panel(piece, ahead(lambda v: -slant(v)), LACE)
    line(piece, lambda v: slant(v) + 5, 5, BAND, within=(front,))
    trim = Trim(piece, block)
    pearls(trim, [(62 - 0.30 * (y - 60) - 15, y) for y in (50, 20, -10, -40)], 1.3)
    return trim


DRAFTS = (dinner, piped, cummerbund, waistcoat, chevron, fencer)

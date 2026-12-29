"""Fit undergarments on the same adult block used for the outerwear and stocking seams."""

import numpy as np

from complexion import fade
from tops.cuts import Cut
from tops.sewing import garment, sew
from tops.tailor import tailor
from underwear import briefs, finish, notions, weights
from underwear.panels import LEGS


VESTS = {
    2: Cut("vest", 437, 85, 49, 88, 136, 0, 8, 11, 12),
    3: Cut("vest", 453, 97, 66, 95, 132, 0, 5, 9, 13),
    4: Cut("vest", 444, 61, 43, 82, 153, 0, 7, 17, 19),
    5: Cut("racer", 421, 76, 25, 82, 132, 0, 6, 9, 10),
    6: Cut("vneck", 448, 106, 34, 96, 144, 0, 6, 11, 12),
    7: Cut("vest", 452, 29, 12, 72, 0, 0.37, 7, 8, 12),
}
TIGHTS = {
    22: briefs.Cut("classic", 85, 11, -137, 17, 4),
    23: briefs.Cut("waist", 126, -80, -157, 41, 5),
}


def vest(block, index, piece, *, decorate=None):
    """Tuck the same undershirt under a top or release its lower back when worn alone."""
    model, v = block.model, piece.values
    inset = v["outer"] - v["untucked"]
    inset[:, 2] -= finish.back_ease(v["untucked"][:, 1], v["untucked"][:, 2], block.hip)
    length = np.maximum(0.0001, np.linalg.norm(inset, axis=1))
    v["underShirt"] = inset * (0.0026 / length - 1)[:, None]
    waist = fade(0.185, 0.095, piece.points[:, 1] - block.hip)
    v["backEase"] = inset * (0.012 * waist / length)[:, None]
    shell = sew(piece, model)
    if decorate:
        decorate(shell, block.shoulder)
    garment(model, f"vest{index}", shell, piece)
    del v["backEase"]
    finish.skin(piece, model, f"vestTrim{index}")


def bake(block):
    """A reinforced opaque seat meets the stocking surface along a single weighted loop."""
    model = block.model
    for index, cut in VESTS.items():
        vest(block, index, tailor(block, cut))
    for index, cut in TIGHTS.items():
        piece = block.piece(block.legs)
        weights.stride(piece, block)
        finish.prepare(piece, block, lower=True)
        briefs.tailor(piece, block, cut)
        finish.skin(piece, model, f"tightsWaist{index}")
        finish.skin(piece, model, f"tightsLegs{index}", LEGS)
        notions.attach(piece, cut.style)
        finish.garment(piece, model, f"tights{index}")

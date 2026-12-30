"""Cut a continuous, weighted surface into cloth, contrasting panels and two exposed skin regions."""

import numpy as np

from complexion import fade
from gltf import normals
from layers_mesh import relax
from underwear.panels import CLOTH, LACE, LEGS, SKIN, STITCH
from underwear.weights import stride

from swimwear.cuts import lower, upper


EDGE, LOWER = 5, 6


def settle(v, top, bottom):
    """Bring the air under a loose panel back to the skin at the sleeve ends and at both waistlines."""
    amount = np.ones(len(v["h"]))
    if top:
        amount = fade(0, 60, abs(v["arm"])) * (0.33 + 0.67 * fade(0, 60, abs(v["hem"])))
    if bottom:
        amount *= fade(0, 60, abs(v["rise"]))
    return amount


def shape(piece, block, cut, *, top=True, bottom=True):
    """Smooth the fabric over the fitting block and allow room in the woven shorts."""
    v = piece.values
    hands = v["side"] > 290
    original = v["weights"][hands]
    stride(piece, block)
    v["weights"][hands] = original
    ease = {"boxer": 6, "board": 23, "guard": 10}.get(cut.style, 0)
    air = ease * fade(67, -220, v["h"]) * fade(12, 72, v["side"])
    if top and cut.style in ("guard", "board", "tank", "brief"):
        air += 7 * fade(-125, -275, v["y"]) * fade(60, 110, v["h"])
    width = 3.5 + air * settle(v, top, bottom)
    width *= 1 - 0.74 * fade(34, 0, v["side"]) * fade(0, -85, v["h"])
    v["outer"] = piece.points + 0.001 * width[:, None] * relax(v["normal"], piece.faces, 3)
    v["clothNormal"] = normals(v["outer"], piece.faces)


def edges(piece, cut):
    """Turn the neckline, armholes and leg cuffs. Split each waistband even on a coarse triangle."""
    v, style = piece.values, cut.style
    piece.cut(v["neck"], SKIN)
    piece.cut(v["arm"], SKIN)
    piece.cut(v["leg"], LEGS)
    narrow = style in ("string", "slim")
    neck = {"triangle": 6, "square": 21, "bias": 17, "retro": 13, "surf": 19}.get(style, 10)
    if narrow:
        neck = 4
    piece.binding(v["neck"], neck, LACE if style == "square" else EDGE)
    piece.binding(v["arm"], 21 if cut.sleeve else 6, EDGE)
    leg = {"race": 24, "board": 25, "shorty": 17, "surf": 28, "boxer": 13}.get(style, 8)
    piece.binding(v["leg"], leg, EDGE if cut.inner < -150 or style in ("surf", "dress") else STITCH)
    if not cut.drop:
        return
    piece.cut(v["hem"], LOWER)
    piece.cut(v["rise"], SKIN, LOWER)
    band = {"racer": 32, "triangle": 12, "tank": 13, "retro": 24}.get(style, 18)
    belt = {"triangle": 11, "square": 38, "brief": 23, "board": 34, "guard": 28}.get(style, 21)
    piece.cut(v["hem"] - (6 if narrow else band), EDGE)
    piece.cut(v["rise"] - (6 if narrow else belt), EDGE, LOWER)
    piece.material[piece.material == LOWER] = CLOTH


def tailor(block, cut):
    """Retain the original UV corners and the five joining loops of the adult character."""
    piece = block.piece(np.ones(len(block.faces), dtype=bool))
    upper(piece, block, cut)
    lower(piece, block, cut)
    shape(piece, block, cut)
    edges(piece, cut)
    return piece

"""Gassenlot and Halbflut share the fitted waist, tailoring block and folded linings."""

import numpy as np

from bottoms.cuts import Cut
from bottoms.night_patterns import HELD, hip_room
from bottoms.pattern import Pattern
from bottoms.sewing import garment, sew
from bottoms.volume import drape
from complexion import fade
from underwear.block import Block
from underwear.finish import skin
from underwear.panels import BAND, CLOTH, LEGS, STITCH

from . import kiez, shorts


TROUSERS = {
    61: (Cut("mom", 821, 80, 36, 44, 28, (15, 23, 24, 21, 28), 3), kiez.mended),
    62: (Cut("slim", 840, 71, 33, 14, 4, (6, 6, 7, 5, 15), 1), kiez.punk),
    63: (Cut("baggy", 880, 64, 34, 24, 85, (30, 52, 69, 63, 74), 6), kiez.crew),
    64: (Cut("utility", 832, 78, 42, 59, 27, (15, 26, 28, 22, 16), 4), kiez.courier),
}

SHORTS = {
    4: (Cut("field", 340, 103, 47, 21, 29, (24, 39, 43, 0, 0), 3), shorts.tools),
    5: (Cut("court", 456, 104, 51, 22, 46, (28, 41, 46, 48, 0), 4), shorts.team),
    6: (Cut("city", 245, 106, 65, 34, 16, (20, 32, 38, 0, 0), 2), shorts.door),
}


def inlays(piece, style):
    """Cut the curved team colours and knee bands into the surface before shaping it."""
    v = piece.values
    if style == "baggy":
        v["arc"] = v["side"] + 54 * np.sin((v["d"] - 150) / 135)
        inner = v["along"][piece.faces].mean(axis=1) < 0
        piece.material[inner & (piece.material == CLOTH)] = HELD
        for offset, width, role in ((0, 54, BAND), (42, 7, STITCH), (-43, 8, STITCH)):
            piece.seam(v["arc"] + offset, width, role)
        piece.material[piece.material == HELD] = CLOTH
    elif style == "slim":
        for depth in (308, 552):
            piece.seam(v["d"] + 0.42 * v["along"] * 1000 - depth, 24, BAND)
    elif style == "utility":
        piece.seam(v["d"] - 456 - v["along"] * 370, 9, STITCH)
    elif style == "field":
        piece.seam(v["hem"] - 36, 10, BAND)


def overshort_room(piece):
    """Keep the waistband above the tights and just beneath the high-rise belt."""
    v = piece.values
    waist = fade(128, 45, v["d"])
    ease = 0.010 * fade(322, 143, v["d"]) * np.maximum(waist, fade(8, 39, v["x"]))
    v["outer"] += ease[:, None] * v["normal"]
    tuck = 0.0076 * waist - 0.0037 * fade(-62, -85, v["d"])
    v["backEase"] -= tuck[:, None] * v["normal"]


def bake(model):
    """Close each leg to the shoe or the exact skin ring of its own opening."""
    pattern = Pattern(Block(model))
    for index, (cut, details) in (TROUSERS | SHORTS).items():
        piece = pattern.cut(cut)
        inlays(piece, cut.style)
        drape(pattern, piece, cut)
        if cut.cropped:
            overshort_room(piece)
        else:
            hip_room(pattern, piece)
        shell = sew(piece, model, cut, folded=True)
        details(shell, pattern)
        prefix = "overShorts" if cut.cropped else "bottom"
        garment(shell, model, f"{prefix}{index}", piece.values.get("smooth"))
        if cut.cropped:
            skin(piece, model, f"{prefix}Legs{index}", LEGS)

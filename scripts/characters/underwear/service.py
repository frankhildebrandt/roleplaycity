"""Opaque work underwear with a centre zip and a long saddle gusset."""

import numpy as np

from underwear import bras, briefs, finish, stockings, tangas, weights
from underwear.block import Block
from underwear.mannequin import fit_cups
from underwear.panels import BAND, BUTTON, LEGS, STITCH
from underwear.shifts import INSERT


def bustier(block):
    """Run the zip between two broad straps and curve the side seams into the elastic."""
    piece = block.piece(block.torso)
    finish.prepare(piece, block, thickness=0.0008)
    bras.tailor(piece, block, bras.Cut("zip", 47, 65, 82, 58, 237, 34, 6))
    v = piece.values
    v["placket"] = abs(v["x"]) + 140 * v["back"]
    v["side"] = 137 - abs(v["x"]) - 0.0038 * (v["y"] + 111)**2
    piece.seam(v["side"] - 6, 3)
    piece.seam(v["side"], 4, BAND)
    piece.cut(v["side"], INSERT)
    piece.seam(v["hem"] - 39, 3)
    piece.cut(v["placket"] - 12, BAND)
    piece.cut(v["placket"] - 2.5, BUTTON, BAND)
    piece.cut(np.maximum(v["placket"] - 5, abs(v["y"] + 68) - 10), BUTTON, BAND)
    piece.cut(v["placket"] - 1, STITCH, BUTTON)
    finish.skin(piece, block.model, "torso27")
    finish.garment(piece, block.model, "bra27")


def shorts(block):
    """Continue the flatlock seams from the seat to the insides of both leg bands."""
    piece = block.piece(block.legs)
    weights.stride(piece, block, waist=(0.080, 0))
    finish.prepare(piece, block, lower=True, thickness=0.00065)
    tangas.fit_waist(piece, block.hip)
    briefs.tailor(piece, block, briefs.Cut("saddle", 105, -291, -321, 34, 18))
    v = piece.values
    width = np.interp(v["y"], [-321, -142, -73, 71], [66, 35, 44, 80])
    v["gusset"] = v["x"] - width + v["back"] * np.maximum(0, v["y"] + 113)
    piece.seam(v["gusset"] - 6, 2)
    piece.seam(v["gusset"], 3)
    piece.cut(v["gusset"], INSERT)
    piece.seam(v["hem"] - 24, 3)
    piece.seam(v["rise"] - 40, 3)
    finish.skin(piece, block.model, "waist33")
    finish.skin(piece, block.model, "legs33", LEGS)
    finish.garment(piece, block.model, "briefs33", elastic=True)


def bake(model):
    block = Block(model)
    fit_cups(block)
    bustier(block)
    shorts(block)
    stockings.feet(model)

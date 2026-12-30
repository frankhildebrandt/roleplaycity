"""Shorten the front independently of the back and sleeves, in millimetres below the shoulder."""

import numpy as np

from complexion import fade
from dresses.details import placket
from gltf import normals
from layers_trim import Facing
from tops import edges
from tops.collars import collar
from tops.cuts import Cut
from tops.halters import nape
from tops.sewing import garment, surface
from tops.tailor import bands, draft
from tops.waists import variants
from underwear.finish import skin
from underwear.panels import BAND, SKIN
from underwear.waist import Pattern

TOPS = {
    250: Cut("micro", 185, 16, 5, 76, 0, 1.86, 7, 11, 6),
    251: Cut("shirt", 198, 102, -5, 76, 0, 1.78, 10, 10, 6),
    252: Cut("halter_high", 187, -42, 114, 59, 88, 0, 8, 15, 8),
    253: Cut("crochet", 274, 104, 96, 93, 120, 0, 7, 8, 16),
    254: Cut("breeze", 300, 34, 12, 88, 0, 0.62, 18, 15, 10),
}


def shorten(piece, style):
    """Keep enough fabric under each arm to connect the front to the back."""
    v = piece.values
    x, y, back = abs(v["x"]), v["y"], v["back"]
    if style == "crochet":
        window = np.hypot(x / 121, (y + 196) / 84) - 1
        v["window"] = np.maximum(84 * window, -217 - y) + 200 * back
        piece.cut(v["window"], SKIN)
        piece.binding(v["window"], 7, BAND)
        return
    if style == "shirt":
        depth = 193 - 69 * fade(8, 94, x) + 32 * fade(103, 169, x)
    elif style == "halter_high":
        depth = 111 + 71 * fade(60, 169, x)
    elif style == "breeze":
        depth = 128 + 55 * fade(86, 175, x) + 5 * np.cos(x * 0.047)
    else:
        depth = 133 + 52 * fade(105, 175, x)
    depth += back * (185 - depth)
    v["hem"] = np.minimum(v["hem"], np.maximum(y + depth, x - 227))
    piece.cut(v["hem"], SKIN)


def cup_room(piece, model, depth=0.020):
    """Leave room above moulded cups while keeping the neckline and collar in place."""
    v = piece.values
    radius = np.hypot((abs(v["x"]) - 78) / 85, (v["y"] + 110) / 90)
    if model.gender == "male":
        depth = 0.008
    room = depth * fade(1.05, 0.32, radius) * (1 - v["back"])
    offset = v["outer"] - piece.points
    lift = np.maximum(0, room - np.linalg.norm(offset, axis=1))
    v["outer"] += lift[:, None] * v["normal"]
    v["clothNormal"] = normals(v["outer"], piece.faces)


def ease(piece, model, cut):
    edges.fit(piece, cut)
    cup_room(piece, model)
    shell = surface(piece, model)
    edges.turn(shell, piece, cut)
    return shell


def shirt(room, index):
    """Use the same cut edge for the exposed skin and all five original waistbands."""
    block, model, cut = room.block, room.model, TOPS[index]
    piece = draft(block, cut, free_hem=True)
    shorten(piece, cut.style)
    bands(piece, cut)
    shell = ease(piece, model, cut)
    if cut.style == "shirt":
        collar(shell, block.shoulder, "shirt")
        placket(Facing(shell), block.shoulder - 0.104, block.shoulder - 0.184, 2)
    elif cut.style == "halter_high":
        nape(shell, piece, block.shoulder)
    garment(model, f"top{index}", shell, piece, flat_trim=True)
    skin(piece, model, f"topTrim{index}")
    variants(piece, block, Pattern(block), index)

"""Wellenkeil short neoprene trousers with a raised back and curved flex panels."""

import numpy as np

from complexion import fade
from gltf import normals
from layers_mesh import relax
from swimwear.build import fabric
from swimwear.cuts import Cut, lower
from swimwear.tailor import EDGE
from tops.sewing import sew
from underwear.block import Block
from underwear.finish import prepare, skin
from underwear.panels import BAND, LEGS, SKIN, STITCH
from underwear.weights import stride


def panels(piece):
    """Sweep the side panels around the thigh and double the seat inside the back yoke."""
    v = piece.values
    rear = fade(-0.035, 0.030, piece.points[:, 2])
    v["rise"] += 12 * rear
    v["arc"] = np.interp(v["h"], [-330, -242, -118, -24, 108], [109, 128, 150, 128, 156])
    v["arc"] += rear * 12 - v["side"]
    v["saddle"] = np.maximum(90 * (0.53 - rear), v["h"] + 122 - 0.64 * v["side"])
    piece.cut(v["leg"], LEGS)
    piece.cut(v["rise"], SKIN)
    piece.binding(v["rise"], 39, BAND)
    piece.binding(v["leg"], 14, EDGE)
    piece.seam(v["leg"] - 22, 3, STITCH)
    piece.seam(v["saddle"], 6, EDGE)
    piece.cut(v["saddle"], BAND)
    piece.seam(v["arc"] - 11, 4, EDGE)
    piece.seam(v["arc"], 7, BAND)
    piece.cut(v["arc"] + 4, EDGE)


def bake(model):
    """Return each cuff to the leg and keep the original ankle and torso skin seams."""
    block = Block(model)
    piece = block.piece(block.legs)
    lower(piece, block, Cut("neo", 0, 0, 0, 0, 0, 98, -305, -332))
    stride(piece, block)
    prepare(piece, block, lower=True, thickness=0.0028)
    v = piece.values
    v["outer"] = piece.points + relax(v["outer"] - piece.points, piece.faces, 3)
    panels(piece)
    edge = fade(42, 37, v["rise"]) + fade(16, 11, v["leg"])
    v["outer"] += (0.0012 * edge)[:, None] * v["normal"]
    v["clothNormal"] = normals(v["outer"], piece.faces)
    shell = sew(piece, model)
    fabric(shell, model, piece, 21, "swimBottom")
    skin(piece, model, "swimBottomTrim21")
    skin(piece, model, "swimBottomLegs21", LEGS)

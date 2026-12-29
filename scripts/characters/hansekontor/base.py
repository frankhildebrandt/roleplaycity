"""Kielripp · six independently bound undershirts for the two adult blocks."""

import numpy as np

from coats.notions import Panel
from complexion import fade
from gltf import normals
from dresses.shell import unit
from tops.cuts import Cut
from tops.sewing import garment, sew
from tops.tailor import draft
from underwear.finish import back_ease, skin
from underwear.panels import BAND, STITCH
from underwear.shifts import INSERT, PIPING, WAFFLE
from underwear.weights import stride


VESTS = {
    13: Cut("vneck", 453, 121, 37, 87, 140, 0, 5, 7, 9),
    14: Cut("racer", 442, 93, 46, 91, 128, 0, 6, 12, 14),
    15: Cut("bodice", 450, 62, 33, 85, 155, 0, 7, 15, 11),
    16: Cut("lapel", 457, 98, 18, 83, 0, 0.46, 5, 5, 7),
    17: Cut("thermal", 461, 19, -7, 77, 0, 1.69, 8, 21, 22),
    18: Cut("speed", 440, 2, 4, 75, 0, 0.72, 5, 14, 8),
}


def fitted(block, cut, *, free_hem=False):
    """Share the trouser waistband's thigh and pelvis weights while keeping the arms independent."""
    piece = draft(block, cut, free_hem=free_hem)
    v = piece.values
    arms = abs(v["x"]) > 260
    hands = v["weights"][arms]
    stride(piece, block)
    v["weights"][arms] = hands
    if cut.sleeve:
        v["arm"] = np.maximum(v["arm"], np.minimum(-v["y"] - 255, 260 - abs(v["x"])))
    return piece


def keel(shell, shoulder):
    """Three short ribs form a boat's keel just below the nape."""
    back = Panel(shell, shoulder, back=True)
    for i, span in enumerate((16, 11, 6)):
        y = 81 + 7 * i
        back.tape([(-span, y), (span, y)], 3.8, STITCH, 1.6)


def panels(piece, index):
    """Shape straps, shoulder reinforcements, gussets and side panels before sewing."""
    v = piece.values
    x, down = abs(v["x"]), -v["y"]
    if index == 13:
        piece.seam(v["neck"] - 11, 2)
    elif index == 14:
        waist = np.interp(down, [40, 190, 286, 444], [193, 111, 95, 137])
        piece.cut(waist - x, BAND)
        piece.seam(-v["y"] - 157 + 0.52 * abs(v["x"]) + 190 * (1 - v["back"]), 7)
    elif index == 15:
        piece.cut(np.maximum(74 - x, down - 83 - 0.31 * (x - 74)), WAFFLE)
        piece.seam(v["arm"] - 23, 3)
    elif index == 16:
        gusset = np.hypot((x - 175) * 0.7, down - 117)
        piece.cut(gusset - 67, WAFFLE)
        piece.seam(v["arm"] - 14, 2)
    elif index == 17:
        piece.cut(np.maximum(68 - x * 0.04 - down, 162 - x), BAND)
        triangle = np.maximum(abs(v["x"]) * 1.44 - 99 - v["y"], 90 * (v["back"] - 0.4))
        piece.cut(triangle, STITCH)
        piece.cut(abs(v["x"]) - 164 - 0.08 * v["y"], WAFFLE)
    else:
        v["arch"] = np.interp(down, [-28, 73, 147, 252, 440], [84, 146, 117, 88, 136]) - x
        piece.cut(v["arch"], INSERT)
        piece.cut(v["arch"] - 5, PIPING)
        piece.seam(-v["y"] - 102 + 0.38 * abs(v["x"]) + 190 * (1 - v["back"]), 7, PIPING)


def shoulder_fold(v):
    """Match the front of a sleeved undershirt to the lapel fold of a shirt under an open coat."""
    x, _, z = v["untucked"].T
    cap = fade(0.111, 0.169, abs(x)) * fade(0.259, 0.204, abs(x))
    cap *= fade(-167, -79, v["y"]) * fade(0.064, -0.095, z)
    return np.column_stack((-0.004 * np.sign(x) * cap, -0.009 * cap, 0.045 * cap))


def lining(piece, hip, sleeved):
    """Tuck the inside waist below a shirt and leave room for its sleeves under a jacket."""
    v = piece.values
    bare = v["untucked"].copy()
    _, y, z = bare.T
    z += back_ease(y, z, hip)
    waist = fade(0.172, 0.088, y - hip) * fade(245, 194, abs(v["x"]))
    waistline = (bare + [0, 0, 0.026]) * [1, 0, 1] * waist[:, None]
    v["outer"] += 0.05 * waistline
    seam = v["outer"] - bare
    v["underShirt"] = 0.0022 * unit(seam) - seam - 0.16 * waistline
    v["backEase"] = 0.21 * waistline
    if sleeved:
        v["underPoint"] = shoulder_fold(v)


def make(block, index, cut):
    """Leave a single thin bound edge on bare skin and compatible morphs under a shirt."""
    piece = fitted(block, cut)
    v = piece.values
    hem = fade(30, 2, np.minimum(v["arm"], v["neck"]))
    v["outer"] += (0.0026 - 0.001 * cut.ease) * hem[:, None] * v["normal"]
    piece.binding(v["neck"], cut.binding, BAND)
    piece.binding(v["arm"], {16: 8, 17: 47, 18: 26}.get(index, cut.binding), BAND)
    piece.binding(v["hem"], cut.hem, STITCH)
    panels(piece, index)
    lining(piece, block.hip, cut.sleeve)
    v["clothNormal"] = normals(v["outer"], piece.faces)
    shell = sew(piece, block.model)
    keel(shell, block.shoulder)
    garment(block.model, f"vest{index}", shell, piece)
    for name in ("underShirt", "backEase", "underPoint"):
        v.pop(name, None)
    skin(piece, block.model, f"vestTrim{index}")

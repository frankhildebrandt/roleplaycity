"""Luvkern underwear, drafted in millimetres from the pelvis and the knee of each rig."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from underwear import finish, hems, notions, weights
from underwear.block import Block
from underwear.panels import BAND, CLOTH, LEGS, SKIN, STITCH
from underwear.shifts import INSERT, WAFFLE
from underwear.tangas import fit_waist


class Cut(NamedTuple):
    style: str
    waist: int
    elastic: int
    inseam: int
    binding: int
    ease: int = 0


CUTS = {
    34: Cut("boxer", 94, 31, 268, 8, 19),
    35: Cut("trunk", 47, 28, 173, 5),
    36: Cut("brief", 104, 22, 139, 12),
    37: Cut("sprint", 82, 38, 304, 21),
    38: Cut("split", 73, 21, 220, 9, 8),
    39: Cut("ski", 114, 39, 596, 34),
    40: Cut("johns", 99, 26, 731, 68),
    41: Cut("liner", 121, 53, 389, 44),
}


def outline(piece, block, cut):
    """Raise the outside opening, drop the front waist and keep a complete opaque seat."""
    px, py, pz = piece.points.T
    x, y = 1000 * px, 1000 * (py - block.hip)
    back = fade(-0.080, 0.008, pz)
    side = fade(22, 192, abs(x))
    length = (block.hip - block.model.joints["calf_r"][1]) / 0.440
    rise = cut.waist - (1 - back) * 9 * np.exp(-(x / 99)**2)
    if cut.style == "brief":
        side = fade(26, 170, abs(x))
        side += back * (side**2.6 - side)
        opening = 113 * side - cut.inseam
    elif cut.style == "split":
        slit = 0.039 - abs(pz + 0.028)
        opening = 30 * (1 - back) + side**3 * (66 + 1280 * np.maximum(slit, 0)) - cut.inseam * length
    elif cut.style == "boxer":
        opening = 29 * fade(175, 206, abs(x)) - 11 * back - cut.inseam * length
    elif cut.style == "trunk":
        opening = 25 * side - cut.inseam
    else:
        opening = -cut.inseam * length
        if cut.style == "sprint":
            opening += 34 * side - 21 * back
        elif cut.style == "ski":
            opening += 12 * back
        elif cut.style == "liner":
            opening -= 31 * side
            rise -= 31 * (1 - back) * fade(135, 0, abs(x))
    piece.values.update(x=x, y=y, back=back, rise=rise - y, hem=y - opening)
    v = piece.values
    piece.cut(v["rise"], SKIN)
    piece.cut(v["hem"], LEGS)
    piece.binding(v["rise"], cut.elastic, BAND)
    piece.binding(v["hem"], cut.binding, STITCH if cut.style in ("boxer", "trunk", "split") else BAND)


def fly(piece, cut):
    """Fold a centre placket or split the binding into the two arms of a Y-front."""
    v = piece.values
    if cut.style == "brief":
        v["fork"] = abs(v["x"]) - 0.64 * np.maximum(v["y"] + 46, 0) + 134 * v["back"]
        piece.seam(v["fork"], 9, INSERT)
        piece.seam(v["hem"] - cut.binding - 5, 3)
    else:
        x = abs(v["x"] - 3)
        v["flap"] = np.maximum(x - 15 + v["back"] * 103, -90 - v["y"] + 0.32 * x)
        piece.seam(v["flap"] - 3, 2)
        piece.cut(v["flap"], BAND)
        piece.seam(v["rise"] - cut.elastic - 5, 3)


def pocket(piece):
    """Cut the phone pocket into the right flank and give its rounded lip a little ease."""
    v = piece.values
    v["side"] = 132 - abs(v["x"]) - 0.19 * v["y"]
    piece.seam(v["side"] - 5, 3)
    piece.cut(v["side"], INSERT)
    x, y = v["x"], v["y"]
    z = 1000 * piece.points[:, 2]
    base = np.hypot(np.maximum(abs(z + 35) - 25, 0), np.maximum(abs(y + 140) - 52, 0)) - 18
    v["pocket"] = np.maximum(base, -x)
    piece.cut(v["pocket"], BAND, INSERT)
    piece.cut(v["pocket"] + 5, CLOTH, BAND)
    lip = np.maximum(v["pocket"] + 3, abs(v["y"] + 83) - 4)
    piece.cut(lip, STITCH)
    lift = 0.004 * fade(4, -15, v["pocket"])
    v["outer"] += lift[:, None] * v["normal"]


def winter(piece, block, cut):
    """Let the knee bend between two crescent panels or gather the shin over a long cuff."""
    v = piece.values
    if cut.style == "ski":
        knee = 1000 * (piece.points[:, 1] - block.model.joints["calf_r"][1])
        v["knee"] = abs(knee + 13 - 0.31 * (abs(v["x"]) - 144)) - 84 + 135 * v["back"]
        piece.seam(v["knee"] - 6, 3)
        piece.cut(v["knee"], INSERT)
        piece.seam(v["hem"] - 41, 5)
    else:
        fly(piece, cut)
        piece.seam(v["hem"] - 77, 4)
        gather = 0.007 * np.exp(-((v["hem"] - 98) / 28)**2)
        v["outer"] += gather[:, None] * v["normal"]
        piece.material[piece.material == CLOTH] = WAFFLE


def sport(piece, cut):
    """Shape the short hip panels and the saddle pad through the inside of both thighs."""
    v = piece.values
    x, y = abs(v["x"]), v["y"]
    if cut.style == "trunk":
        v["gusset"] = x - 43 - 0.0024 * (y + 96)**2 + 99 * v["back"]
        piece.seam(v["gusset"], 4, BAND)
        piece.seam(v["hem"] - 11, 3)
        piece.cut(138 - abs(v["x"]) + 0.32 * v["y"], INSERT)
    elif cut.style == "split":
        v["slash"] = 131 - x - 0.25 * y
        piece.seam(v["slash"] - 7, 4)
        piece.cut(v["slash"], INSERT)
        piece.seam(v["hem"] - cut.binding - 5, 3)
    else:
        half = np.interp(y, [-412, -188, -136, -70, 0, 94], [64, 46, 38, 63, 45, 28])
        v["seat"] = x - half - 29 * v["back"] + np.maximum(0, y + 34) * 0.81
        piece.seam(v["seat"] - 6, 3)
        piece.cut(v["seat"], INSERT)
        piece.seam(v["hem"] - 52, 5)
        pad = fade(0, -26, v["seat"]) * fade(-213, -135, v["y"]) * v["back"]
        pad *= fade(5, 28, abs(v["x"]))
        v["outer"] += 0.005 * pad[:, None] * v["normal"]


def bake(model):
    """Recess the waist under shirts without changing the UVs or weights at exposed hems."""
    block = Block(model)
    for index, cut in CUTS.items():
        piece = block.piece(block.legs)
        weights.stride(piece, block, waist=(0.080, 0))
        finish.prepare(piece, block, cut.ease, lower=True, thickness=0.0008)
        fit_waist(piece, block.hip)
        outline(piece, block, cut)
        if cut.style in ("boxer", "brief"):
            fly(piece, cut)
        elif cut.style == "sprint":
            pocket(piece)
        elif cut.style in ("ski", "johns"):
            winter(piece, block, cut)
        else:
            sport(piece, cut)
        hems.loosen(piece, cut.ease if cut.style in ("boxer", "split") else 0)
        finish.skin(piece, model, f"waist{index}")
        finish.skin(piece, model, f"legs{index}", LEGS)
        if cut.style in ("boxer", "johns"):
            notions.attach(piece, "boxer")
        hems.garment(piece, model, f"briefs{index}")

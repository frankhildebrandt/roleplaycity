"""Draft unfastened jackets from the same weighted block as the shirts below them."""

import numpy as np

from coats.cuts import CUTS, Cut
from coats.details import back
from coats.stage import cape
from coats.tailor import draft
from complexion import fade
from gltf import normals
from layers_mesh import relax
from separates.lapels import decorate
from tops.sewing import garment, sew
from underwear.finish import back_ease
from underwear.panels import BAND, LEGS, STITCH


CLASSICS = {
    2: Cut("quilted", "stand", 1.86, 47, 29, 49, 37, 10, 25),
    3: Cut("blazer", "lapel", 1.87, 30, 21, 28, 62, 8, 8),
    4: Cut("utility", "shirt", 1.81, 32, 24, 37, 16, 5, 35),
}
PULLOVERS = {"record", "wind", "fan", "studio"}
VESTS = {"moth", "down", "fishing"}


def front(piece, cut):
    """Run a continuous opening from the throat to the turned hem, including the lining."""
    v = piece.values
    x, y = abs(v["outer"][:, 0]) * 1000, v["y"]
    width = 60 if cut.collar == "lapel" else 67
    shape = np.interp(y, [0, 94, 237, 355, 525], [69, 84, width, width - 9, width + 15])
    v["gap"] = np.maximum(x - shape, 1000 * (v["outer"][:, 2] + 0.051))
    piece.cut(v["gap"], LEGS)
    if cut.style in VESTS:
        armhole = 165 + np.clip(v["y"] * 0.055, 0, 22) - abs(v["x"])
        piece.cut(np.maximum(armhole, np.minimum(v["y"] - 178, 215 - abs(v["x"]))), LEGS)
    if cut.style == "nova":
        piece.cut(203 - v["y"] - v["x"] * 0.035, LEGS)
    piece.binding(v["gap"], 13, STITCH)
    piece.seam(v["gap"] - 17, 4, BAND)
    piece.binding(v["neck"], 10, BAND)
    piece.binding(v["wrist"], cut.cuff, STITCH)
    piece.binding(v["hem"], cut.hem, BAND)
    if cut.style in ("varsity", "baseball"):
        piece.cut(166 + 0.18 * v["y"] - abs(v["x"]), BAND)
        piece.seam(v["hem"] - cut.hem - 10, 6, BAND)
    if cut.style == "signal":
        for level in (216, 350):
            piece.seam(v["y"] - level, 44, BAND)
        piece.cut(abs(abs(v["x"]) - 113) - 16, BAND)
    if cut.style in ("down", "quilted"):
        for level in range(72, 462, 65):
            piece.seam(v["y"] - level, 4)


def bib(piece, narrow):
    """Leave the arms and the fabric between the suspenders entirely to the chosen shirt."""
    v = piece.values
    x, y = abs(v["x"]), v["y"]
    band = 19 if narrow else 24
    side = 94 if narrow else 111
    strap = band - abs(x - np.interp(y, [-20, 100, 362], [102, 79, 111]))
    panel = np.minimum(side + 0.12 * (y - 105) - x, y - 105 - 235 * v["back"])
    v["bib"] = np.maximum(strap, panel)
    piece.cut(v["bib"], LEGS)
    piece.cut(178 - abs(v["x"]), LEGS)
    piece.binding(v["bib"], 9, STITCH)
    piece.binding(v["hem"], 28, BAND)


def ease(piece, block, cut):
    """Offset the uncut block, so new edges and their shape targets keep matching interpolation."""
    v = piece.values
    clearance = 0.009 + 0.008 * fade(200, 125, abs(v["x"]))
    armhole = np.hypot(abs(v["x"]) - 175, v["y"] - 102)
    clearance += 0.012 * fade(132, 38, armhole)
    if cut.style == "quilted":
        clearance += 0.006 * np.cos((v["y"] - 39.5) * (2 * np.pi / 65))
    v["outer"] += clearance[:, None] * relax(v["clothNormal"], piece.faces, 12)
    x, y, z = piece.points.T
    v["outer"][:, 2] += 0.58 * back_ease(y, z, block.hip) * fade(0.255, 0.182, abs(x))
    v["clothNormal"] = normals(v["outer"], piece.faces)


def layer(block, name, cut):
    """Allow for a second garment and its raised trim, then turn the edges back by five millimetres."""
    if cut.style == "cape":
        piece = draft(block, cut)
    else:
        cut = cut._replace(chest=max(cut.chest, 30), arm=max(cut.arm, 22))
        piece = draft(block, cut, ease)
    v = piece.values
    guide = sew(piece, block.model)
    if cut.style == "cape":
        count = len(guide.faces)
        cape(guide, block)
        del guide.faces[:count], guide.trim[:count]
        garment(block.model, name, guide, piece)
        return
    if cut.style in ("bib", "overalls"):
        bib(piece, cut.style == "overalls")
    else:
        front(piece, cut)
    piece.points[:] = v["outer"] - 0.005 * v["clothNormal"]
    shell = sew(piece, block.model)
    if cut.style not in ("bib", "overalls", "nova"):
        back(shell, block.shoulder, cut.style)
    decorate(shell, guide, block.shoulder, cut)
    garment(block.model, name, shell, piece)


def bake(block):
    for index, cut in CLASSICS.items():
        layer(block, f"jacket{index}", cut)
    for index, cut in CUTS.items():
        if cut.style not in PULLOVERS:
            layer(block, f"openCoat{index}", cut)
    layer(block, "openCoat22", CUTS[14]._replace(style="overalls", drop=11))

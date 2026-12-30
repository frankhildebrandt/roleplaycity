"""Draft unfastened jackets from the same weighted block as the shirts below them."""

import numpy as np

from coats.cuts import CUTS, Cut
from coats.details import back
from coats.edges import release
from coats.fit import ease, measures
from coats.stage import cape
from coats.tailor import draft
from complexion import fade
from gltf import normals
from separates.lapels import decorate
from tops.sewing import garment, sew
from underwear.panels import BAND, LEGS, STITCH


CLASSICS = {
    2: Cut("quilted", "stand", 1.86, 47, 29, 49, 37, 10, 25),
    3: Cut("blazer", "lapel", 1.87, 30, 21, 28, 62, 8, 8),
    4: Cut("utility", "shirt", 1.81, 32, 24, 37, 16, 5, 35),
}
PULLOVERS = {"record", "wind", "fan", "studio"}
VESTS = {"moth", "down", "fishing"}
BIBS = {"bib", "overalls"}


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
        v["hem"] = 203 - v["y"] - v["x"] * 0.035
        piece.cut(v["hem"], LEGS)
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


def classic_ease(piece, block, cut):
    """Clear the back pockets and carry the blazer over the undershirt along the spine."""
    ease(piece, block, cut)
    outer = piece.values["outer"]
    x, y, z = outer.T
    depth = 0.026 if block.model.gender == "male" else 0.016
    rise = 0.035
    if cut.style == "blazer":
        rise = 0.055 + 0.090 * fade(0.115, 0.030, abs(x))
    room = depth * fade(rise, -0.070, y - block.hip) * fade(-0.080, 0.015, z)
    x += room * x / 0.185
    z += room * (z + 0.026) / 0.130
    piece.values["clothNormal"] = normals(outer, piece.faces)


def layer(block, name, cut, fit=ease):
    """Allow for a second garment and its raised trim, then turn the edges back by five millimetres."""
    if cut.style == "cape":
        piece = draft(block, cut)
    else:
        piece = draft(block, measures(cut), fit)
    v = piece.values
    guide = sew(piece, block.model)
    if cut.style == "cape":
        count = len(guide.faces)
        cape(guide, block)
        del guide.faces[:count], guide.trim[:count]
        garment(block.model, name, guide, piece)
        return
    if cut.style in BIBS:
        bib(piece, cut.style == "overalls")
    else:
        front(piece, cut)
    piece.points[:] = v["outer"] - 0.005 * v["clothNormal"]
    shell = sew(piece, block.model)
    release(shell, piece, armhole=cut.style in VESTS | BIBS, thickness=5)
    if cut.style not in BIBS and cut.style != "nova":
        back(shell, block.shoulder, cut.style)
    decorate(shell, guide, block.shoulder, cut)
    garment(block.model, name, shell, piece)


def bake(block):
    for index, cut in CLASSICS.items():
        layer(block, f"jacket{index}", cut, classic_ease)
    for index, cut in CUTS.items():
        if cut.style not in PULLOVERS:
            layer(block, f"openCoat{index}", cut)
    layer(block, "openCoat22", CUTS[14]._replace(style="overalls", drop=11))

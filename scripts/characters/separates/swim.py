"""Use the original swim patterns on each side of the underwear waist seam."""

import numpy as np

from complexion import fade
from swimwear import cuts, panels, tailor
from swimwear.build import fabric
from swimwear.details import decorate
from swimwear.hems import swim_shell
from tops.sewing import sew
from underwear.finish import back_ease, prepare, skin
from underwear.panels import CLOTH, LEGS, SKIN


def waistband(piece, hip):
    """Turn a straight, weighted hem under the trouser rim instead of using a row of face centres."""
    for level in (71, 44, 27, 16, 5):
        piece.material.fill(CLOTH)
        piece.cut(1000 * (piece.points[:, 1] - hip) - level, LEGS)
    h = piece.points[:, 1] - hip
    taper = 0.069 * fade(0.13, 0.047, h) + 0.33 * fade(0.034, 0.009, h)
    taper *= fade(0.32, 0.22, abs(piece.points[:, 0]))
    for points in (piece.points, piece.values["outer"]):
        points[:, 0] *= 1 - taper
        points[:, 2] -= taper * (points[:, 2] + 0.030)


def covered(block, cut, index):
    """Give the one-piece suit the same lumbar curve as the waist exposed below a crop top."""
    piece = tailor.tailor(block, cut)
    v = piece.values
    _, y, z = piece.points.T
    v["underShirt"] = (0.0014 * v["normal"] - (v["outer"] - piece.points)) * fade(0.04, 0.145, y - block.hip)[:, None]
    v["outer"][:, 2] += back_ease(y, z, block.hip)
    panels.suits(piece, cut.style)
    shell = sew(piece, block.model)
    decorate(shell, block, cut)
    fabric(shell, block.model, piece, index, "swimLayer")


def separate(cut, top):
    """Keep each hem clear of the shared waist loop, 137 to 162 millimetres above the hip."""
    if not top:
        return cut._replace(rise=min(130, cut.rise))
    if cut.style == "brief":
        return cut._replace(drop=283)
    if cut.style == "board":
        return cut._replace(drop=350)
    return cut


def half(block, cut, index, top):
    """Keep long tank tops below the join, but never export two copies of the exposed waist."""
    model = block.model
    cut = separate(cut, top)
    selected = block.legs
    if top:
        y = block.values["points"][block.faces, 1].mean(axis=1)
        selected = ~block.legs | (y > block.hip + (0.020 if cut.drop else -0.110))
    piece = block.piece(selected)
    region = np.broadcast_to(block.legs[selected, None, None], (*piece.uv.shape[:2], 1))
    piece.uv = np.concatenate((piece.uv, region), axis=2)
    cuts.upper(piece, block, cut)
    cuts.lower(piece, block, cut)
    prepare(piece, block, lower=not top)
    tailor.shape(piece, block, cut, top=top, bottom=not top)
    v = piece.values
    if top:
        if not cut.drop:
            waistband(piece, block.hip)
        v["underShirt"] = 0.0016 * v["normal"] - (v["outer"] - piece.points)
        v["rise"].fill(-1000)
        v["leg"].fill(1000)
    else:
        v["neck"].fill(1000)
        v["arm"].fill(1000)
        v["hem"].fill(-1000)
    tailor.edges(piece, cut)
    panels.suits(piece, cut.style)
    panels.bikinis(piece, cut.style)
    panels.beach(piece, cut.style)
    if top:
        piece.material[(piece.material == SKIN) & (piece.uv[:, 0, 2] > 0.5)] = LEGS
    piece.uv = piece.uv[:, :, :2]
    prefix = "swimTop" if top else "swimBottom"
    shell = sew(piece, model) if top else swim_shell(piece, model, cut.style)
    ornaments = len(shell.rows)
    decorate(shell, block, cut, top=top, bottom=not top)
    if top:
        depth = 3 * (len(model.deltas) + 1) + 2
        for row in shell.rows[ornaments:]:
            row[:, depth] -= 0.023 * np.sign(row[:, 2])
    fabric(shell, model, piece, index, prefix)
    skin(piece, model, f"{prefix}Trim{index}")
    if not top:
        skin(piece, model, f"swimBottomLegs{index}", LEGS)


def bake(block):
    """Keep dresses and wetsuits whole. A swimming suit needs a tucked cut under trousers."""
    for index, cut in cuts.CUTS.items():
        if index in (2, 3, 4):
            covered(block, cut, index)
        if cut.drop or index in (2, 3, 4):
            half(block, cut, index, True)
        if cut.drop:
            half(block, cut, index, False)

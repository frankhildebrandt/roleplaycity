"""Draft the twelve evening cuts in millimetres relative to the shoulder."""

import numpy as np

from complexion import fade
from layers_mesh import relax
from underwear.bras import scoop
from underwear.panels import BAND, LACE, SKIN, STITCH

from .cuts import Cut
from .halters import halter
from .tailor import cuff, drape, shape, waist


CUTS = {
    43: Cut("chains", 447, 19, 232, 98, 141, 0, 10, 11, 12),
    44: Cut("cowl", 441, 111, 32, 113, 0, 0.26, 16, 8, 8),
    45: Cut("tux", 434, 129, 10, 83, 163, 0, 12, 9, 9),
    46: Cut("ring", 438, 83, 118, 62, 94, 0, 9, 10, 20),
    47: Cut("busk", 413, 104, 108, 0, 0, 0, 8, 15, 13),
    48: Cut("harness", 428, 7, 9, 77, 0, 0.46, 9, 15, 23),
    49: Cut("tavern", 422, 88, 59, 99, 0, 0.66, 10, 19, 11),
    50: Cut("knot", 269, 108, 7, 84, 0, 1.65, 16, 14, 8),
    51: Cut("net", 441, -9, -15, 77, 0, 1.86, 8, 18, 19),
    52: Cut("slash", 432, 52, 48, 96, 142, 0, 12, 8, 8),
    53: Cut("concert", 456, 30, 11, 101, 0, 0.86, 15, 18, 19),
    54: Cut("cape", 434, 59, 54, 95, 155, 0.77, 12, 12, 9),
}


def openings(cut, x, y, back):
    """Keep the back independent of the front, even for the crossed and one-sleeve cuts."""
    side, style = abs(x), cut.style
    if style == "ring":
        neck, arm = halter(cut, x, y, back)
        width = np.interp(y, [-131, -114, -65, 0, 49], [183, 121, 35, 67, 109])
        throat = side - 0.50 * (cut.front + y)
        return np.maximum(neck, throat - 250 * back), np.minimum(arm, width - side + 250 * back)
    if style == "busk":
        points = np.interp(side, [0, 43, 94, 142, 180], [-cut.front, -76, -24, -77, -124])
        return (1 - back) * points - back * cut.back - y, 179 - side
    radius = 21 if style == "tavern" else 71
    front = scoop(side, y, cut.inside, -cut.front, radius)
    rear = scoop(side, y, cut.inside, -cut.back, 95 if style == "chains" else radius)
    if style == "cowl":
        front = np.maximum(side - cut.inside, 0.0105 * side**2 - cut.front - y)
    if style in ("tux", "knot"):
        slope = 1.55 if style == "tux" else 1.94
        front = np.maximum(side - cut.inside, (slope * side - cut.front - y) / np.hypot(slope, 1))
    if style in ("slash", "cape"):
        run = x if style == "cape" else -x
        front = np.maximum(run - cut.inside, 0.47 * run - cut.front - y)
        rear = np.maximum(run - cut.inside, 0.36 * run - cut.back - y)
    span = cut.outside + (183 - cut.outside) * np.clip((26 - y) / 170, 0, 1)**2
    return front + back * (rear - front), span - side


def hem(cut, x, y, back):
    """Leave a turned edge under each hip point and keep long sleeves out of the hem."""
    distance, side = y + cut.drop, abs(x)
    if cut.style == "chains":
        distance += 14 * back - 20 * fade(80, 175, side)
    elif cut.style == "cowl":
        distance += 0.15 * x
    elif cut.style == "tux":
        distance += 31 * np.maximum(0, 1 - abs(side - 64) / 67) * (1 - back)
    elif cut.style in ("ring", "tavern"):
        distance += 19 * np.cos(x * 0.028) * (1 - back)
    elif cut.style == "busk":
        distance += (1 - back) * 55 * np.maximum(0, 1 - side / 107)
    elif cut.style == "knot":
        distance += 131 * back
        distance -= 45 * np.exp(-((x - 27) / 78)**2) * (1 - back)
    elif cut.style == "slash":
        distance += 0.14 * x + 12 * np.sin(x * 0.069) - 7 * np.cos(0.13 * x)
    elif cut.style == "concert":
        distance += 10 * back - 33 * fade(94, 180, side)
    elif cut.style == "cape":
        distance -= 0.19 * x
    return np.maximum(distance, side - 226)


def finish(piece, cut):
    """Use a continuous underlay for the laced panel, diamond mesh and torn bands."""
    v, style = piece.values, cut.style
    if style != "cowl":
        piece.binding(v["neck"], cut.binding, LACE if style == "tavern" else BAND)
    if style != "slash":
        piece.binding(v["hem"], cut.hem, BAND)
    if cut.sleeve:
        width = {"tavern": 25, "knot": 42, "net": 35, "concert": 22, "cape": 27}.get(style, 12)
        piece.binding(v["arm"], width, LACE if style == "cape" else STITCH)
    if style == "tavern":
        piece.cut(141 - abs(v["x"]) - 0.32 * v["y"], BAND)
    if style == "harness":
        piece.seam(v["y"] + 291, 28, BAND)
    if style == "net":
        lattice = abs(v["x"]) + 0.94 * abs(v["y"] + 136) - 107
        piece.cut(np.maximum(lattice, 170 * (v["back"] - 0.4)), BAND)


def tailor(block, cut):
    """Cut through one continuous garment and turn the exposed skin under the trouser band."""
    piece = block.piece(block.values["points"][block.faces, 1].mean(axis=1) > block.hip - 0.115)
    x, y, z = piece.points.T
    x, y = x * 175 / block.width, (y - block.shoulder) * 1000
    back = fade(-0.055, 0.008, z)
    neck, arm = openings(cut, x, y, back)
    arm = np.maximum(arm, np.minimum(-y - 168, 214 - abs(x)))
    if cut.sleeve:
        sleeve = np.maximum(cuff(piece.points, block.model.joints, cut.sleeve), 190 - abs(x))
        arm = np.where(x > 0, sleeve, arm) if cut.style == "cape" else sleeve
    v = piece.values
    if cut.style == "knot":
        back = fade(-0.109, -0.010, z) * fade(226, 176, abs(x))
    v.update(x=x, y=y, back=back, neck=neck, arm=arm, hem=hem(cut, x, y, back))
    shape(piece, block, cut)
    drape(piece, cut)
    fullness(piece, cut.style)
    for edge in ("hem", "arm", "neck"):
        piece.cut(v[edge], SKIN)
    waist(piece, block.hip, SKIN)
    finish(piece, cut)
    if cut.style == "knot":
        tuck_front(piece, block.hip)
    return piece


def tuck_front(piece, hip):
    """Recess the exposed waist under high briefs without moving the knot or its turned edge."""
    v = piece.values
    x, y, z = piece.points.T
    inset = 0.014 * fade(0.157, 0.088, y - hip) * fade(-10, -22, v["hem"]) * (1 - v["back"])
    angle = np.arctan2(x, z + 0.035)
    x -= inset * np.sin(angle)
    z -= inset * np.cos(angle)


def fullness(piece, style):
    """Give the blouse tail room over the hips and shape the sleeves, cuffs and cape."""
    v = piece.values
    side = abs(v["x"])
    if style in ("concert", "cowl"):
        x, _, z = piece.points.T
        angle = np.arctan2(x, -z - 0.035)
        free = fade(-128, -298, v["y"]) * fade(215, 164, side)
        spread = 0.015 + 0.019 * np.sin(angle)**2 if style == "concert" else 0.017
        radius = free * (spread + 0.005 * np.cos(9 * angle))
        v["outer"][:, 0] += radius * np.sin(angle)
        v["outer"][:, 1] += 0.009 * free * np.cos(5 * angle)
        v["outer"][:, 2] -= radius * np.cos(angle)
    if style in ("tavern", "knot"):
        puff = np.exp(-((v["arm"] - 78) / 51)**2) * fade(188, 240, side)
        v["outer"] += (0.030 * puff)[:, None] * relax(v["normal"], piece.faces, 5)
    if style == "knot":
        x, _, z = piece.points.T
        angle = np.arctan2(x, z + 0.035)
        tail = fade(-238, -400, v["y"]) * v["back"]
        v["outer"][:, 0] += 0.024 * tail * np.sin(angle)
        v["outer"][:, 1] -= 0.086 * tail
        v["outer"][:, 2] += 0.024 * tail * np.cos(angle)
    if style in ("concert", "cape"):
        spread = 0.042 if style == "cape" else 0.027
        radius = spread * fade(197, 0, v["arm"]) * fade(189, 261, side)
        v["outer"] += radius[:, None] * relax(v["normal"], piece.faces, 5)

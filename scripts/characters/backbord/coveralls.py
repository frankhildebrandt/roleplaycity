"""Fit eight long suits and two short one-pieces to the same neck and wrist seams."""

import numpy as np

from bottoms.pattern import Pattern
from complexion import fade
from costumes.block import Block
from costumes.cuts import Cut
from costumes.fabric import ACCENT, BAND, STITCH, Suit
from costumes.pack import fabric_uvs
from underwear.block import Block as LegBlock
from underwear.panels import Panels, SKIN
from workshop.coveralls import assemble, binding_distance, foundation, leg_shape

from . import street, works


# Neck, sleeve, hem, chest and cuff ease. Radii from upper thigh to ankle in millimetres.
LONG = {
    26: (Cut(works.welder, "high", 1.84, 0.097, 0.023, 0.011, 0), (112, 104, 100, 91, 83)),
    27: (Cut(works.carpenter, "shirt", 1.10, 0.083, 0.010, 0.012, 0), (103, 91, 77, 89, 116)),
    28: (Cut(works.chef, "high", 1.26, 0.121, 0.016, 0.019, 0), (106, 101, 86, 74, 64)),
    29: (Cut(works.rescue, "high", 1.75, 0.112, 0.017, 0.008, 0), (112, 104, 93, 82, 72)),
    30: (Cut(street.racing, "high", 1.88, 0.107, 0.010, 0.010, 0), (101, 92, 83, 73, 55)),
    31: (Cut(street.stage, "vee", 1.50, 0.084, 0.007, 0.043, 0), (95, 82, 73, 93, 124)),
    33: (Cut(works.waders, "round", 0.80, 0.095, 0.018, 0.006, 0), (121, 113, 101, 95, 77)),
    35: (Cut(street.skater, "round", 0, 0.139, 0.025, 0, 0), (120, 111, 91, 75, 51)),
}
SHORT = {
    32: Cut(street.courier, "round", 0.55, 0.68, 0.015, 0.008, 0.021),
    34: Cut(street.wrestling, "square", 0, 0.755, 0.004, 0, 0),
}


def shape(piece, block, pattern, cut):
    """Cinch the waist and shape the knee, trouser folds and ribbed jogger hems in bind space."""
    v = piece.values
    x, y, z = piece.points.T
    height = y - block.waist
    angle = np.arctan2(x, -z - 0.024)
    pleat = np.exp(-((height - 0.065) / 0.047)**2) * (1 + 0.26 * np.cos(angle * 16))
    amount = {"chef": 0.012, "racing": 0.009, "rescue": 0.016, "waders": 0.022}.get(cut.style, 0)
    ease = amount * (pleat - 0.54 * np.exp(-(height / 0.039)**2))
    ease *= fade(0.224, 0.158, abs(x)) * fade(0.149, 0.104, abs(height))
    x += ease * np.sin(angle)
    z -= ease * np.cos(angle)
    v.update(waist=1000 * height, hem=1000 * (y - block.hip * cut.hem))
    if cut.style in ("racing", "skater"):
        cx, cz = pattern.axis(v["depth"])
        ankle = np.exp(-((v["hem"] - 102) / 52)**2)
        puff = (0.37 if cut.style == "skater" else 0.21) * ankle * (1 + 0.34 * np.cos(8 * v["arc"]))
        x += puff * (x - np.sign(x) * cx)
        z += puff * (z - cz)
    if cut.style in ("welder", "rescue"):
        z -= 0.012 * np.exp(-((v["depth"] - 443) / 85)**2) * fade(1.37, 0.34, v["arc"])
    if cut.style == "skater":
        y -= 0.048 * fade(0.14, 0.025, abs(x)) * np.exp(-((v["depth"] - 142) / 104)**2)
    v.update(x=abs(x) * 1000, chest=1000 * (block.shoulder - y), back=fade(-0.078, 0.022, z))


def inlays(piece, style):
    """Split only the visible side of the cloth, so adjacent colours share the same rig."""
    v = piece.values
    piece.cut(v["hem"], SKIN)
    ankle = {"racing": 53, "skater": 68, "waders": 86, "chef": 29}.get(style, 13)
    cuff = {"carpenter": 36, "chef": 45, "racing": 49, "stage": 26, "skater": 11}.get(style, 20)
    piece.binding(v["hem"], ankle, BAND)
    piece.binding(v["neck"], 10, STITCH)
    piece.binding(v["arm"], cuff, ACCENT if style in ("racing", "stage", "skater") else BAND)
    if style == "welder":
        piece.cut(v["cuff"] - 254, ACCENT)
        panel = np.hypot(np.maximum(abs(v["depth"] - 454) - 71, 0), np.maximum(74 * v["arc"] - 67, 0)) - 25
        piece.cut(panel, BAND)
        piece.seam(v["chest"] - 85 + 0.18 * v["x"], 9, ACCENT)
        piece.seam(v["waist"] - 9, 29)
    elif style == "carpenter":
        neck = v["chest"] + 1.84 * v["x"] + 125 * v["back"] - 171
        armhole = 167 - v["x"] + np.maximum(v["chest"] - 179, 0)
        v["vest"] = np.minimum(neck, armhole)
        piece.seam(v["vest"], 7)
        piece.cut(v["vest"], ACCENT)
        piece.seam(v["waist"] + 25 - 0.30 * abs(v["x"] - 63), 9, BAND)
        piece.seam(v["waist"] + 49, 4)
    elif style == "chef":
        piece.seam(v["arm"] - 51, 4, ACCENT)
        piece.seam(v["waist"], 37, ACCENT)
        split = v["depth"] - 236 + 1.36 * np.maximum(81 - v["x"], 0)
        sides = v["x"] - 142 - 0.12 * v["depth"] + 320 * v["back"]
        v["apron"] = np.maximum.reduce((split, sides, v["waist"]))
        piece.seam(v["apron"], 5)
        piece.cut(v["apron"], ACCENT)
        piece.cut(v["waist"], BAND)
        piece.points[:, 2] -= 0.009 * fade(10, -5, v["apron"])
    elif style == "rescue":
        piece.seam(v["waist"] - 9, 42, ACCENT)
        piece.seam(v["depth"] - 695, 57, ACCENT)
        piece.seam(v["depth"] - 748, 12, ACCENT)
        piece.seam(v["cuff"] - 149, 47, ACCENT)
        piece.seam(v["chest"] + 0.59 * v["x"] - 143, 40, ACCENT)
    elif style == "racing":
        piece.seam(v["waist"], 54, BAND)
        piece.seam(v["cuff"] - 197, 71, BAND)
        v["gusset"] = np.maximum(119 - v["x"] - 16 * np.sin(v["chest"] * 0.017), -v["waist"] - 27)
        piece.cut(v["gusset"], ACCENT)
        rail = np.maximum(178 - v["x"] + 0.04 * v["depth"], -v["depth"] - 27)
        piece.cut(rail, BAND)
        piece.seam(v["depth"] - 398 + 29 * v["arc"], 16, ACCENT)
    elif style == "stage":
        piece.seam(v["waist"] - 22, 61, ACCENT)
        piece.seam(v["arm"] - 52, 8, ACCENT)
        piece.cut(np.maximum(183 - v["x"] + 0.18 * (778 - v["depth"]), 557 - v["depth"]), ACCENT)
    elif style == "waders":
        piece.seam(v["waist"], 44, BAND)
        piece.seam(v["chest"] - 167, 16, BAND)
        front = 109 - 0.10 * v["chest"]
        cross = abs(109 - 0.94 * v["chest"])
        braces = v["x"] - front - v["back"] * (cross - front)
        piece.seam(np.where(v["chest"] < 167, braces, 100), 39, BAND)
        piece.cut(v["chest"] - 167, ACCENT)
        piece.cut(np.maximum(abs(v["depth"] - 553) - 164, 71 * (v["arc"] - 1.16)), BAND)
    elif style == "skater":
        piece.seam(v["hem"] - 76, 8, ACCENT)
        piece.cut(np.maximum(171 - v["x"], v["depth"] - 249), BAND)
        piece.seam(v["neck"] - 32, 13, ACCENT)


def short(block, pattern, number, cut):
    """Use the original exposed leg mesh so either short suit still accepts socks and stockings."""
    shell, (neck, left, right, a, b) = block.sew(cut, number)
    rows, faces = shell.rows[0], shell.faces[0]
    points = rows[:, :3]
    piece = Panels(faces, np.zeros((*faces.shape, 2)), {
        "points": points, "rig": rows[:, 3:],
        "neck": binding_distance(points, [neck]), "arm": binding_distance(points, [left, right]),
        "hem": binding_distance(points, [a, b]),
    })
    v = piece.values
    piece.binding(v["neck"], 12, ACCENT)
    piece.binding(v["arm"], 17 if cut.sleeve else 10, BAND)
    piece.binding(v["hem"], 31 if cut.sleeve else 14, ACCENT)
    if cut.sleeve:
        x, y, _ = piece.points.T
        v["sling"] = 1000 * (block.shoulder - y + 1.54 * x) - 179
        piece.seam(v["sling"], 76, BAND)
        piece.seam(v["sling"] - 43, 4)
        piece.seam((piece.points[:, 1] - block.waist) * 1000, 38, BAND)
        piece.seam(v["hem"] - 38, 3)
    else:
        x, y, z = piece.points.T
        v["sweep"] = 139 - abs(x) * 1000 + 34 * np.sin((y - block.waist) * 13) + 60 * abs(z)
        piece.seam(v["sweep"] - 11, 4, ACCENT)
        piece.cut(v["sweep"], ACCENT)
    shell = Suit()
    shell.add(np.column_stack((piece.points, v["rig"])))
    shell.panel(piece.faces, piece.material[:, None])
    cut.decorate(shell, pattern, block)
    shell.save(block.model, number)


def bake(model):
    """Use the same upper-body attachments for full coveralls and the short sports cuts."""
    block, pattern = Block(model), Pattern(LegBlock(model))
    for number, (cut, radii) in LONG.items():
        piece = foundation(block, cut, number)
        leg_shape(piece, pattern, radii, cut.style)
        shape(piece, block, pattern, cut)
        inlays(piece, cut.style)
        assemble(piece, pattern, block, cut, number)
    for number, cut in SHORT.items():
        short(block, pattern, number, cut)
    fabric_uvs(model.library)

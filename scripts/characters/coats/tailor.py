"""Fit the yoke, waist and sleeves before cutting the contrast panels."""

import numpy as np

from complexion import fade
from gltf import normals
from layers_mesh import relax
from tops.tailor import folds
from underwear.bras import scoop
from underwear.finish import back_ease
from underwear.panels import BAND, LACE, LEGS, SKIN, STITCH
from underwear.weights import stride

from .fit import measures


def measure_arms(piece, model, sleeve):
    """Project onto both arm segments once for the shoulder puff, rolled cuffs and vest openings."""
    joints = model.joints
    axis = np.array([joints[name + "_r"] for name in ("upperarm", "lowerarm", "hand")])
    spans = np.diff(axis, axis=0)
    lengths = np.linalg.norm(spans, axis=1)
    points = piece.points.copy()
    points[:, 0] = abs(points[:, 0])
    offsets = points[:, None] - axis[:-1]
    along = np.sum(offsets * spans, axis=2) / lengths
    segment = int(sleeve >= 1)
    distance = (sleeve - segment) * lengths[segment] - along[:, segment]
    bones = [i for i, name in enumerate(joints) if name.startswith(("upperarm", "lowerarm", "hand"))]
    arm = piece.values["weights"][:, bones].sum(axis=1)
    piece.values.update(wrist=np.where(arm > 0.3, 1000 * distance, 1000), along=1000 * along[:, 0], arm=arm)


def sleeves(cut, along, wrist):
    """Gather sleeves above a knitted cuff or open them out into a bell."""
    room = cut.arm
    if cut.style == "kimono":
        return room + 70 * fade(125, 0, wrist)
    if cut.style == "wings":
        return room + 53 * fade(163, 2, wrist)
    if cut.style in ("short", "sailor", "western"):
        return room + 9 * fade(cut.cuff + 12, cut.cuff - 6, wrist)
    if cut.style == "racer":
        room += 6 * np.cos(along * 0.12) * fade(177, 229, along)
    if cut.style in ("zip", "knit", "flight"):
        room += 20 * np.exp(-((wrist - cut.cuff - 41) / 57)**2)
    if cut.style == "fan":
        return room + 68 * fade(195, 0, wrist)
    if cut.style == "studio":
        return room + 30 * fade(212, 0, wrist)
    if cut.style == "nova":
        room += 72 * np.exp(-((along - 70) / 88)**2)
    if cut.style == "baseball":
        room += 24 * fade(162, 119, along)
    if cut.style in ("skate", "bib", "garage", "rain"):
        return room + 7 * fade(cut.cuff + 16, cut.cuff, wrist)
    return 8 + (room - 8) * fade(cut.cuff - 8, cut.cuff + 29, wrist)


def hemline(style, x, back):
    """Curve the shirttails, slope the wrap or raise the front of the stage coat."""
    if style == "baseball":
        return -47 * fade(63, 168, abs(x))
    if style == "skate":
        return 29 * back - 28 * fade(125, 172, abs(x))
    if style == "rain":
        return 40 * back
    if style == "studio":
        return -0.24 * x
    if style == "fan":
        return 66 * (1 - back) * fade(100, 0, abs(x))
    if style == "tails":
        return back * (146 + 90 * fade(0, 60, abs(x)) - 128 * fade(115, 184, abs(x)))
    if style == "cape":
        return 0.3 * (x + 135)
    if style == "parka":
        return back * (18 + 75 * fade(0, 86, abs(x)) - 93 * fade(99, 175, abs(x)))
    if style == "knit":
        return 15 * fade(83, 163, abs(x))
    if style == "kimono":
        return 31 * np.cos(0.018 * x) + 35 * back
    if style == "western":
        return 43 * fade(151, 59, abs(x)) * (1 - back)
    if style == "tux":
        return -47 * (1 - back) * fade(115, 64, abs(x))
    if style == "compass":
        return 63 * back * fade(167, 66, abs(x))
    if style == "glass":
        return 42 * np.cos(0.030 * x) * back + 21 * fade(120, 45, abs(x))
    if style == "raven":
        return 94 * back * fade(154, 46, abs(x)) - 40 * fade(121, 177, abs(x))
    if style == "felt":
        return -101 * back * fade(45, 0, abs(x)) - 34 * (1 - back) * fade(151, 68, abs(x))
    if style == "trucker":
        return 29 * back - 24 * fade(132, 178, abs(x))
    return 0


def waist(piece, block, cut):
    """Ease the outer panels over the trousers independently of the recessed fitting block."""
    v = piece.values
    x, y, z = piece.points.T
    rise = y - block.hip
    angle = np.arctan2(x, -1.48 * (z + 0.029))
    extra = hemline(cut.style, v["x"], v["back"])
    blend = fade(0.137, -0.045, rise) * fade(0.300, 0.233, abs(x))
    spread = 0.001 * (cut.sweep * 0.47 + np.clip(0.23 * (cut.drop + extra - 40), 0, 46))
    width = (0.174 if block.model.gender == "male" else 0.187) + spread
    depth = 0.134 + 0.72 * spread + 0.009 * np.sin(angle)**2
    pleat = (0.002 + 0.00009 * cut.chest) * np.cos(11 * angle)
    shift = (cut.drop + extra - 45) * blend
    v["outer"][:, 0] += blend * ((width + pleat) * np.sin(angle) - v["outer"][:, 0])
    v["outer"][:, 2] += blend * (-(depth + pleat) * np.cos(angle) - 0.022 - v["outer"][:, 2])
    if cut.style == "fan":
        v["outer"][:, 2] += 0.74 * back_ease(y, z, block.hip) * fade(0.171, 0.080, abs(x))
    v["outer"][:, 1] -= shift * 0.001
    v["hem"] = 1000 * (v["outer"][:, 1] - block.hip) + cut.drop + extra
    v["untucked"] = piece.points.copy()
    v["untucked"][:, 1] -= shift * 0.001
    piece.points[:, [0, 2]] -= 0.36 * blend[:, None] * (piece.points[:, [0, 2]] + [0, 0.03])


def hip_weights(piece, block):
    """Bend the finished cloth with the shirt and trousers below it, keeping sleeves independent."""
    v = piece.values
    arms = abs(v["x"]) > 260
    sleeves = v["weights"][arms]
    stride(piece, block, v["outer"])
    v["weights"][arms] = sleeves


def shape(piece, block, cut):
    """Keep ease small in the armpit and smooth the cloth independently of the skin."""
    v = piece.values
    x, y, z = piece.points.T
    side = abs(x)
    armhole = np.hypot(side - block.width, y - block.shoulder + 0.098)
    arm = fade(152, 238, abs(v["x"]))
    room = cut.chest + (sleeves(cut, v["along"], v["wrist"]) - cut.chest) * arm
    if cut.style in ("fan", "studio", "kimono", "wings"):
        wave = folds(piece.points, block.model, cut.sleeve, v["wrist"])
        room += (9 * wave - 14) * fade(170, 0, v["wrist"])
    if cut.style == "down":
        room += 11 * np.cos(v["y"] * 0.072) * (1 - arm)
    if cut.style == "watch":
        quilt = 9 * np.cos((v["y"] - 26) * (2 * np.pi / 58))
        room += quilt * (1 - arm) * (0.33 + 0.67 * fade(43, 125, abs(v["x"])))
    if cut.style in ("bomber", "record", "wind", "zip", "fleece", "parka", "rally"):
        room += 6 * fade(92, 240, v["y"]) * (1 - arm)
    room = 5 + (room - 5) * fade(0.044, 0.123, armhole) * fade(0, 94, v["neck"])
    outward = relax(v["normal"], piece.faces, 24)
    v["outer"] = piece.points + 0.001 * room[:, None] * outward
    if cut.style in ("bomber", "record", "wind", "down", "skate", "rain", "baseball", "garage"):
        drape = fade(70, 235, v["y"]) * fade(443, 335, v["y"])
        loose = 0.019 + cut.chest * 0.0009
        v["outer"][:, 0] *= 1 + loose * drape * fade(0.26, 0.012, v["arm"])
    waist(piece, block, cut)
    hip_weights(piece, block)
    v["clothNormal"] = normals(v["outer"], piece.faces)


def panels(piece, cut):
    """Assign the fixed shirt, cuff, ribbing and inset strips on the welded jacket surface."""
    v, style = piece.values, cut.style
    piece.binding(v["neck"], 13, BAND)
    piece.binding(v["wrist"], cut.cuff, LACE if style == "fan" else STITCH)
    piece.binding(v["hem"], cut.hem, LACE if style == "nova" else BAND)
    if style in ("varsity", "moth", "down", "fishing", "bib", "cape"):
        piece.cut(171 + 0.17 * v["y"] - abs(v["x"]), BAND)
    if style == "baseball":
        piece.cut(np.maximum(143 - v["along"], 210 - abs(v["x"])), BAND)
    if style in ("skate", "baseball", "moth", "guild", "tails", "nova"):
        width = {"skate": 54, "baseball": 39, "moth": 12, "guild": 9, "tails": 29, "nova": 33}[style]
        opening = np.maximum(width, 70 - 0.39 * v["y"])
        if style == "nova":
            opening += 170 * fade(152, 233, v["y"])
        piece.cut(np.maximum(abs(v["x"]) - opening, 180 * (v["back"] - 0.5)), BAND)
    if style in ("varsity", "fox"):
        piece.seam(v["hem"] - cut.hem - 10, 7, BAND)
    if style == "signal":
        for level in (216, 350):
            piece.seam(v["y"] - level, 44, BAND)
        stripe = abs(abs(v["x"]) - 105 + 0.06 * v["y"])
        piece.cut(np.maximum(stripe - 20, v["y"] - 216), BAND)
    if style == "bib":
        strap = abs(abs(v["x"]) - 105 + 0.20 * v["y"])
        piece.cut(np.maximum(strap - 23, v["y"] - 63), STITCH)


def draft(block, cut, ease=None):
    """Take the same neck and wrist seam positions as the other adult separates."""
    above = block.values["points"][block.faces, 1].mean(axis=1) > block.hip - 0.115
    piece = block.piece(above)
    x, y, z = piece.points.T
    x = x * 175 / block.width
    y = (block.shoulder - y) * 1000
    back = fade(-0.066, 0.015, z)
    neck = scoop(abs(x), -y, 77, 7 + 11 * back, 65)
    v = piece.values
    v.update(x=x, y=y, back=back, neck=neck)
    measure_arms(piece, block.model, cut.sleeve)
    shape(piece, block, cut)
    if ease:
        ease(piece, block, cut)
    piece.cut(1000 * (piece.points[:, 1] - block.hip) + 45, LEGS)
    piece.cut(v["wrist"], SKIN)
    piece.cut(v["neck"], SKIN)
    return piece


def tailor(block, cut):
    """Use a closer hooded pullover and keep the windbreaker's room for movement."""
    if cut.style in ("record", "wind"):
        cut = measures(cut, "regular" if cut.style == "record" else "loose")
    piece = draft(block, cut)
    panels(piece, cut)
    return piece

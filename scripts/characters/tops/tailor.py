"""Fit the top, then cut both materials along a single set of weighted edges."""

import numpy as np

from complexion import fade
from gltf import normals
from layers_mesh import relax
from underwear.finish import back_ease
from underwear.panels import BAND, CLOTH, LACE, LEGS, SKIN, STITCH
from underwear.weights import stride

from .cuts import hemline, openings
from .sport import inserts
from .waists import release_tip


FLARES = {
    "bell": (174, 33), "heart": (82, 22), "candy": (91, 13),
    "lace": (91, 23), "cape": (197, 34), "concert": (197, 21),
}


def cuff(points, joints, length):
    """Measure the end of the sleeve perpendicular to its own arm segment."""
    shoulder, elbow, wrist = (joints[name + "_r"] for name in ("upperarm", "lowerarm", "hand"))
    segment = int(length >= 1)
    a, b = ((shoulder, elbow), (elbow, wrist))[segment]
    span = np.linalg.norm(b - a)
    right = points.copy()
    right[:, 0] = abs(right[:, 0])
    return 1000 * ((length - segment) * span - (right - a) @ ((b - a) / span))


def folds(points, model, sleeve, distance):
    """Twist five uneven flutes around each arm segment, mirrored about the spine."""
    arm = [model.joints[bone + "_r"] for bone in ("upperarm", "lowerarm", "hand")]
    segment = int(sleeve >= 1)
    axis = arm[segment + 1] - arm[segment]
    side = np.cross(axis, [0, 0, 1])
    radial = points.copy()
    radial[:, 0] = abs(radial[:, 0])
    radial -= arm[segment]
    angle = np.arctan2(radial @ np.cross(side, axis) / np.linalg.norm(axis), radial @ side)
    return np.cos(5 * angle + 0.009 * distance + 0.5 * np.sin(angle))


def loose_sleeve(cut):
    """Keep puffed sleeves gathered in their cuffs and leave ordinary short sleeves open."""
    short = 0 < cut.sleeve < 1 and cut.ease >= 8
    return cut.style in FLARES or (short and cut.style not in ("blouse", "tavern", "carmen", "braid"))


def fullness(piece, model, cut):
    """Release soft folds around the real sleeve, even where its cutting plane crosses the torso."""
    v = piece.values
    arms = [i for i, name in enumerate(model.joints) if name.startswith(("upperarm", "lowerarm", "hand"))]
    v["sleeve"] = v["weights"][:, arms].sum(axis=1)
    if cut.style == "cape":
        v["sleeve"][v["x"] < 0] = 0
    if cut.style not in FLARES:
        return 0
    depth, extra = FLARES[cut.style]
    reach = fade(164, 232, abs(v["x"])) * fade(0.20, 0.84, v["sleeve"])
    release = fade(depth, 0, v["arm"]) * reach
    wave = folds(piece.points, model, cut.sleeve, v["arm"])
    return extra * release * (1 + 0.19 * release * wave)


def hip_weights(piece, block):
    """Match the trouser weights on the uncut hip block, keeping sleeves and hands independent."""
    v = piece.values
    arms = abs(v["x"]) > 260
    hands = v["weights"][arms]
    stride(piece, block)
    v["weights"][arms] = hands


def shape(piece, block, cut):
    """Keep ease off the armpits and let loose cloth bridge the navel at every build."""
    hip_weights(piece, block)
    v = piece.values
    points = piece.points
    x, y, z = points.T
    armhole = np.hypot(abs(x) - block.width, y - block.shoulder + 0.098)
    ease = 5 + (cut.ease - 5) * fade(0.045, 0.125, armhole)
    if cut.style == "blouse":
        puff = np.exp(-((v["arm"] - 78) / 57)**2) * fade(155, 227, abs(v["x"]))
        ease += 43 * puff * fade(0.042, 0.102, armhole)
    if cut.style in ("surplice", "tie"):
        ease += 24 * np.exp(-((v["arm"] - 88) / 57)**2) * fade(222, 277, abs(v["x"]))
    if cut.style == "carmen":
        ease += 16 * np.exp(-((v["neck"] - 47) / 33)**2) * fade(0.048, 0.098, armhole)
        ease += 13 * np.exp(-((v["arm"] - 62) / 45)**2) * fade(188, 240, abs(v["x"]))
    if cut.style in ("fisher", "sailor", "hood", "muscle", "jersey", "track", "shirt",
                     "baseball", "polo", "tie", "crochet"):
        smooth = fade(-145, -270, v["y"]) * fade(200, 145, abs(v["x"]))
        ease += smooth * (10 + 3 * np.cos(10 * np.arctan2(x, -z - 0.035)))
    outward = relax(v["normal"], piece.faces, 5)
    outward[:, 0] *= fade(0, 0.045, abs(x))
    if loose_sleeve(cut):
        ease += fullness(piece, block.model, cut)
    v["outer"] = points + 0.001 * ease[:, None] * outward


def drape(piece, cut):
    """Bridge the bralette clasp and let looser fabrics fall clear of the waist."""
    v = piece.values
    x, _, z = piece.points.T
    bridge = fade(0.079, 0.032, abs(x)) * fade(-0.070, -0.115, z)
    bridge *= fade(-34, -95, v["y"]) * fade(-245, -181, v["y"])
    v["outer"][:, 2] -= np.maximum(0, 0.017 - (z - v["outer"][:, 2])) * bridge
    if cut.style in ("baseball", "tie", "crochet"):
        angle = np.arctan2(x, -z - 0.035)
        flare = fade(-145, -321, v["y"]) * fade(216, 152, abs(v["x"]))
        fall = (0.011 + 0.005 * np.cos(9 * angle)) * flare
        v["outer"][:, 0] += fall * np.sin(angle)
        v["outer"][:, 1] += 0.005 * flare * np.cos(6 * angle)
        v["outer"][:, 2] -= fall * np.cos(angle)


def waist(piece, hip, material=CLOTH):
    """Turn exposed skin under the belt without extending the waist cuts across a finished shirt."""
    for level in (49, 44, -8):
        piece.material[piece.material == LEGS] = material
        piece.cut(1000 * (piece.points[:, 1] - hip) - level, LEGS, material)
    piece.values["untucked"] = piece.points.copy()
    x, y, z = piece.points.T
    piece.values["waistHeight"] = (y - hip) * 1000
    back = back_ease(y, z, hip)
    angle = np.arctan2(abs(x), -z - 0.033)
    taper = fade(0.150, 0.049, y - hip) * fade(0.29, 0.22, abs(x))
    taper *= 1 - 0.55 * np.exp(-((angle - 1.0) / 0.34)**2)
    x *= 1 - 0.064 * taper
    z -= (z + 0.005) * 0.105 * taper
    z += back
    piece.values["outer"][:, 2] += back
    piece.values["clothNormal"] = normals(piece.values["outer"], piece.faces)
    inside = 0.36 * fade(0.049, 0.044, y - hip)
    x *= 1 - inside
    z -= (z + 0.030) * inside


def bands(piece, cut):
    """Cut the neckline, cuff and hem bindings directly into the outer surface."""
    v, style = piece.values, cut.style
    neck = LACE if style in ("laceup", "blouse", "heart", "carmen", "lace") else BAND
    hem = LACE if style in ("gothic", "bandeau", "halter_crop", "crochet") else BAND
    piece.binding(v["neck"], cut.binding, neck)
    piece.binding(v["hem"], cut.hem, hem)
    cuff = {"fisher": 37, "sailor": 18, "blouse": 23, "wrap": 17, "bell": 46,
            "jersey": 22, "track": 42, "vneck": 16, "scoop": 24, "heart": 13,
            "surplice": 41, "shirt": 47, "lapel": 35, "tie": 46, "carmen": 22, "mandarin": 13,
            "diagonal": 31, "ringer": 24, "baseball": 18, "lace": 37, "polo": 21, "henley": 48}.get(style, 9)
    if style in ("vneck", "scoop", "heart", "surplice", "shirt", "lapel", "tie", "carmen",
                 "mandarin", "diagonal", "ringer", "baseball", "lace", "polo", "henley"):
        torso = np.minimum(-v["y"] - 255, 260 - abs(v["x"]))
        v["arm"] = np.maximum(v["arm"], torso)
    trims = {"bell": LACE, "lace": LACE, "ringer": BAND, "polo": BAND, "candy": BAND}
    piece.binding(v["arm"], cuff, trims.get(style, STITCH))
    if style in ("sailor", "muscle", "hood", "racer", "vneck", "shirt", "lapel"):
        piece.seam(v["arm"] - cuff - 7, 5, BAND)
    if style in ("fisher", "sailor", "blouse", "bodice", "loop", "vneck", "scoop"):
        piece.seam(v["hem"] - cut.hem - 6, 4)
    if style in ("racer", "muscle"):
        side = np.interp(v["y"], [-422, -249, -194, -110], [138, 106, 122, 176])
        piece.cut(side - abs(v["x"]), BAND)
    if style in ("laceup", "bodice", "gothic"):
        curve = abs(v["x"]) - 77 + 0.115 * (v["y"] + 113)
        piece.seam(curve, 6, BAND)
        piece.seam(abs(v["x"]) - 123 - 0.045 * (v["y"] + 115), 4)
    if style == "gothic":
        piece.seam(v["y"] + 53 + abs(v["x"]) * 0.31, 8, BAND)
    if style == "racer":
        piece.seam(v["y"] + 152 - abs(v["x"]) * 0.36, 24, BAND)
        piece.seam(v["y"] + 178 - abs(v["x"]) * 0.36, 6)
    if style == "peplum":
        piece.seam(v["y"] + 300, 33, BAND)
        piece.seam(v["hem"] - cut.hem - 3, 3)
    if style == "vneck":
        piece.seam(v["neck"] - cut.binding - 6, 4)
    if style == "heart":
        seam = np.interp(v["y"], [-445, -292, -162, -50], [102, 74, 81, 93])
        piece.seam(abs(v["x"]) - seam, 4)
    if style == "surplice":
        belt = v["y"] + 300 + 0.070 * v["x"] * (1 - v["back"])
        piece.cut(np.maximum(abs(belt) - 18, abs(v["x"]) - 215), BAND)
    if style in ("jersey", "run", "track"):
        inserts(piece, style)
    if style == "halter_wrap":
        piece.seam(v["y"] + 301 - 0.056 * v["x"] * (1 - v["back"]), 28, BAND)
    if style == "baseball":
        piece.cut(106 - abs(v["x"]) - 0.72 * v["y"], BAND)
    if style in ("polo", "ringer"):
        piece.seam(v["arm"] - cuff - 7, 5)


def draft(block, cut, *, free_hem=False):
    """Keep the collar and both wrists on the exact loops of the shared character mesh."""
    above = block.values["points"][block.faces, 1].mean(axis=1) > block.hip - 0.115
    piece = block.piece(above)
    x, y, z = piece.points.T
    x = x * 175 / block.width
    y = (y - block.shoulder) * 1000
    back = fade(-0.055, 0.008, z)
    neck, arm = openings(cut, x, y, back)
    if cut.sleeve:
        sleeve = cuff(piece.points, block.model.joints, cut.sleeve)
        if cut.style == "candy":
            angle = np.arctan2(1000 * z + 22, 0.74 * (abs(x) - 175) + 0.67 * y)
            sleeve += 7 * np.cos(7 * angle)
        sleeve = np.maximum(sleeve, 190 - abs(x))
        arm = np.where(x < 0, sleeve, arm) if cut.style == "diagonal" else sleeve
    else:
        arm = np.maximum(arm, np.minimum(-y - 168, 214 - abs(x)))
    hem = hemline(cut, x, y, back)
    v = piece.values
    v.update(x=x, y=y, back=back, neck=neck, arm=arm, hem=hem)
    shape(piece, block, cut)
    if free_hem:
        drape(piece, cut)
    else:
        waist(piece, block.hip)
    for edge in ("hem", "arm", "neck"):
        piece.cut(v[edge], SKIN)
    if free_hem:
        waist(piece, block.hip, SKIN)
    if cut.style == "gothic":
        release_tip(piece, block.hip)
    return piece


def tailor(block, cut, *, free_hem=False):
    """Finish the original patterns with their own bands and inset panels."""
    piece = draft(block, cut, free_hem=free_hem)
    bands(piece, cut)
    return piece

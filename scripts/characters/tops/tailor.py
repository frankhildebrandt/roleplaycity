"""Fit the top, then cut both materials along a single set of weighted edges."""

import numpy as np

from complexion import fade
from gltf import normals
from layers_mesh import relax
from underwear.finish import back_ease
from underwear.panels import BAND, CLOTH, LACE, LEGS, SKIN, STITCH

from .cuts import hemline, openings
from .sport import inserts
from .waists import release_tip


def cuff(points, joints, length):
    """Measure the end of the sleeve perpendicular to its own arm segment."""
    shoulder, elbow, wrist = (joints[name + "_r"] for name in ("upperarm", "lowerarm", "hand"))
    segment = int(length >= 1)
    a, b = ((shoulder, elbow), (elbow, wrist))[segment]
    span = np.linalg.norm(b - a)
    right = points.copy()
    right[:, 0] = abs(right[:, 0])
    return 1000 * ((length - segment) * span - (right - a) @ ((b - a) / span))


def shape(piece, block, cut):
    """Keep ease off the armpits and let loose cloth bridge the navel at every build."""
    v = piece.values
    points = piece.points
    x, y, z = points.T
    armhole = np.hypot(abs(x) - block.width, y - block.shoulder + 0.098)
    ease = 5 + (cut.ease - 5) * fade(0.045, 0.125, armhole)
    if cut.style == "blouse":
        puff = np.exp(-((v["arm"] - 78) / 57)**2) * fade(155, 227, abs(v["x"]))
        ease += 43 * puff * fade(0.042, 0.102, armhole)
    if cut.style == "bell":
        ease += 51 * fade(174, 0, v["arm"])
    if cut.style == "heart":
        ease += 29 * fade(82, 0, v["arm"]) * fade(160, 222, abs(v["x"]))
    if cut.style == "surplice":
        ease += 24 * np.exp(-((v["arm"] - 88) / 57)**2) * fade(222, 277, abs(v["x"]))
    if cut.style in ("fisher", "sailor", "hood", "muscle", "jersey", "track", "shirt"):
        smooth = fade(-145, -270, v["y"]) * fade(200, 145, abs(v["x"]))
        ease += smooth * (10 + 3 * np.cos(10 * np.arctan2(x, -z - 0.035)))
    outward = relax(v["normal"], piece.faces, 5)
    outward[:, 0] *= fade(0, 0.045, abs(x))
    v["outer"] = points + 0.001 * ease[:, None] * outward


def waist(piece, hip):
    """Keep the front clear of trouser pockets and turn the abdomen under the belt."""
    for level in (49, 44, -8):
        piece.material.fill(CLOTH)
        piece.cut(1000 * (piece.points[:, 1] - hip) - level, LEGS)
    piece.values["untucked"] = piece.points.copy()
    x, y, z = piece.points.T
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
    neck = LACE if style in ("laceup", "blouse", "heart") else BAND
    hem = LACE if style in ("gothic", "bandeau") else BAND
    piece.binding(v["neck"], cut.binding, neck)
    piece.binding(v["hem"], cut.hem, hem)
    cuff = {"fisher": 37, "sailor": 18, "blouse": 23, "wrap": 17, "bell": 46,
            "jersey": 22, "track": 42, "vneck": 16, "scoop": 24, "heart": 13,
            "surplice": 41, "shirt": 47, "lapel": 35}.get(style, 9)
    if style in ("vneck", "scoop", "heart", "surplice", "shirt", "lapel"):
        torso = np.minimum(-v["y"] - 255, 260 - abs(v["x"]))
        v["arm"] = np.maximum(v["arm"], torso)
    piece.binding(v["arm"], cuff, LACE if style == "bell" else STITCH)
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


def tailor(block, cut):
    """Keep the collar and both wrists on the exact loops of the shared character mesh."""
    above = block.values["points"][block.faces, 1].mean(axis=1) > block.hip - 0.115
    piece = block.piece(above)
    x, y, z = piece.points.T
    x = x * 175 / block.width
    y = (y - block.shoulder) * 1000
    back = fade(-0.055, 0.008, z)
    neck, arm = openings(cut, x, y, back)
    if cut.sleeve:
        arm = cuff(piece.points, block.model.joints, cut.sleeve)
        arm = np.maximum(arm, 190 - abs(x))
    else:
        arm = np.maximum(arm, np.minimum(-y - 168, 214 - abs(x)))
    hem = hemline(cut, x, y, back)
    v = piece.values
    v.update(x=x, y=y, back=back, neck=neck, arm=arm, hem=hem)
    shape(piece, block, cut)
    waist(piece, block.hip)
    for edge in ("hem", "arm", "neck"):
        piece.cut(v[edge], SKIN)
    if cut.style == "gothic":
        release_tip(piece, block.hip)
    bands(piece, cut)
    return piece

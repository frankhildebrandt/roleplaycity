"""Cut open backs, unsupported bustiers and a single shoulder on the continuous fitting block."""

import numpy as np

from complexion import fade
from dresses.shell import loops, packed
from tops.tailor import cuff
from underwear.bras import scoop
from underwear.finish import skin
from underwear.panels import BAND, LEGS, SKIN, STITCH


def neckline(cut, x, y, back):
    """Draft the edge in shoulder-relative millimetres. Positive distance keeps the fabric."""
    side = abs(x)
    if cut.neck == "bateau":
        front = scoop(side, y, 142, -19 + 0.18 * side, 36)
        rear = scoop(side, y, 142, -48 + 0.37 * side, 32)
    elif cut.neck == "open":
        front = np.maximum(side - 99, (1.38 * side - 134 - y) * 0.59)
        rear = np.maximum(side - 102, (1.64 * side - 268 - y) * 0.52)
    elif cut.neck == "single":
        front = np.maximum(x - 86, np.maximum(-91, 0.78 * x - 57) - y)
        rear = np.maximum(x - 91, np.maximum(-149, 0.91 * x - 108) - y)
    elif cut.neck == "heart":
        arch = 30 * np.exp(-((side - 77) / 46)**2) - 35 * np.exp(-(side / 29)**2)
        front = arch - 75 - 55 * fade(102, 171, side) - y
        rear = -129 - 36 * np.exp(-(side / 71)**2) - y
    elif cut.neck == "crystal":
        front = np.interp(side, [0, 49, 87, 128, 169], [-90, -36, -72, -45, -133]) - y
        rear = -133 + 0.36 * side - y
    elif cut.neck == "petals":
        front = -87 + 45 * np.sin(side * np.pi / 149) - 35 * fade(101, 164, side) - y
        rear = -110 - 97 * np.exp(-(side / 83)**2) - y
    elif cut.neck == "bardot":
        front = -89 + 27 * np.sin(side * np.pi / 182) - y
        rear = -109 + 0.18 * side - y
    elif cut.neck == "halter":
        front = np.maximum(21 - abs(side - np.minimum(93, abs(y + 64))), -116 + 0.29 * side - y)
        rear = np.maximum(18 - abs(side - np.minimum(93, 0.73 * abs(y + 97))), -202 + 0.25 * side - y)
    else:
        raise ValueError(cut.neck)
    return front + back * (rear - front)


def sew(block, shell, cut, number):
    """Share each new cloth boundary with the skin, retaining the tattoo UV on both shoulders."""
    model = block.model
    waist = model.joints["spine_02"][1]
    piece = block.piece(block.values["points"][block.faces, 1].mean(axis=1) > block.hip + 0.025)
    px, py, pz = piece.points.T
    x, y = px * 175 / block.width, (py - block.shoulder) * 1000
    back = fade(-0.055, 0.008, pz)
    neck = neckline(cut, x, y, back)
    outer = {"open": 124, "halter": 119}.get(cut.neck, 177)
    arm = outer + (182 - outer) * np.clip((25 - y) / 164, 0, 1)**2 - abs(x)
    if cut.sleeve:
        sleeve = np.maximum(cuff(piece.points, model.joints, cut.sleeve), 190 - abs(x))
        arm = np.where(x < 0, arm, sleeve) if cut.neck == "single" else sleeve
    arm = np.maximum(arm, np.minimum(-y - 168, 214 - abs(x)))
    v = piece.values
    v.update(neck=neck, arm=arm)
    piece.cut(1000 * np.maximum(py - waist, abs(px) - 0.27), LEGS)
    piece.cut(v["arm"], SKIN)
    piece.cut(v["neck"], SKIN)
    if cut.neck != "halter":
        piece.binding(v["neck"], 11 if cut.neck == "heart" else 7, BAND)
    piece.binding(v["arm"], 14 if cut.sleeve else 5, STITCH)
    skin(piece, model, f"dressTrim{number}")
    keep = piece.material >= 0
    ids, local = np.unique(piece.faces[keep], return_inverse=True)
    faces = local.reshape(-1, 3)
    values = packed(piece.points, {key: v[key] for key in model.deltas}, v["weights"])[ids]
    shell.add(values)
    shell.panel(faces, piece.material[keep, None])
    rim, = [loop for loop in loops(faces) if np.max(abs(values[loop, 1] - waist)) < 0.001]
    values[rim, 1] = waist
    return rim

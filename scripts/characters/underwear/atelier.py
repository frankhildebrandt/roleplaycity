"""Draft bras 103–112 and briefs 123–132, a collection whose volume, lacing and straps change the outline."""

import numpy as np
from scipy.spatial import cKDTree

from complexion import fade
from dresses.shell import loops
from underwear import bras, briefs, finish, hems, openwork, tangas, ties, weights
from underwear.flounces import Trim
from underwear.panels import BAND, CLOTH, LACE, LEGS, SKIN, STITCH

# Cloth that the next cuts must leave alone.
ASIDE = -5

BRAS = {
    103: bras.Cut("bandeau", 72, 104, 0, 0, 196, 13, 6),
    104: bras.Cut("longline", 74, 112, 96, 26, 268, 10, 6),
    105: bras.Cut("halter_v", 112, 150, 78, 17, 201, 12, 6),
    106: bras.Cut("square", 78, 96, 96, 30, 214, 18, 6),
    107: bras.Cut("bandeau", 92, 121, 0, 0, 208, 22, 6),
    108: bras.Cut("square", 62, 88, 84, 40, 276, 14, 6),
    109: bras.Cut("camisole", 58, 78, 92, 20, 262, 8, 5),
    110: bras.Cut("one_shoulder", 44, 66, 87, 46, 226, 16, 7),
    111: bras.Cut("collar", 0, 96, 60, 58, 224, 26, 7),
    112: bras.Cut("bandeau", 78, 108, 0, 0, 192, 12, 6),
}
BRIEFS = {
    123: briefs.Cut("french", 118, -96, -176, 16, 13, 15),
    124: briefs.Cut("bloomer", 112, -212, -226, 14, 12),
    125: tangas.Cut("ruffle", 92, 80, 88, 14, (56, 90, 160), (64, 112, 152, 180)),
    126: tangas.Cut("skirt", 104, 96, 101, 13, (56, 88, 150), (52, 100, 142, 174)),
    127: tangas.Cut("ties", 62, 48, 56, 9, (50, 82, 142), (46, 92, 128, 150)),
    128: tangas.Cut("laced", 110, 98, 104, 14, (56, 92, 168), (60, 110, 152, 184)),
    129: tangas.Cut("fringe", 74, 64, 70, 24, (54, 88, 150), (50, 98, 140, 168)),
    130: tangas.Cut("heart", 114, 104, 112, 12, (56, 88, 152), (56, 104, 146, 178)),
    131: tangas.Cut("volant", 108, 96, 102, 13, (55, 86, 146), (54, 100, 142, 172)),
    132: tangas.Cut("uneven", 102, 92, 97, 24, (54, 82, 136), (46, 90, 128, 160)),
}


def upper(piece, block):
    """Publish the pattern coordinates before the necklines are cut, for straps that cross bare skin."""
    x, y, z = piece.points.T
    piece.values.update(x=x * 175 / block.width, y=(y - block.shoulder) * 1000, back=fade(-0.055, 0.005, z))
    return piece.values


def throat(piece):
    """Measure the distance to the edge that the torso shares with the head."""
    neck, = (ring for ring in loops(piece.faces) if piece.values["y"][ring].min() > 0)
    return 1000 * cKDTree(piece.points[neck]).query(piece.points)[0]


def cage(piece, cut):
    """Lead five straps from a collar to the cups and two from the collar down the back."""
    v = piece.values
    v["ring"] = 17 - throat(piece)
    piece.seam(v["ring"], 14, BAND)
    piece.cut(-piece.values["ring"], ASIDE)
    piece.cut(piece.values["y"] + cut.drop - cut.band - 15, ASIDE)
    for slope, start in ((0, 0), (0.30, 26), (0.78, 44)):
        v = piece.values
        piece.seam(abs(v["x"]) - start + slope * v["y"] + 400 * v["back"], 7 if start else 9, BAND)
    v = piece.values
    piece.seam(abs(v["x"]) - 40 + 400 * (1 - v["back"]), 7, BAND)
    piece.material[piece.material == ASIDE] = CLOTH


def lacing(piece, key, across, low, high, half, side):
    """Bridge a slit with crossed cords. The pattern values key and across run along it and over it."""
    v = piece.values
    v["slit"] = np.maximum.reduce((abs(v[across]) - half, low - v[key], v[key] - high)) + 400 * side
    piece.cut(-v["slit"], ASIDE)
    for offset in np.arange(low, high, 9):
        piece.cut(piece.values[key] - offset, CLOTH)
    for offset in np.arange(-half, half + 1, 9):
        piece.cut(piece.values[across] - offset, CLOTH)
    pitch = 34
    for middle in np.arange(low, high + pitch, pitch):
        for sign in (-1, 1):
            v = piece.values
            piece.seam(v[key] - middle - sign * v[across] * pitch / (2 * half - 7), 4.5, STITCH)
    piece.material[piece.material == CLOTH] = SKIN
    piece.material[piece.material == ASIDE] = CLOTH
    piece.binding(piece.values["slit"], 6, BAND)


def heart(piece):
    """Cut a heart into the small of the back."""
    openwork.refine(piece, 62, 40)
    v = piece.values
    across, height = v["x"] / 25, (v["y"] - 57) / 25
    shape = np.hypot(across, height - 0.72 * np.sqrt(abs(across) + 1e-6))
    openwork.open_window(piece, 25 * (shape - 1) + 400 * (1 - v["back"]), 5)


def bodice(piece, block, index, cut):
    """Cut one top and pin its loose cloth."""
    v = upper(piece, block)
    if index == 107:
        cage(piece, cut)
    if index == 111:
        collar(piece, cut)
    else:
        bras.tailor(piece, block, cut)
    if index == 108:
        lacing(piece, "y", "x", -262, -86, 19, piece.values["back"])
    v = piece.values
    trim = Trim(piece, block)
    v = piece.values
    if index == 103:
        trim.flounce(v["neck"] - 4, 84, flare=0.20, fold=6, pitch=44, rows=7)
    elif index == 104:
        trim.flounce(v["hem"] - 5, 66, flare=0.42, fold=7, pitch=46, rows=6)
    elif index == 105:
        trim.fringe(v["hem"] - 6, 92)
        ties.bow(trim)
    elif index == 106:
        for depth, length in ((3, 44), (12, 30)):
            trim.flounce(v["arm"] - depth, length, keep=v["y"] > -96, out=0.9, flare=0.45, fold=4, pitch=27)
    elif index == 109:
        for level in (-112, -158, -204, -248):
            trim.flounce(v["y"] - level, 52, flare=0.16, fold=5, pitch=33)
    elif index == 110:
        trim.flounce(v["neck"] - 5, 78, flare=0.24, fold=6, pitch=44, rows=7)
    elif index == 112:
        trim.bow(0, -128, 3.4, ribbons=96, depth=0.42)
    return trim


def collar(piece, cut):
    """Close the front up to the throat and leave the back open below a clasped collar."""
    v = piece.values
    x, y, back = abs(v["x"]), v["y"], v["back"]
    v["hem"] = y + cut.drop
    v["neck"] = throat(piece) - 12
    v["arm"] = np.maximum(cut.strap + 2 + (180 - cut.strap) * np.clip((52 - y) / 190, 0, 1)**1.5 - x,
                          8 - v["neck"])
    v["window"] = np.hypot(np.maximum(0, x - 28), np.maximum(0, abs(y + 62) - 62)) - 34 + 300 * (1 - back)
    for key in ("arm", "hem", "neck", "window"):
        piece.cut(piece.values[key], SKIN)
    piece.binding(piece.values["neck"], 26, BAND)
    piece.binding(piece.values["hem"], cut.band, BAND)
    for key in ("arm", "window"):
        piece.binding(piece.values[key], cut.binding, STITCH)


def bloom(piece):
    """Puff the legs between waistband and cuff and gather the cloth into both."""
    v = piece.values
    angle = np.arctan2(piece.points[:, 2] + 0.03, abs(piece.points[:, 0]) - 0.09)
    puff = fade(12, 74, v["hem"]) * fade(14, 95, v["rise"]) * fade(8, 60, v["x"])
    v["outer"] += (puff * (0.027 + 0.004 * np.cos(17 * angle)))[:, None] * v["normal"]


def uneven(piece, block, cut):
    """Give one side a short leg and the other a high cut."""
    tangas.fit_waist(piece, block.hip)
    x, y, z = piece.points.T
    x, y = 1000 * x, 1000 * (y - block.hip)
    back = fade(-0.080, 0.008, z)
    high, short = tangas.opening(cut, x, y, back), y + 158 - 26 * fade(40, 180, x)
    v = piece.values
    v.update(x=x, y=y, back=back, rise=cut.hip - 0.05 * x - y, hem=high + fade(-14, 14, x) * (short - high))
    piece.cut(v["rise"], SKIN)
    piece.binding(v["rise"], cut.band, BAND)
    piece.cut(v["hem"], LEGS)
    piece.binding(v["hem"], 10, BAND)
    piece.seam(piece.values["x"] - 6 + 0.10 * piece.values["y"], 4)


def seat(piece, block, index, cut):
    """Cut one bottom and pin its loose cloth."""
    if index == 132:
        uneven(piece, block, cut)
    elif isinstance(cut, briefs.Cut):
        tangas.fit_waist(piece, block.hip)
        briefs.tailor(piece, block, cut)
        if index == 124:
            bloom(piece)
    else:
        openwork.tailor(piece, block, cut)
    if index == 128:
        piece.values["side"] = 1000 * piece.points[:, 2] + 26
        lacing(piece, "y", "side", 8, 96, 17, (abs(piece.values["x"]) < 90).astype(float))
    elif index == 130:
        heart(piece)
    trim = Trim(piece, block, follow=index not in (123, 124))
    v = piece.values
    if index == 123:
        trim.flounce(v["hem"] - 3, 17, flare=0.2, fold=2, pitch=24, role=LACE, rows=4)
    elif index == 124:
        trim.flounce(v["hem"] - 3, 28, flare=0.45, fold=3.5, pitch=21)
    elif index == 125:
        for level in (66, 32, -2, -36):
            trim.flounce(v["y"] - level - 0.0011 * v["x"]**2, 40, keep=v["back"] > 0.35, flare=0.24, fold=4.5, pitch=28)
    elif index == 126:
        trim.flounce(v["rise"] - cut.band - 1, 104, flare=0.16, fold=8, pitch=50, rows=8)
    elif index == 127:
        for side in (-1, 1):
            trim.bow(side * 136, 57, 1.5, ribbons=70)
    elif index == 129:
        trim.fringe(v["rise"] - cut.band + 2, 96)
    elif index == 131:
        for gap in (0, 38):
            trim.flounce(v["y"] - 62 + gap - 0.62 * v["x"], 58, keep=(v["back"] < 0.6) & (v["hem"] > 2),
                         flare=0.22, fold=5.5, pitch=40, rows=6)
    return trim


def bake(block):
    """Write the skin, the cloth and the loose trim of every cut."""
    model = block.model
    for index, cut in BRAS.items():
        piece = block.piece(block.torso)
        finish.prepare(piece, block, thickness=0.0009)
        trim = bodice(piece, block, index, cut)
        finish.skin(piece, model, f"torso{index}")
        finish.garment(piece, model, f"bra{index}", elastic=True)
        if trim.count:
            trim.export(f"braTrim{index}")
    for index, cut in BRIEFS.items():
        piece = block.piece(block.legs)
        weights.stride(piece, block, waist=(0.080, 0))
        finish.prepare(piece, block, getattr(cut, "ease", 0), lower=True, thickness=0.0008)
        trim = seat(piece, block, index, cut)
        hems.loosen(piece, getattr(cut, "ease", 0))
        finish.skin(piece, model, f"waist{index}")
        finish.skin(piece, model, f"legs{index}", LEGS)
        hems.garment(piece, model, f"briefs{index}")
        if trim.count:
            trim.export(f"briefsTrim{index}")

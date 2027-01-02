"""Corvane cutout bras for both adult rigs."""

import numpy as np

from complexion import fade
from corvane.bras_thin import thin
from corvane.windows import ladder, refine_front, window
from dresses.details import line
from gltf import normals
from layers_trim import Facing
from tops import halters, hardware, sewing
from underwear import bras, finish
from underwear.panels import BAND, LACE, SKIN, STITCH
from underwear.ties import strap

BRAS = {
    393: bras.Cut("ub_keyhole_halter", 28, 138, 66, 22, 198, 13, 8),
    394: bras.Cut("ub_bralette", 98, 146, 98, 18, 138, 10, 8),
    395: bras.Cut("ub_window_bra", 92, 136, 96, 20, 212, 15, 7),
    396: bras.Cut("ub_bandeau", 64, 108, 0, 0, 138, 10, 8),
    397: bras.Cut("ub_harness", 86, 134, 102, 16, 214, 10, 7),
    398: bras.Cut("ub_collar_ring_bra", -28, 132, 56, 26, 136, 9, 18),
    399: bras.Cut("ub_cross_halter", 76, 136, 76, 22, 196, 13, 7),
    400: bras.Cut("ub_sweetheart_window", 74, 118, 98, 18, 204, 14, 8),
}


def halter_straps(cut, x, y, back):
    """Halter neckline running to a narrow nape band for tied-bow attachment."""
    side = abs(x)
    inner = cut.strap
    outer = inner + cut.width
    clearance = (78 - inner) * fade(20, 76, y)
    i_edge, o_edge = inner + clearance, outer + clearance
    front = bras.scoop(side, y, i_edge, -cut.front, 34)
    rear, tie = strap(side, y, i_edge, o_edge, tip=6)
    descent = np.clip((26 - y) / 162, 0, 1)
    arm = o_edge + (178 - o_edge) * descent ** 1.55 - side
    band = np.minimum(178 - side, -cut.back - y)
    return front + back * (rear - front), arm + back * (np.maximum(band, tie) - arm)


def tailor_bra(piece, block, cut):
    """Cut each underboob / cutout bra silhouette and its piped bindings."""
    px, py, pz = piece.points.T
    x = px * 175 / block.width
    y = (py - block.shoulder) * 1000
    back = fade(-0.055, 0.005, pz)
    side = abs(x)
    style = cut.style

    if style == "ub_keyhole_halter":
        neck, arm = halter_straps(cut, x, y, back)
        hem = y + cut.drop - 8 * np.exp(-(side / 46) ** 2) * (1 - back)
    elif style == "ub_collar_ring_bra":
        neck, arm = halter_straps(cut, x, y, back)
        arch = -10 * np.exp(-(side / 64) ** 2) + 26 * fade(92, 162, side)
        hem = y + cut.drop + arch * (1 - back) + 32 * back
    elif style == "ub_cross_halter":
        neck, arm = halter_straps(cut, x, y, back)
        hem = y + cut.drop
    elif style == "ub_bandeau":
        front = -cut.front + 16 * np.exp(-((side - 76) / 48) ** 2) - 18 * np.exp(-(side / 22) ** 2)
        edge = (1 - back) * front - back * cut.back - y
        neck = np.minimum(edge, -120 - y + 2 * (170 - side))
        arm = 179 - side
        arch = (-3 if block.model.gender == "female" else -8) * np.exp(-((side - 74) / 46) ** 2)
        hem = y + cut.drop + arch * (1 - back) + 26 * back
    elif style == "ub_sweetheart_window":
        arch_top = 28 * np.exp(-((side - 78) / 46) ** 2) - 24 * np.exp(-(side / 24) ** 2)
        neck_f = bras.scoop(side, y, cut.strap, arch_top - cut.front, 26)
        neck_b = bras.scoop(side, y, cut.strap, -cut.back, 44)
        neck = neck_f + back * (neck_b - neck_f)
        descent = np.clip((16 - y) / 158, 0, 1)
        arm = cut.strap + cut.width + (180 - cut.strap - cut.width) * descent ** 2 - side
        hem = y + cut.drop
    else:
        inner, outer = cut.strap, cut.strap + cut.width
        neck_f = np.maximum(side - inner, (0.76 * side - cut.front - y) * 0.79)
        neck_b = bras.scoop(side, y, inner, -cut.back, 46)
        neck = neck_f + back * (neck_b - neck_f)
        descent = np.clip((16 - y) / 158, 0, 1)
        arm = outer + (180 - outer) * descent ** 2 - side
        if style == "ub_bralette":
            hem = y + cut.drop - 6 * np.exp(-((side - 75) / 48) ** 2) * (1 - back) + 26 * back
        else:
            hem = y + cut.drop

    v = piece.values
    v.update(x=x, y=y, back=back, neck=neck, arm=arm, hem=hem)
    for edge in ("arm", "hem", "neck"):
        piece.cut(v[edge], SKIN)

    if style == "ub_keyhole_halter":
        refine_front(piece, 84, -196, -34, step=6)
        v = piece.values
        hy = v["y"] + 118
        width_scale = np.interp(hy, [-64, 72], [54, 16])
        teardrop = np.hypot(v["x"] / np.maximum(width_scale, 8), hy / 64.0) - 1.0
        window(piece, 50 * teardrop, 8)
    elif style == "ub_window_bra":
        refine_front(piece, 130, -196, -112, step=11)
        v = piece.values
        ax, ay = abs(v["x"]), v["y"]
        top_e = -124 - 16 * (ax / 110) ** 2
        bot_e = -182
        inside = np.minimum.reduce((top_e - ay, ay - bot_e, 108 - ax))
        window(piece, -inside, 7)
    elif style == "ub_harness":
        refine_front(piece, 155, -214, -128, step=16)
        v = piece.values
        zone = np.maximum(-200 - v["y"], v["y"] + 136)
        ladder(piece, zone, (-160, -184), 7, 6)
    elif style == "ub_cross_halter":
        refine_front(piece, 123, -192, -57, step=12)
        v = piece.values
        diamond = abs(v["x"]) / 86.0 + abs(v["y"] + 144) / 36.0 - 1.0
        window(piece, 50 * diamond, 7)
    elif style == "ub_sweetheart_window":
        refine_front(piece, 134, -192, -120, step=7)
        v = piece.values
        ax, ay = abs(v["x"]), v["y"]
        oval = np.hypot((ax - 74) / 44.0, (ay + 154) / 24.0) - 1.0
        window(piece, 35 * oval, 6)

    v = piece.values
    if style == "ub_bandeau":
        refine_front(piece, 158, -144, -96, step=14)
    lower = LACE if style == "ub_bralette" else BAND
    piece.binding(v["hem"], cut.band, lower)
    piece.binding(v["arm"], min(cut.binding, 7), BAND if style == "ub_keyhole_halter" else STITCH)
    piece.binding(v["neck"], cut.binding, BAND)

    if style == "ub_bandeau":
        piece.cut(abs(v["x"]) - 12 + 60 * v["back"], BAND)


def bake(room, index):
    model, block = room.model, room.block
    cut = BRAS[index]
    piece = block.piece(block.torso)
    finish.prepare(piece, block, thickness=0.0011)
    tailor_bra(piece, block, cut)
    thin(piece, 0.0045)
    finish.skin(piece, model, f"torso{index}")
    if cut.style in ("ub_keyhole_halter", "ub_collar_ring_bra", "ub_cross_halter"):
        piece.values["clothNormal"] = normals(piece.values["outer"], piece.faces)
        shell = sewing.sew(piece, model)
        halters.nape(shell, piece, block.shoulder)
        if cut.style == "ub_collar_ring_bra":
            front = Facing(shell)
            front.tape(line([0, block.shoulder + 0.022], [0, block.shoulder + 0.010], 6), 0.014, BAND, 0.006)
            hardware.eyelet(front, 0, block.shoulder + 0.005, radius=0.014, lift=0.008)
        sewing.garment(model, f"bra{index}", shell, piece, flat_trim=True)
    else:
        finish.garment(piece, model, f"bra{index}")

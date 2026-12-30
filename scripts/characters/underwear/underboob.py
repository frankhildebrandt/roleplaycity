"""Bake the Underboob / Cutout bras collection (cuts 113-120) for both adult rigs."""

import argparse
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from complexion import fade
from dresses.details import line
from gltf import normals
from layers_mesh import Model
from layers_trim import Facing
from source import OUTPUT
from tops import halters, hardware, sewing
from underwear import bras, finish
from underwear.block import Block
from underwear.build import pack
from underwear.panels import BAND, CLOTH, LACE, SKIN, STITCH

ASIDE = -5

BRAS = {
    # 113: Keyhole halter bralette with teardrop center cutout & piped edges (Ref 8)
    113: bras.Cut("ub_keyhole_halter", 28, 138, 66, 22, 198, 13, 8),
    # 114: Super-short underboob triangle bralette
    114: bras.Cut("ub_bralette", 98, 146, 98, 18, 138, 10, 8),
    # 115: Horizontal underboob cutout window bralette (Ref 4 mini)
    115: bras.Cut("ub_window_bra", 92, 136, 96, 20, 212, 15, 7),
    # 116: Super-cropped arched underboob bandeau
    116: bras.Cut("ub_bandeau", 64, 108, 0, 0, 138, 10, 8),
    # 117: Strappy harness underboob bra (short cups + twin lower elastic straps)
    117: bras.Cut("ub_harness", 86, 134, 102, 16, 214, 10, 7),
    # 118: High-collar halter underboob bra with front O-ring (Ref 11 mini)
    118: bras.Cut("ub_collar_ring_bra", -36, 132, 56, 26, 136, 9, 18),
    # 119: Cross-front halter cutout bralette
    119: bras.Cut("ub_cross_halter", 76, 136, 76, 22, 196, 13, 7),
    # 120: Sweetheart dual underboob peekaboo window bra
    120: bras.Cut("ub_sweetheart_window", 74, 118, 98, 18, 204, 14, 8),
}


def refine_front(piece, x_max, y_low, y_high, step=7):
    """Split front torso triangles before cutting tight teardrop or arched windows."""
    v, patch = piece.values, -4
    box = np.maximum.reduce((abs(v["x"]) - x_max, y_low - v["y"], v["y"] - y_high)) + 300 * v["back"]
    piece.cut(box, patch)
    for offset in np.arange(-x_max, x_max + 1, step):
        piece.cut(piece.values["x"] - offset, patch, patch)
    for offset in np.arange(y_low, y_high + 1, step):
        piece.cut(piece.values["y"] - offset, patch, patch)
    piece.material[piece.material == patch] = CLOTH


def halter_straps(cut, x, y, back, high_collar=False):
    """Halter neckline running to a narrow nape band for tied-bow attachment."""
    side = abs(x)
    inner = cut.strap
    outer = inner + cut.width
    clearance = (72 - inner) * fade(20, 76, y)
    i_edge, o_edge = inner + clearance, outer + clearance
    if high_collar:
        front = bras.scoop(side, y, 54, 34, 22)
    else:
        front = bras.scoop(side, y, i_edge, -cut.front, 34)
    rear = bras.scoop(side, y, i_edge, 52, 22)
    descent = np.clip((26 - y) / 162, 0, 1)
    arm = o_edge + (178 - o_edge) * descent ** 1.55 - side
    band = np.minimum(178 - side, -cut.back - y)
    gather = 16 * fade(60, 0, side)
    strap = np.minimum(o_edge - side, y - 20 - 0.0015 * x ** 2 - gather)
    return front + back * (rear - front), arm + back * (np.maximum(band, strap) - arm)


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
        neck, arm = halter_straps(cut, x, y, back, high_collar=True)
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
        arch = -8 * np.exp(-((side - 74) / 46) ** 2)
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
        # Bralette / window bra / harness bra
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

    # Interior cutouts with refined front mesh
    if style == "ub_keyhole_halter":
        # Ref 8: Large teardrop center keyhole cutout with crisp piped edges.
        refine_front(piece, 84, -196, -34, step=6)
        v = piece.values
        hy = v["y"] + 118
        # Teardrop: narrower at top (y=-42), fuller at bottom (y=-168).
        width_scale = np.interp(hy, [-64, 72], [54, 16])
        teardrop = np.hypot(v["x"] / np.maximum(width_scale, 8), hy / 64.0) - 1.0
        v["window"] = 50 * teardrop + 350 * v["back"]
        piece.cut(v["window"], SKIN)
        piece.binding(v["window"], 8, BAND)
    elif style == "ub_window_bra":
        refine_front(piece, 130, -196, -112, step=7)
        v = piece.values
        ax, ay, ab = abs(v["x"]), v["y"], v["back"]
        top_e = -124 - 16 * (ax / 110) ** 2
        bot_e = -182
        inside = np.minimum.reduce((top_e - ay, ay - bot_e, 108 - ax))
        v["window"] = -inside + 350 * ab
        piece.cut(v["window"], SKIN)
        piece.binding(v["window"], 7, BAND)
    elif style == "ub_harness":
        # Short underboob cups + twin thin horizontal elastic straps across the underbust.
        refine_front(piece, 155, -214, -128, step=7)
        v = piece.values
        zone = np.maximum(-200 - v["y"], v["y"] + 136) + 350 * v["back"]
        v["slit"] = zone
        piece.cut(-v["slit"], ASIDE)
        # Keep two slim horizontal elastic straps across the open underboob zone.
        for level in (-160, -184):
            piece.seam(piece.values["y"] - level, 7, BAND)
        piece.material[piece.material == CLOTH] = SKIN
        piece.material[piece.material == ASIDE] = CLOTH
        piece.binding(piece.values["slit"], 6, BAND)
    elif style == "ub_cross_halter":
        # Center-underboob diamond cutout below crossed halter front.
        refine_front(piece, 118, -190, -102, step=7)
        v = piece.values
        diamond = abs(v["x"]) / 86.0 + abs(v["y"] + 144) / 36.0 - 1.0
        v["window"] = 50 * diamond + 350 * v["back"]
        piece.cut(v["window"], SKIN)
        piece.binding(v["window"], 7, BAND)
    elif style == "ub_sweetheart_window":
        # Dual arched peekaboo underboob windows (one under each cup).
        refine_front(piece, 134, -192, -120, step=7)
        v = piece.values
        ax, ay, ab = abs(v["x"]), v["y"], v["back"]
        oval = np.hypot((ax - 74) / 44.0, (ay + 154) / 24.0) - 1.0
        v["window"] = 35 * oval + 350 * ab
        piece.cut(v["window"], SKIN)
        piece.binding(v["window"], 6, BAND)

    # Bindings
    v = piece.values
    lower = LACE if style == "ub_bralette" else BAND
    piece.binding(v["hem"], cut.band, lower)
    piece.binding(v["arm"], min(cut.binding, 7), BAND if style == "ub_keyhole_halter" else STITCH)
    piece.binding(v["neck"], cut.binding, BAND)

    if style == "ub_bandeau":
        piece.cut(abs(v["x"]) - 12 + 60 * v["back"], BAND)


def bake(gender, height, output):
    """Bake all Underboob bras (113-120) with tied nape bows on halter styles."""
    model = Model(gender, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    for index, cut in BRAS.items():
        piece = block.piece(block.torso)
        finish.prepare(piece, block, thickness=0.0011)
        tailor_bra(piece, block, cut)
        finish.skin(piece, model, f"torso{index}")
        if cut.style in ("ub_keyhole_halter", "ub_collar_ring_bra", "ub_cross_halter"):
            piece.values["clothNormal"] = normals(piece.values["outer"], piece.faces)
            shell = sewing.sew(piece, model)
            halters.nape(shell, piece, block.shoulder)
            if cut.style == "ub_collar_ring_bra":
                front = Facing(shell)
                front.tape(line([0, block.shoulder + 0.034], [0, block.shoulder + 0.010], 6), 0.014, BAND, 0.006)
                hardware.eyelet(front, 0, block.shoulder + 0.005, radius=0.014, lift=0.008)
            sewing.garment(model, f"bra{index}", shell, piece, flat_trim=True)
        else:
            finish.garment(piece, model, f"bra{index}")
    pack(model.library)
    path = output / f"underwear-underboob-{gender}.glb"
    model.library.save(path)
    print(f"{path}: {len(BRAS)} bras, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, options.output)
    bake("female", 1.70, options.output)

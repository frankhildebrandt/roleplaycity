"""Bake the Klint corsets from the CC0 adult fit blocks, independently of released packs."""

import argparse
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from layers_mesh import Model
from source import OUTPUT
from tops.corset_details import decorate
from tops.cuts import Cut
from tops.night_patterns import tailor as pointed
from tops.sewing import garment, sew
from tops.tailor import draft
from tops.waists import variants
from underwear.mannequin import shirt_block
from underwear.build import pack
from underwear.finish import skin
from underwear.panels import BAND, LACE, STITCH
from underwear.waist import Pattern


# Shoulder drop, front and back depths, strap edges, sleeve, ease, bindings in mm.
CUTS = {
    98: Cut("bodice", 410, 69, 74, 94, 122, 0, 7, 8, 12),
    99: Cut("bandeau", 420, 53, 89, 0, 0, 0, 8, 16, 8),
    100: Cut("scoop", 430, 92, 48, 90, 141, 0, 8, 11, 18),
    101: Cut("peplum", 417, 85, 67, 87, 118, 0, 7, 10, 10),
    102: Cut("laceup", 403, 66, 104, 0, 0, 0, 8, 9, 14),

    103: Cut("heart", 413, 56, 61, 110, 142, 0, 8, 14, 18),
    104: Cut("bodice", 421, 77, 45, 98, 0, .45, 7, 22, 12),
    105: Cut("laceup", 406, 75, 110, 0, 0, 0, 8, 21, 14),
    106: Cut("crochet", 416, 86, 62, 107, 131, 0, 7, 12, 12),
    107: Cut("blouse", 412, 67, 50, 103, 0, .59, 8, 15, 20),

    108: Cut("busk", 409, 98, 102, 0, 0, 0, 8, 9, 14),
    109: Cut("slash", 432, 52, 64, 86, 145, 0, 8, 19, 9),
    110: Cut("halter_v", 440, 117, 107, 62, 93, 0, 8, 12, 16),
    111: Cut("loop", 420, 47, 120, 78, 114, 0, 8, 15, 24),
    112: Cut("gothic", 392, 10, 31, 82, 124, 0, 8, 11, 9),

    113: Cut("bandeau", 237, 61, 98, 0, 0, 0, 7, 12, 21),
    114: Cut("bodice", 278, 75, 68, 96, 123, 0, 8, 15, 18),
    115: Cut("laceup", 258, 69, 107, 0, 0, 0, 7, 10, 8),
    116: Cut("bias", 284, 49, 71, 92, 148, 0, 7, 13, 14),
    117: Cut("halter_crop", 247, -28, 118, 63, 94, 0, 8, 9, 19),

    118: Cut("scoop", 461, 82, 88, 98, 128, 0, 8, 15, 26),
    119: Cut("heart", 456, 59, 40, 116, 0, .36, 9, 18, 19),
    120: Cut("bodice", 454, 83, 95, 105, 139, 0, 7, 19, 20),
    121: Cut("busk", 411, 109, 111, 0, 0, 0, 8, 18, 9),
    122: Cut("peplum", 459, 90, 69, 102, 136, 0, 9, 13, 10),
}


def tailor(block, cut, index):
    """Sew curved boning channels into both panels before folding the outer edges."""
    if cut.style in ("busk", "slash"):
        piece = pointed(block, cut)
    else:
        piece = draft(block, cut, free_hem=True)
        v = piece.values
        piece.binding(v["neck"], cut.binding, LACE if index in (103, 105, 107, 119) else BAND)
        piece.binding(v["hem"], cut.hem, LACE if index in (106, 115, 120) else BAND)
        piece.binding(v["arm"], 19 if cut.sleeve else 7, STITCH)
    v = piece.values
    side = np.interp(v["y"], [-460, -300, -152, -38], [88, 58, 79, 101])
    piece.seam(abs(v["x"]) - side, 7 if index < 103 else 10, BAND)
    slope = .038 if cut.drop < 300 else .072
    piece.seam(abs(v["x"]) - 118 + slope*(v["y"]+170), 5, STITCH)
    if index in (100, 104, 109, 111, 114, 118, 122):
        piece.seam(v["hem"] - cut.hem - 9, 4)
    return piece


def bake(body, height, output):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = shirt_block(model)
    pattern = Pattern(block)
    for index, cut in CUTS.items():
        piece = tailor(block, cut, index)
        shell = sew(piece, model, cut)
        decorate(shell, block, index, piece)
        garment(model, f"top{index}", shell, piece, flat_trim=True)
        skin(piece, model, f"topTrim{index}")
        if cut.drop < 300:
            variants(piece, block, pattern, index)
    pack(model.library)
    path = output / f"tops-corsets-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(CUTS)} cuts, {path.stat().st_size/2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)

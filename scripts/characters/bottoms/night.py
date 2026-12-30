"""Bake the independent evening trouser library without rebuilding any earlier cuts."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from bottoms import night_evening, night_shorts, night_street
from bottoms.cuts import Cut
from bottoms.night_patterns import shape
from bottoms.pattern import Pattern
from bottoms.sewing import garment, sew
from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from underwear.block import Block
from underwear.finish import skin
from underwear.panels import LEGS


# Reuse the curved denim and running hems for the two highest side openings.
NIGHT = {
    51: (Cut("cutoffs", 191, 61, 31, 5, 3, (5, 7, 0, 0, 0), 1), night_shorts.frayed),
    52: (Cut("trail", 214, 102, 91, 13, 4, (7, 8, 0, 0, 0), 1), night_shorts.corset),
    53: (Cut("rocker", 883, 71, 41, 15, 8, (6, 8, 9, 15, 64), 2), night_street.rocker),
    54: (Cut("cutout", 828, 54, 25, 28, 4, (5, 5, 6, 5, 7), 1), night_street.cutout),
    55: (Cut("rave", 868, 52, 33, 54, 106, (33, 54, 78, 71, 44), 6), night_street.rave),
    56: (Cut("palazzo", 884, 95, 55, 17, 47, (23, 35, 53, 65, 114), 6), night_evening.fans),
    57: (Cut("biker", 858, 83, 37, 22, 14, (13, 17, 18, 12, 21), 2), night_street.biker),
    58: (Cut("tuxedo", 849, 99, 73, 9, 17, (16, 20, 19, 13, 24), 1), night_evening.tuxedo),
    59: (Cut("chain", 272, 78, 40, 31, 26, (17, 32, 54, 0, 0), 3), night_shorts.chains),
    60: (Cut("flounce", 884, 86, 38, 21, 6, (6, 7, 8, 32, 58), 2), night_evening.flounces),
}


def make(pattern, index):
    """Keep the foundation continuous beneath every inset, strap and flounce."""
    model = pattern.model
    cut, detail = NIGHT[index]
    piece = pattern.cut(cut)
    shape(pattern, piece, cut)
    shell = sew(piece, model, cut, folded=True)
    detail(shell, pattern, cut)
    garment(shell, model, f"bottom{index}", piece.values.get("smooth"))
    if cut.cropped:
        skin(piece, model, f"bottomLegs{index}", LEGS)


def bake(body, height, output):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    pattern = Pattern(Block(model))
    for index in NIGHT:
        make(pattern, index)
    compact(model.library)
    path = output / f"bottoms-night-{body}.glb"
    model.library.save(path)
    print(f"{path}  {len(NIGHT)} cuts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)

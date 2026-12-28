"""Bake the adult trousers from the local CC0 source already used by layers.py."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from bottoms import drapery, sport, street, work
from bottoms.cuts import CUTS
from bottoms.pattern import Pattern
from bottoms.sewing import garment, sew
from bottoms.volume import drape
from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from underwear.block import Block
from underwear.finish import skin
from underwear.panels import LEGS


def bake(body, height, output):
    """Keep each cut in one draw call and export the exposed leg skin only for cropped hems."""
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    pattern = Pattern(Block(model))
    for index, cut in CUTS.items():
        piece = pattern.cut(cut)
        drape(pattern, piece, cut)
        shell = sew(piece, model, cut)
        if index <= 11 or cut.style == "chute":
            sport.decorate(shell, pattern, cut)
        if 12 <= index <= 17:
            street.decorate(shell, pattern, cut)
        if cut.style in ("fitter", "paint", "guild"):
            work.decorate(shell, pattern, cut)
        drapery.decorate(shell, pattern, cut)
        garment(shell, model, f"bottom{index}")
        if cut.cropped:
            skin(piece, model, f"bottomLegs{index}", LEGS, gradient=True)
    compact(model.library)
    path = output / f"bottoms-{body}.glb"
    model.library.save(path)
    print(f"{path}  {len(CUTS)} cuts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)

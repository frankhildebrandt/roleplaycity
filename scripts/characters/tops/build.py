"""Bake the adult tops from the local CC0 inputs used by the shared layers."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from tops.cuts import CUTS
from tops.details import decorate
from tops.sewing import garment, sew
from tops.tailor import tailor
from tops.waists import variants
from underwear.block import Block
from underwear.finish import skin
from underwear.waist import Pattern


def bake(body, height, output):
    """Bake the cloth and its matching exposed skin from one set of cut edges."""
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    pattern = Pattern(block)
    for index, cut in CUTS.items():
        piece = tailor(block, cut)
        shell = sew(piece, model)
        decorate(shell, block, cut)
        garment(model, f"top{index}", shell, piece)
        skin(piece, model, f"topTrim{index}")
        if cut.drop < 400:
            variants(piece, block, pattern, index)
    compact(model.library)
    path = output / f"tops-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(CUTS)} tops, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)

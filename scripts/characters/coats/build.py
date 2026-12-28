"""Bake both jacket libraries from the local CC0 inputs already used by the adult layers."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from coats.cuts import CUTS
from coats.details import decorate
from coats.tailor import tailor
from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from tops.sewing import garment, sew
from underwear.block import Block
from underwear.finish import skin


def bake(body, height, output):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    for index, cut in CUTS.items():
        piece = tailor(block, cut)
        shell = sew(piece, model)
        decorate(shell, block, cut)
        garment(model, f"coat{index}", shell, piece)
        skin(piece, model, f"coatTrim{index}")
    compact(model.library)
    path = output / f"coats-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(CUTS)} jackets, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)

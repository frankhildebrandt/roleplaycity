"""Bake both jacket libraries from the local CC0 inputs already used by the adult layers."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from coats.cuts import CUTS, OPEN
from coats.details import decorate
from coats.open_front import layer
from coats.tailor import tailor
from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from tops.sewing import garment, sew
from underwear.block import Block
from underwear.finish import skin


def original(block):
    model = block.model
    for index, cut in CUTS.items():
        piece = tailor(block, cut)
        shell = sew(piece, model)
        decorate(shell, block, cut)
        garment(model, f"coat{index}", shell, piece)
        skin(piece, model, f"coatTrim{index}")


def bake(body, height, output, opened=False):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    if opened:
        for index, (cut, profile) in OPEN.items():
            layer(block, index, cut, profile)
    else:
        original(block)
    compact(model.library)
    prefix = "coats-open" if opened else "coats"
    path = output / f"{prefix}-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(OPEN if opened else CUTS)} jackets, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--open-only", action="store_true", help="Only rebuild the open jackets from cut 23 onwards")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for body, height in (("male", 1.81), ("female", 1.70)):
        if not args.open_only:
            bake(body, height, args.output)
        bake(body, height, args.output, opened=True)

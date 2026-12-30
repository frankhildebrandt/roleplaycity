"""Bake both jacket libraries from the local CC0 inputs already used by the adult layers."""

import argparse
from importlib import import_module
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from coats.cuts import CUTS, OPEN
from coats.details import decorate
from coats.edges import jacket
from coats.open_front import layer
from coats.tailor import tailor
from dresses.pack import compact
from layers_mesh import Model
from nightlife.pack import compact as compact_slices
from source import OUTPUT
from tops.sewing import garment
from underwear.block import Block
from underwear.finish import skin


PACKS = ("atelier", "rider", "metro", "baltic", "shift")


def original(block):
    model = block.model
    for index, cut in CUTS.items():
        piece = tailor(block, cut)
        thickness = {"down": 8, "bomber": 5, "record": 4, "fan": 1.5, "studio": 1.5}.get(cut.style, 2.5)
        shell = jacket(piece, model, thickness=thickness)
        decorate(shell, block, cut)
        garment(model, f"coat{index}", shell, piece)
        skin(piece, model, f"coatTrim{index}")


def bake(body, height, output, opened=False, pack=None):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    if pack:
        collection = import_module(f"coats.{pack}")
        for index, (cut, profile) in collection.OPEN.items():
            layer(block, index, cut, profile, finish=collection.FINISH[cut.style],
                  **collection.OPTIONS.get(index, {}))
    elif opened:
        for index, (cut, profile) in OPEN.items():
            layer(block, index, cut, profile)
    else:
        original(block)
    if opened or pack:
        compact(model.library)
    else:
        compact_slices(model.library)
    prefix = f"coats-{pack}" if pack else "coats-open" if opened else "coats"
    count = len(collection.OPEN) if pack else len(OPEN if opened else CUTS)
    path = output / f"{prefix}-{body}.glb"
    model.library.save(path)
    print(f"{path}: {count} jackets, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    choice = parser.add_mutually_exclusive_group()
    choice.add_argument("--pack", choices=PACKS)
    choice.add_argument("--open-only", action="store_true", help="Only rebuild the open jackets from cut 23 onwards")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for body, height in (("male", 1.81), ("female", 1.70)):
        if not args.open_only and not args.pack:
            bake(body, height, args.output)
        bake(body, height, args.output, opened=True, pack=args.pack)

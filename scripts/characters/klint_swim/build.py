"""Bake the Klint swim patterns onto the two adult CC0 MakeHuman fitting blocks."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from klint_swim.cuts import BOTTOMS, SUITS, TOPS
from layers_mesh import Model
from separates.swim import half
from source import OUTPUT
from swimwear import panels
from swimwear.build import fabric
from swimwear.details import collar, decorate
from swimwear.tailor import tailor
from tops.sewing import sew
from underwear.block import Block
from underwear.finish import skin
from underwear.panels import LEGS


def suit(block, cut, index):
    """Continue the top's bindings over the waist without a second skin layer."""
    piece = tailor(block, cut)
    panels.suits(piece, cut.style)
    panels.bikinis(piece, cut.style)
    panels.neoprene(piece, block, cut.style)
    shell = sew(piece, block.model)
    if cut.style in ("shorty", "surf"):
        collar(shell, block.shoulder)
    decorate(shell, block, cut)
    fabric(shell, block.model, piece, index)
    skin(piece, block.model, f"swimTrim{index}")
    skin(piece, block.model, f"swimLegs{index}", LEGS)


PACKS = {"tops": (115, TOPS), "bottoms": (30, BOTTOMS), "suits": (24, SUITS)}


def bake(body, group, output):
    """Use distinct mesh IDs for tops and suits, which share the character's neckline lookup."""
    model = Model(body, 1.81 if body == "male" else 1.70)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    first, patterns = PACKS[group]
    for index, pattern in enumerate(patterns, first):
        if group == "suits":
            suit(block, pattern, index)
        else:
            half(block, pattern, index, group == "tops")
    path = output / f"swimwear-klint-{group}-{body}.glb"
    compact(model.library)
    model.library.save(path)
    print(f"{path}: {len(patterns)} pieces, {path.stat().st_size / 2**20:.2f} MiB", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--body", choices=("male", "female"))
    parser.add_argument("--group", choices=PACKS)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for body in [args.body] if args.body else ("male", "female"):
        for group in [args.group] if args.group else PACKS:
            bake(body, group, args.output)

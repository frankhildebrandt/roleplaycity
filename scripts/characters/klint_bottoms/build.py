"""Run python scripts/characters/klint_bottoms/build.py with the local CC0 MakeHuman data."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from bottoms.pattern import Pattern
from bottoms.sewing import garment, sew
from dresses.pack import compact
from klint_bottoms.gore import skirts
from klint_bottoms.inlays import tailor
from klint_bottoms.patterns import CUTS
from klint_bottoms.trim import finish
from layers_mesh import Model
from source import OUTPUT
from underwear.block import Block
from underwear.finish import skin
from underwear.panels import LEGS


HEIGHTS = {"male": 1.81, "female": 1.70}
PACKS = ("bottoms-klint-1", "bottoms-klint-2", "bottoms-klint-3", "bottoms-klint-4", "skirts-klint")


def trousers(model, first):
    """Keep the adjoining legs and the folded shorts in the same rig library."""
    pattern = Pattern(Block(model))
    for index in range(first, first + 19):
        cut = CUTS[index]
        piece = pattern.cut(cut)
        tailor(pattern, piece, cut, index)
        shell = sew(piece, model, cut, folded=True)
        finish(shell, pattern, index, cut)
        garment(shell, model, f"bottom{index}", piece.values.get("smooth"))
        if cut.cropped:
            skin(piece, model, f"bottomLegs{index}", LEGS)


def bake(body, pack, output):
    model = Model(body, HEIGHTS[body])
    library = model.library
    library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    if pack == "skirts-klint":
        skirts(model)
    else:
        trousers(model, 97 + PACKS.index(pack) * 19)
    compact(library)
    path = output / f"{pack}-{body}.glb"
    library.save(path)
    print(f"{path}: {len(library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--body", choices=HEIGHTS)
    parser.add_argument("--pack", choices=PACKS)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for pack in (args.pack,) if args.pack else PACKS:
        for body in (args.body,) if args.body else HEIGHTS:
            bake(body, pack, args.output)

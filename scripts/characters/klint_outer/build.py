"""Bake eight new outer layers per library from the local CC0 character blocks."""

import argparse
from functools import partial
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from coats.open_front import layer
from klint_outer.cloth import outline
from klint_outer.details import trim
from klint_outer.metadata import export
from klint_outer.patterns import RACKS
from layers_mesh import Model
from nordsteg.build import pack
from nordsteg.pattern import tailor
from source import OUTPUT, ROOT
from underwear.block import Block


def bake(first, body, height, output):
    model = Model(body, height)
    block = Block(model)
    library = model.library
    doc = library.document
    doc["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    for index, design in enumerate(RACKS[first], first):
        print(f"{body} {index} {design.cut.style}", flush=True)
        panels = partial(outline, design=design)
        layer(block, index, design.cut, design.gap, armhole=design.armhole,
              thickness=1.3 if design.cut.chest < 35 else 1.8,
              paneling=partial(tailor, panels=panels, block=block), finish=partial(trim, design=design))
    pack(library)
    doc["materials"][0]["name"] = "Klint"
    path = output / f"coats-klint-{first}-{body}.glb"
    library.save(path)
    print(f"{path}: {len(doc['meshes'])} cuts, {path.stat().st_size / 2**20:.2f} MiB", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--rack", type=int, choices=RACKS, nargs="+", default=RACKS)
    args = parser.parse_args()
    if args.output == OUTPUT:
        export(ROOT / "games/linden/character/klint_coats.lua")
    args.output.mkdir(parents=True, exist_ok=True)
    for rack in args.rack:
        for rig, stature in (("male", 1.81), ("female", 1.70)):
            bake(rack, rig, stature, args.output)

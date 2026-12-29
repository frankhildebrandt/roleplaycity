"""Bake the Sielkante men's collection for both adult rigs from the local CC0 fitting block."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from sielkante import trousers, water


PACKS = {"bottoms": trousers.bake, "swimwear": water.bake}
HEIGHTS = {"male": 1.81, "female": 1.70}


def bake(body, pack, output):
    """Keep swim gear separately loadable and share identical attribute blocks within a library."""
    model = Model(body, HEIGHTS[body])
    library = model.library
    library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    PACKS[pack](model)
    compact(library)
    path = output / f"{pack}-sielkante-{body}.glb"
    library.save(path)
    print(f"{path}  {len(library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--pack", choices=PACKS)
    parser.add_argument("--body", choices=HEIGHTS)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for body in (args.body,) if args.body else HEIGHTS:
        for pack in (args.pack,) if args.pack else PACKS:
            bake(body, pack, args.output)

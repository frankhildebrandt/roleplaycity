"""Fit the Kantwasser trousers, overshorts, kilt and neoprene to both adult rigs."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from kaje import kilt, surf, trousers
from layers_mesh import Model
from source import OUTPUT


PACKS = {"bottoms": trousers.bake, "skirts": kilt.bake, "swimwear": surf.bake}


def bake(body, height, output, pack):
    """Keep the three layers independently loadable by the wardrobe."""
    model = Model(body, height)
    library = model.library
    library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    PACKS[pack](model)
    compact(library)
    path = output / f"{pack}-kaje-{body}.glb"
    library.save(path)
    print(f"{path}  {len(library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--pack", choices=PACKS)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for name in (args.pack,) if args.pack else PACKS:
        for body, height in (("male", 1.81), ("female", 1.70)):
            bake(body, height, args.output, name)

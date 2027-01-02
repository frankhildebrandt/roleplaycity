"""Bake the Faltensteg workwear collection using the local adult fitting blocks."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from layers_mesh import Model
from source import OUTPUT
from trade import apron, overall, shirts, uniforms
from underwear.build import pack


LIBRARIES = {"tops": shirts, "coats": uniforms, "coveralls": overall, "dresses": apron}


def bake(body, height, output, family):
    """Keep the original bind pose in each independently loaded library."""
    model = Model(body, height)
    model.library.compact = True
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    LIBRARIES[family].bake(model)
    pack(model.library)
    path = output / f"{family}-trade-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(model.library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--pack", choices=LIBRARIES, help="Build just this family for both rigs")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for family in [args.pack] if args.pack else LIBRARIES:
        bake("male", 1.81, args.output, family)
        bake("female", 1.70, args.output, family)

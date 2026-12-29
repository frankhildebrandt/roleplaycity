"""Bake the four Kaimasche libraries on both adult rigs from the local CC0 inputs."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from layers_mesh import Model
from revier import apiary, gowns, jackets, shirts
from source import OUTPUT
from underwear.build import pack


FAMILIES = {"tops": shirts, "coats": jackets, "coveralls": apiary, "dresses": gowns}


def bake(family, output):
    """Keep the original skin and bind pose, deduplicating attributes within each file."""
    for body, height in (("male", 1.81), ("female", 1.70)):
        model = Model(body, height)
        library = model.library
        library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
        FAMILIES[family].bake(model)
        if family == "coats":
            compact(library)
        else:
            pack(library)
        path = output / f"{family}-revier-{body}.glb"
        library.save(path)
        print(f"{path}: {len(library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--pack", choices=FAMILIES, help="Build just this family for both rigs")
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    for name in [options.pack] if options.pack else FAMILIES:
        bake(name, options.output)

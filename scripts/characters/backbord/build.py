"""Bake the Backbord collections from the two local MakeHuman fitting blocks."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from backbord import briefs, coveralls, stockings
from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from underwear.build import pack


FAMILIES = {"coveralls": coveralls, "underwear": briefs, "stockings": stockings}


def bake(family, output):
    """Build and discard one library at a time, keeping duplicate attribute streams only once."""
    for body, height in (("male", 1.81), ("female", 1.70)):
        model = Model(body, height)
        library = model.library
        library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
        FAMILIES[family].bake(model)
        if family == "stockings":
            compact(library)
        else:
            pack(library)
        path = output / f"{family}-backbord-{body}.glb"
        library.save(path)
        print(f"{path}: {len(library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--pack", choices=FAMILIES, help="Build one family on both rigs")
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    for name in [options.pack] if options.pack else FAMILIES:
        bake(name, options.output)

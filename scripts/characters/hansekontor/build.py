"""Bake the shared Hansekontor library for both adult bind poses."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from hansekontor import bar, base, club, harbour, office, pattern, stage, work
from layers_mesh import Model
from quantize import quantize
from source import OUTPUT
from underwear.mannequin import shirt_block
from underwear.build import pack


SHIRTS = work.SHIRTS | harbour.SHIRTS | bar.SHIRTS | office.SHIRTS | club.SHIRTS | stage.SHIRTS


def bake(body, height, output):
    """Reuse the same skeleton, fitted seams and fabric atlas across the whole collection."""
    model = Model(body, height)
    block = shirt_block(model)
    library = model.library
    library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    assert SHIRTS.keys() == set(range(68, 98)) and base.VESTS.keys() == set(range(13, 19))
    for index, shirt in sorted(SHIRTS.items()):
        pattern.make(block, index, shirt)
    for index, cut in base.VESTS.items():
        base.make(block, index, cut)
    if body == "female":
        quantize(library, preserve_seams=True, morphs=("bust", "underShirt", "backEase", "underPoint"))
    pack(library)
    path = output / f"tops-hansekontor-{body}.glb"
    library.save(path)
    print(f"{path}: {len(library.document['meshes'])} parts, {path.stat().st_size / 2**20:.3f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, options.output)
    bake("female", 1.70, options.output)

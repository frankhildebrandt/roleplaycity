"""Bake the five Klint collections on both adult MakeHuman rigs."""

import argparse
from pathlib import Path
import sys

# Replace the script folder, whose bottoms.py would hide the shared bottoms package.
sys.path[0] = str(Path(__file__).resolve().parents[1])

from klint_underwear import bottoms, tops
from layers_mesh import Model
from source import OUTPUT
from underwear.block import Block
from underwear.mannequin import fit_cups
from underwear.build import pack


def bake(body, height, output, group):
    """Write one self-contained set, including the matching torso, waist and legs."""
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    fit_cups(block)
    for i in range((group - 1) * 15, group * 15):
        tops.bake(block, 28 + i)
        bottoms.bake(block, 42 + i)
    pack(model.library)
    path = output / f"underwear-klint{group}-{body}.glb"
    model.library.save(path)
    print(f"{path}  {path.stat().st_size / 2**20:.2f} MiB", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    for group in range(1, 6):
        for body, height in (("male", 1.81), ("female", 1.70)):
            bake(body, height, options.output, group)

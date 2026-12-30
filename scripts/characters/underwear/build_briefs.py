"""Bake the additional briefs as a separate library for each adult rig."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from layers_mesh import Model
from source import OUTPUT
from underwear import finish, openwork, tangas, weights
from underwear.block import Block
from underwear.build import pack
from underwear.panels import LEGS


def bake(gender, height, output):
    model = Model(gender, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    cuts = [(tangas, *item) for item in tangas.CUTS.items()] + [(openwork, *item) for item in openwork.CUTS.items()]
    for draft, index, cut in cuts:
        piece = block.piece(block.legs)
        weights.stride(piece, block, waist=(0.080, 0))
        finish.prepare(piece, block, lower=True, thickness=0.00065)
        draft.tailor(piece, block, cut)
        finish.skin(piece, model, f"waist{index}")
        finish.skin(piece, model, f"legs{index}", LEGS)
        finish.garment(piece, model, f"briefs{index}", elastic=True)
    path = output / f"underwear-briefs-{gender}.glb"
    pack(model.library)
    model.library.save(path)
    print(f"{path}  {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    for body, height in (("male", 1.81), ("female", 1.70)):
        bake(body, height, options.output)

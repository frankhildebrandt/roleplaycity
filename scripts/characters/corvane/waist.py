"""Bake the cloth that carries a body from the waist into any trousers, shared by every body of the house."""

import argparse
from pathlib import Path
import sys

sys.path[0] = str(Path(__file__).resolve().parents[1])

from corvane.build import HEIGHTS
from corvane.sewing import UPPER
from layers_mesh import Model
from quantize import quantize
from source import OUTPUT
from underwear import finish, waist
from underwear.block import Block
from underwear.build import pack


def sew(piece, model, name):
    """Lay the cloth over the fitted abdomen. The top edge meets the upper half of the body."""
    piece.values["outer"] = piece.points + UPPER * piece.values["normal"]
    finish.garment(piece, model, "body" + name)


def bake(rig, output):
    model = Model(rig, HEIGHTS[rig])
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    sew(finish.rolled(block), model, "waist")
    for name, piece in waist.bridges(block):
        sew(piece, model, name)
    quantize(model.library)
    pack(model.library)
    path = output / f"corvane-waist-{rig}.glb"
    model.library.save(path)
    print(f"{path.name}  {path.stat().st_size / 2**20:.2f} MiB", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    options = parser.parse_args()
    for body in HEIGHTS:
        bake(body, options.output)

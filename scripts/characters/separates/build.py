"""Bake independent bathing pieces, shirts and open jackets for both adult rigs."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.details import pocket
from dresses.applique import Surface
from dresses.pack import compact
from layers_mesh import Model
from separates import jackets, shorts, swim, underwear_layers
from source import OUTPUT
from tops.cuts import Cut
from tops.sewing import garment, sew
from tops.tailor import tailor
from underwear.block import Block
from underwear.mannequin import shirt_block
from underwear.finish import skin


def work_shirt(block):
    """Keep the original work shirt separate from the workwear bib."""
    model = block.model
    cut = Cut("work", 452, 29, 8, 77, 0, 0.68, 16, 13, 19)
    piece = tailor(block, cut)
    shell = sew(piece, model, cut)
    pocket(Surface(shell), 0.089, block.shoulder - 0.103, 0.081)
    garment(model, "top26", shell, piece)
    skin(piece, model, "topTrim26")


def bake(body, height, output):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = shirt_block(model)
    work_shirt(block)
    underwear_layers.bake(block)
    block = Block(model)
    jackets.bake(block)
    shorts.bake(block)
    swim.bake(block)
    compact(model.library)
    path = output / f"separates-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(model.library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)

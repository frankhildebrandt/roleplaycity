"""Fit the costume library to both adult rigs using the local MakeHuman CC0 data."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.applique import Surface
from layers_mesh import Model
from source import OUTPUT

from costumes import back, fantasy, giraffe, mascots, neck, owl, unicorn, wings
from costumes.block import Block
from costumes.collars import collar
from costumes.cuts import CUTS
from costumes.edges import finish
from costumes.pack import compact
from costumes.tails import tails


def bake(body, height, output):
    """Preserve the order of the original cuts and append the fitted mascots."""
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting mesh CC0 MakeHuman"
    block = Block(model)
    pieces = {}
    for number, cut in CUTS.items():
        shell, edges = block.sew(cut, number)
        cut.decorate(Surface(shell), block.shoulder, block.waist)
        back.decorate(shell, block, cut.style)
        wings.frame(shell, block, cut.style)
        if cut.style == "reef":
            fantasy.fins(shell, [shell.rows[0][edge] for edge in edges[3:]])
        if cut.style == "owl":
            shell.headpiece(owl.mask, shell, model)
        collar(shell, shell.rows[0][edges[0]], block, cut.style)
        tails(shell, block, cut)
        finish(shell, edges, cut, block.waist)
        pieces.update(shell.save(model, number))
    mascots.bake(block, pieces)
    path = output / f"costumes-{body}.glb"
    original = len(model.library.document["bufferViews"])
    neck.lining(block)
    compact(model.library, pieces, original)
    neck.solo(model, "costumeHeadPlush18", giraffe.tuck)
    neck.solo(model, "costumeBodyPlush19", unicorn.fold)
    model.library.save(path)
    print(f"{path}: {len(CUTS) + 3} costumes, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)

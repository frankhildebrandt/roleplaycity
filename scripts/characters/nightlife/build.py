"""Bake eleven concert and nightlife dresses on the two adult MakeHuman rigs."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from layers_mesh import Model
from source import OUTPUT
from underwear.block import Block

from nightlife import bodice, skirt
from nightlife.cuts import CUTS
from nightlife.details import decorate
from nightlife.pack import compact, sequins


def bake(body, height, output):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting mesh CC0 MakeHuman"
    block = Block(model)
    for number, cut in CUTS.items():
        shell, seam, piece = bodice.sew(block, cut, number)
        pattern, hem = skirt.sew(shell, model, cut, seam)
        decorate(shell, block, piece, pattern, hem)
        shell.export(model, f"dress{number}", draped=True)
        if cut.style in ("zip", "prism"):
            sequins(model.library, cut, pattern.waist)
    compact(model.library)
    path = output / f"nightlife-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(CUTS)} dresses, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)

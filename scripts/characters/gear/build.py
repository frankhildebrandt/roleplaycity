"""Bake the straps of worn bags for both adult rigs: build.py [--rig female]."""

import argparse
from pathlib import Path
import sys

sys.path[0] = str(Path(__file__).resolve().parents[1])

from gear.straps import DESIGNS
from harness.build import HEIGHTS
from harness.fittings import Harness
from harness.surface import Surface
from layers_mesh import Model
from quantize import quantize
from source import OUTPUT
from underwear.build import pack


def bake(rig, output):
    model = Model(rig, HEIGHTS[rig])
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    surface = Surface(model)
    for name, design in DESIGNS.items():
        harness = Harness(surface)
        design(harness)
        print(f"{rig} {name:12} {harness.export(name):6} points", flush=True)
    quantize(model.library)
    pack(model.library)
    path = output / f"gear-{rig}.glb"
    model.library.save(path)
    print(f"{path.name}  {path.stat().st_size / 2**20:.2f} MiB", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rig", nargs="+", choices=HEIGHTS, default=list(HEIGHTS))
    parser.add_argument("--output", type=Path, default=OUTPUT)
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    for body in options.rig:
        bake(body, options.output)

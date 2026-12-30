"""Bake the harnesses of Thornbuckle, one library per series and adult rig: build.py [--series club] [--rig female]."""

import argparse
from concurrent.futures import ProcessPoolExecutor
from itertools import product
from pathlib import Path
import sys

sys.path[0] = str(Path(__file__).resolve().parents[1])

from harness import club, gothic, leather
from harness.fittings import Harness
from harness.surface import Surface
from layers_mesh import Model
from quantize import quantize
from source import OUTPUT
from underwear.build import pack

HEIGHTS = {"male": 1.81, "female": 1.70}
SERIES = {"leather": leather.DESIGNS, "gothic": gothic.DESIGNS, "club": club.DESIGNS}


def bake(series, rig, output):
    model = Model(rig, HEIGHTS[rig])
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    surface = Surface(model)
    for cut, design in SERIES[series].items():
        harness = Harness(surface)
        design(harness)
        print(f"{rig} {cut:3} {design.__name__:16} {harness.export(f'harness{cut}'):6} points", flush=True)
    quantize(model.library)
    pack(model.library)
    path = output / f"harness-{series}-{rig}.glb"
    model.library.save(path)
    return f"{path.name}  {path.stat().st_size / 2**20:.2f} MiB"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rig", nargs="+", choices=HEIGHTS, default=list(HEIGHTS))
    parser.add_argument("--series", nargs="+", choices=SERIES, default=list(SERIES))
    parser.add_argument("--output", type=Path, default=OUTPUT)
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor(4) as pool:
        jobs = [pool.submit(bake, *job, options.output) for job in product(options.series, options.rig)]
        for job in jobs:
            print(job.result(), flush=True)

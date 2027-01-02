"""Bake one Corvane series as five small libraries per adult rig: build.py SERIES [--pack N] [--rig female]."""

import argparse
from concurrent.futures import ProcessPoolExecutor
from importlib import import_module
from itertools import product
from pathlib import Path
import sys

sys.path[0] = str(Path(__file__).resolve().parents[1])

from corvane.workroom import Workroom
from layers_mesh import Model
from quantize import quantize
from source import OUTPUT
from underwear.build import pack
from underwear.mannequin import fit_cups, fit_torso

HEIGHTS = {"male": 1.81, "female": 1.70}
PACKS = 5


def share(cuts, number):
    """Split consecutive cuts evenly over the packs, as games/linden/character/corvane.lua expects."""
    return [cut for i, cut in enumerate(cuts) if 1 + i * PACKS // len(cuts) == number]


def bake(series, number, rig, output):
    module = import_module("corvane." + series)
    model = Model(rig, HEIGHTS[rig])
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    room = Workroom(model)
    if series in ("underboob", "cutouts", "crops"):
        fit_torso(room.block)
    elif "bra" in module.SLOTS:
        fit_cups(room.block)
    for slot, cuts in module.SLOTS.items():
        current = room
        if series == "lounge" and slot == "top":
            current = Workroom(model)
            fit_cups(current.block, drape=True)
        for index in share(cuts, number):
            try:
                module.bake(current, slot, index)
            except Exception as error:
                raise RuntimeError(f"{series} {rig} {slot} {index}") from error
    quantize(model.library)
    pack(model.library)
    path = output / f"corvane-{series}-{number}-{rig}.glb"
    model.library.save(path)
    return f"{path.name}  {path.stat().st_size / 2**20:.2f} MiB"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("series")
    parser.add_argument("--pack", type=int, nargs="+", choices=range(1, PACKS + 1), default=range(1, PACKS + 1))
    parser.add_argument("--rig", nargs="+", choices=HEIGHTS, default=list(HEIGHTS))
    parser.add_argument("--jobs", type=int, default=2)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor(options.jobs) as pool:
        jobs = [pool.submit(bake, options.series, number, rig, options.output)
                for number, rig in product(options.pack, options.rig)]
        for job in jobs:
            print(job.result(), flush=True)

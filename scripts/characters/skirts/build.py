"""Bake both libraries of separate skirts from the pinned CC0 character data."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from skirts.cuts import CUTS
from skirts.details import decorate
from skirts.panels import panels
from skirts.waist import Waist


def bake(body, height, output):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    waist = Waist(model)
    for index, cut in CUTS.items():
        shell = panels(waist, cut)
        decorate(shell, waist, cut)
        waist.export(shell, f"skirt{index}")
    compact(model.library)
    path = output / f"skirts-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(CUTS)} skirts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)

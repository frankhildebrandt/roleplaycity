"""Fit the Lindenholm street trousers, overshorts and coveralls to both adult rigs."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from workshop import coveralls, trousers


def bake(body, height, output):
    """Keep the one-piece outfits independent of the trouser and overshort library."""
    for prefix, make in (("bottoms-yard", trousers.bake), ("coveralls", coveralls.bake)):
        model = Model(body, height)
        model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
        make(model)
        compact(model.library)
        path = output / f"{prefix}-{body}.glb"
        model.library.save(path)
        print(f"{path}  {len(model.library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)

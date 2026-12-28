"""Bake one interchangeable pair per cut for the two adult character rigs."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from footwear import Shoe, boots, street, summer
from footwear.export import pair
from footwear.feet import feet
from footwear.fit import Fit
from layers_mesh import Model
from source import OUTPUT


def bake(body, height, output):
    fit = Fit(Model(body, height))
    library = fit.model.library
    library.document["asset"]["copyright"] = "RoleplayCity, character mesh and rig CC0 MakeHuman"
    feet(fit, "shoeAnkles")
    feet(fit, "shoeShins")
    for catalogue in (street, boots, summer):
        for cut in catalogue.NAMES:
            shoe = Shoe()
            catalogue.build(shoe, cut)
            pair(fit, shoe, cut)
            if shoe.open:
                feet(fit, f"shoeFeet{cut}", shoe)
    compact(library)
    path = output / f"footwear-{body}.glb"
    library.save(path)
    print(f"{path}  {len(library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)

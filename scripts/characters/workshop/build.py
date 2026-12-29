"""Build the streetwear or service collection for both adult rigs in Lindenholm."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from underwear import service as underwear
from underwear.build import pack
from workshop import coveralls, saumsprung, trousers


def bake(body, height, output, service=False):
    """Keep the two collections and their interchangeable layers independently loadable."""
    libraries = (("bottoms-yard", trousers.bake, compact), ("coveralls", coveralls.bake, compact))
    if service:
        libraries = (("skirts-service", saumsprung.skirts, compact),
                     ("bottoms-service", saumsprung.shorts, compact),
                     ("underwear-service", underwear.bake, pack))
    for prefix, make, compress in libraries:
        model = Model(body, height)
        model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
        make(model)
        compress(model.library)
        path = output / f"{prefix}-{body}.glb"
        model.library.save(path)
        print(f"{path}  {len(model.library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--service", action="store_true", help="Build just the laundry, kitchen and vintage shop collection.")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for body, height in (("male", 1.81), ("female", 1.70)):
        bake(body, height, args.output, args.service)

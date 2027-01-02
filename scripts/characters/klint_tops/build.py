"""Run with the character build environment and the local CC0 MakeHuman cache."""

import argparse
from importlib import import_module
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from hansekontor.pattern import make
from layers_mesh import Model
from source import OUTPUT
from underwear.mannequin import shirt_block
from underwear.build import pack


GROUPS = ("business", "evening", "club", "street", "daily",
          "sport", "work", "retro", "summer", "avantgarde")


def bake(group, body, height, output):
    """Match the ten consecutive shop slots to a pair of cloth and skin meshes each."""
    shirts = import_module("klint_tops." + group).SHIRTS
    first = 123 + 10 * GROUPS.index(group)
    assert set(shirts) == set(range(first, first + 10))
    model = Model(body, height)
    block = shirt_block(model)
    library = model.library
    library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    for index, shirt in shirts.items():
        try:
            make(block, index, shirt)
        except Exception as error:
            raise RuntimeError(f"{body} top{index}") from error
    pack(library)
    path = output / f"tops-klint-{group}-{body}.glb"
    library.save(path)
    print(f"{path}  {path.stat().st_size / 2**20:.2f} MiB", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--group", nargs="+", choices=GROUPS, default=GROUPS)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for group in args.group:
        bake(group, "male", 1.81, args.output)
        bake(group, "female", 1.70, args.output)

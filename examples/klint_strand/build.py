"""Generate and import the sun lounger of South Sands and the bar stool of Saltlight."""

import argparse
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts"), str(ROOT / "examples/eigenheim")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from lounger import lounger
from stool import FINISHES, stool

RECIPES = {"strand_liege": (lounger, None), "saltlight_barhocker": (stool, FINISHES)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("names", nargs="*", help="Defaults to both models.")
    parser.add_argument("--work", type=Path, default=ROOT / "build-next-strand/work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    if unknown := set(args.names) - set(RECIPES):
        parser.error(f"Unknown models: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.names or RECIPES:
        recipe, finishes = RECIPES[name]
        models = [Model(i) for i in range(3)]
        for model in models:
            recipe(model)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(models, finishes))
        asset = import_asset(path, name, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}")


if __name__ == "__main__":
    main()

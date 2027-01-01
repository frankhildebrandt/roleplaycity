"""Generate and import the furnishings of Tidebound, the wedding venue of The Breakers."""

import argparse
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.finish import Finish
from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

import prints as p
from accents import bowl, lantern, lectern
from arch import arch
from feast import bar, cake, table
from seating import aisle, chair

RECIPES = {
    "gezeiten_bogen": arch,
    "gezeiten_stuhl": chair,
    "gezeiten_stuhl_strauss": aisle,
    "gezeiten_tafel": table,
    "gezeiten_bar": bar,
    "gezeiten_torte": cake,
    "gezeiten_gesteck": bowl,
    "gezeiten_pult": lectern,
    "gezeiten_windlicht": lantern,
}

FINISHES = {
    p.ash: Finish(.55, 0, 1.2), p.STONE: Finish(.75), p.BRASS: Finish(.32, .85),
    p.GLAZE: Finish(.3), p.CHAMPAGNE: Finish(.2), p.INK: Finish(.6),
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Defaults to the whole collection.")
    parser.add_argument("--work", type=Path, default=ROOT / "build/models-work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    if unknown := set(args.ids) - RECIPES.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or RECIPES:
        models = [Model(i) for i in range(3)]
        for model in models:
            RECIPES[name](model)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(models, FINISHES))
        asset = import_asset(path, name, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:24} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}", flush=True)


if __name__ == "__main__":
    main()

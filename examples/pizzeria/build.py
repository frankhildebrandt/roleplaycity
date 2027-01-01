"""Rebuild one or more Glutmöwe models, including all LODs and collision boxes."""

import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from brand import PLATES, board, carton, crest, sign, vintage, wall_menu
from canvas import awning
from cellar import barrel, cellar, rack, stairs
from envelope import shell
from interior import partitions, slider
from food import basil, dough, pizza, tray
from linens import aprons
from opened import carton_open
from oven import oven, peel
from palette import FINISHES
from storage import cooler, lockers, shelves
from tables import bottle, candle, counter, runner

RECIPES = {
    "haus": shell,
    "markise": awning,
    "moewe": crest,
    "schild": sign,
    "tafel": board,
    "karton": carton,
    "karton_offen": carton_open,
    **PLATES,
    "ausbau": partitions,
    "tuer": slider,
    "treppe": stairs,
    "keller": cellar,
    "weinregal": rack,
    "fass": barrel,
    "ofen": oven,
    "schieber": peel,
    "moewenrot": pizza,
    "basilikum": basil,
    "teiglinge": dough,
    "zutaten": tray,
    "theke": counter,
    "laeufer": runner,
    "kerze": candle,
    "rotwein": bottle,
    "kuehlregal": shelves,
    "aggregat": cooler,
    "spinde": lockers,
    "schuerzen": aprons,
    "karte": wall_menu,
    "fassprobe": vintage,
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Default: the complete pizzeria.")
    parser.add_argument("--work", type=Path, default=HERE / ".work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    recipes = {"pizzeria_" + key: draw for key, draw in RECIPES.items()}
    if unknown := set(args.ids) - recipes.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or recipes:
        models = [Model(lod) for lod in range(3)]
        for model in models:
            recipes[name](model)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(models, FINISHES))
        asset = import_asset(path, name, args.output)
        counts = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {counts}")


if __name__ == "__main__":
    main()

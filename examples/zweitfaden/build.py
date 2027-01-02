"""Build the Zweitfaden GLBs, including three LODs and the server's collision manifests."""

import argparse
import sys
from functools import partial
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.finish import Finish
from examples.mode.salon.atlas import atlas
from examples.mode.salon.forms import Display
from examples.restaurant.export import source
from objects.import_asset import import_asset

from materials import GOLD, SLATE, boards
from shell import shell
from identity import blade, board, fascia, signs
from rails import LOOKS, rack
from furniture import counter, door, podium, runner, stack, table
from decor import donations, gallery
from stock import machine, shelf, trunk

RECIPES = {
    "zweitfaden_haus": shell,
    "zweitfaden_schriftzug": fascia,
    "zweitfaden_ausleger": blade,
    "zweitfaden_aufsteller": board,
    "zweitfaden_schilder": signs,
    "zweitfaden_tuer": door,
    "zweitfaden_stoffbilder": gallery,
    "zweitfaden_spenden": donations,
    "zweitfaden_spenden_en": partial(donations, labels=("COATS", "JEANS", "DONATIONS")),
    "zweitfaden_theke": counter,
    "zweitfaden_podest": podium,
    "zweitfaden_tisch": table,
    "zweitfaden_laeufer": runner,
    "zweitfaden_stapel": stack,
    "zweitfaden_sortierregal": shelf,
    "zweitfaden_sortierregal_en": partial(shelf, labels=(
        "SOCKS", "GLOVES", "HATS", "SWEATERS", "SHIRTS", "TROUSERS", "SCARVES", "BLANKETS", "KIDS")),
    "zweitfaden_naehmaschine": machine,
    "zweitfaden_truhe": trunk,
    **{"zweitfaden_" + kind: partial(rack, kind=kind) for kind in LOOKS},
}


def assemble(recipe):
    models = [Display(i) for i in range(3)]
    for model in models:
        recipe(model)
    if recipe == shell:
        return source(models, {boards: Finish(.68, depth=.8), GOLD: Finish(.35, .65), SLATE: Finish(.67)})
    if recipe == fascia:
        return source(models)
    return atlas(models)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Defaults to the entire shop.")
    parser.add_argument("--work", type=Path, default=HERE / ".work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    if unknown := set(args.ids) - RECIPES.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or RECIPES:
        path = args.work / f"{name}.glb"
        path.write_bytes(assemble(RECIPES[name]))
        asset = import_asset(path, name, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}")


if __name__ == "__main__":
    main()

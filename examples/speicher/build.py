"""Rebuild Speicher 7 from local recipes, including the editable LOD and collision nodes."""

import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from examples.speicher.notebook_finish import laptop_sheet
from examples.speicher.optics import rig_sheet
from examples.speicher.timber import absorber_sheet, diffuser_sheet
from objects.import_asset import import_asset

from acoustics import absorber, cloud, diffuser, truss
from desks import laptop, monitor, schedule_pad
from interior import door, rooms
from signs import awards, board, fascia, signs
from stage import case, cove, rug, slate
from warehouse import warehouse

RECIPES = {
    "speicher_haus": warehouse,
    "speicher_absorber": absorber,
    "speicher_diffusor": diffuser,
    "speicher_lichtsegel": cloud,
    "speicher_traverse": truss,
    "speicher_hohlkehle": cove,
    "speicher_klappe": slate,
    "speicher_laptop": laptop,
    "speicher_monitor": monitor,
    "speicher_dispo": schedule_pad,
    "speicher_case": case,
    "speicher_teppich": rug,
    "speicher_schild": fascia,
    "speicher_schilder": signs,
    "speicher_platten": awards,
    "speicher_tagesplan": board,
    "speicher_ausbau": rooms,
    "speicher_tuer": door,
}

SHEETS = {laptop: laptop_sheet, absorber: absorber_sheet, diffuser: diffuser_sheet, truss: rig_sheet}


def assemble(recipe):
    models = [Model(lod) for lod in range(3)]
    for model in models:
        recipe(model)
    sheet = SHEETS.get(recipe)
    return sheet().source(models) if sheet else source(models)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full IDs. Defaults to all Speicher 7 models.")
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
        counts = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:25} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {counts}")


if __name__ == "__main__":
    main()

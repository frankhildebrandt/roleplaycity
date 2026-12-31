"""Generate and import the three levels of each Möwenhof asset."""

import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.moewenhof.deck_finish import deck_sheet
from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from bike import bike
from chart import desk_chart
from curtains import curtains
from fixtures import door, light, reading, wardrobe
from garden import fence, roses, trellis
from identity import directory, fascia, plates, post
from kitchen import kitchen
from living import bookcase, cabinet, sofa, turntable
from shell import shell
from textiles import print_frame, rug

RECIPES = {
    "moewenhof_haus": shell,
    "moewenhof_tuer": door,
    "moewenhof_leuchte": light,
    "moewenhof_stehlampe": reading,
    "moewenhof_schrank": wardrobe,
    "moewenhof_kueche": kitchen,
    "moewenhof_sofa": sofa,
    "moewenhof_regal": bookcase,
    "moewenhof_kommode": cabinet,
    "moewenhof_plattenspieler": turntable,
    "moewenhof_teppich": rug,
    "moewenhof_druck": print_frame,
    "moewenhof_schild": fascia,
    "moewenhof_nummern": plates,
    "moewenhof_aushang": directory,
    "moewenhof_post": post,
    "moewenhof_zaun": fence,
    "moewenhof_rosen": roses,
    "moewenhof_spalier": trellis,
    "moewenhof_fahrrad": bike,
    "moewenhof_gardinen": curtains,
    "moewenhof_seekarte": desk_chart,
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Defaults to the entire courtyard.")
    parser.add_argument("--work", type=Path, default=ROOT / "build-next-moewenhof/work")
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
        path.write_bytes(deck_sheet().source(models) if RECIPES[name] is turntable else source(models))
        asset = import_asset(path, name, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:26} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}")


if __name__ == "__main__":
    main()

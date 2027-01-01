"""Build the Lindwurm pharmacy GLBs, including three LODs and the server's collision manifests."""

import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from PIL import Image

from examples.finish import Finish
from examples.mode.salon.forms import Display
from examples.restaurant.export import source
from objects.import_asset import import_asset

from brand import blade, fascia
from furniture import bench, cabinet, counter, door, drawers, lamp, podium, rug, shelf
from materials import FINISHES, boards, tiles
from shell import shell
from wares import bandages, mortar, salves, scales, set_out, window

RECIPES = {
    "lindwurm_haus": shell,
    "lindwurm_schriftzug": fascia,
    "lindwurm_ausleger": blade,
    "lindwurm_tuer": door,
    "lindwurm_theke": counter,
    "lindwurm_schubladen": drawers,
    "lindwurm_regal": shelf,
    "lindwurm_ziehschrank": cabinet,
    "lindwurm_rezeptur": bench,
    "lindwurm_podest": podium,
    "lindwurm_matte": rug,
    "lindwurm_kugelleuchte": lamp,
    "lindwurm_auslage": window,
    "lindwurm_verband": bandages,
    "lindwurm_salbe": salves,
    "lindwurm_waage": scales,
    "lindwurm_moerser": mortar,
    "lindwurm_flaschen": set_out,
}


def prints(models):
    """The exporter keeps one material per callable, so give every baked picture its own."""
    known = {}

    def paint(key):
        return known.setdefault(id(key), lambda: key) if isinstance(key, Image.Image) else key
    for model in models:
        model.parts = [(paint(key), part) for key, part in model.parts]


def assemble(recipe):
    models = [Display(i) for i in range(3)]
    for model in models:
        recipe(model)
    prints(models)
    return source(models, {**FINISHES, tiles: Finish(.38, depth=.7), boards: Finish(.6, depth=.8)})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Defaults to the entire pharmacy.")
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
        batches = "/".join(str(level["batches"]) for level in asset.levels)
        print(f"{name:26} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}  {batches}")


if __name__ == "__main__":
    main()

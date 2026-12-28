"""Rebuild individual Lindenholm street props or the complete inselgut collection offline."""

import argparse
import sys
from functools import partial
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.mode.salon.atlas import atlas
from examples.mode.salon.forms import Display
from objects.import_asset import import_asset

from examples.inselleben.bikes import bicycle, rack
from examples.inselleben.hedges import hedge
from examples.inselleben.furniture import bench, fence
from examples.inselleben.market import stall
from examples.inselleben.signs import mapboard, wayfinder
from examples.inselleben.post import letterbox
from examples.inselleben.pots import creels
from examples.inselleben.crate import rope_box

RECIPES = {
    "inselgut_rad_mint": partial(bicycle, red=False),
    "inselgut_rad_rot": partial(bicycle, red=True),
    "inselgut_radstaender": rack,
    "inselgut_rosen_rosa": partial(hedge, red=False),
    "inselgut_rosen_rot": partial(hedge, red=True),
    "inselgut_zaun": fence,
    "inselgut_bank": bench,
    "inselgut_bank_weiss": partial(bench, white=True),
    "inselgut_blumenstand": partial(stall, flowers=True),
    "inselgut_marktstand": partial(stall, flowers=False),
    "inselgut_ortsplan": mapboard,
    "inselgut_wegweiser": wayfinder,
    "inselgut_briefkasten": letterbox,
    "inselgut_reusen": creels,
    "inselgut_taukiste": rope_box,
}


def assemble(recipe):
    models = [Display(level) for level in range(3)]
    for model in models:
        recipe(model)
    return atlas(models)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full IDs. Defaults to all street props.")
    parser.add_argument("--work", type=Path, default=ROOT / "build-next-inselgut/work")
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
        print(f"{name:23} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders)} COL  {triangles}")


if __name__ == "__main__":
    main()

"""Rebuild one or more woodland assets with the project's Greenware and GLB tools."""

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.mode.salon.forms import Display
from examples.woodland import (
    apiary, bus, clinic, foliage, glasshouse, honey, kiosk, mill, relics, scenery, theatre,
)
from examples.woodland.coating import coated_atlas
from objects.import_asset import import_asset


def main():
    parts = (mill, bus, kiosk, foliage, apiary, honey, scenery, theatre, clinic, glasshouse, relics)
    recipes = {name: recipe for part in parts for name, recipe in part.models.items()}
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Defaults to all woodland assets.")
    parser.add_argument("--work", type=Path, default=ROOT / "build/woodland/work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    if unknown := set(args.ids) - recipes.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or recipes:
        levels = [Display(i) for i in range(3)]
        for model in levels:
            recipes[name](model)
        path = args.work / f"{name}.glb"
        path.write_bytes(coated_atlas(levels))
        asset = import_asset(path, name, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:25} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}")


if __name__ == "__main__":
    main()

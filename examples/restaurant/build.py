"""Build the restaurant or selected restaurant_* IDs with Greenware 0.1.7."""

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from objects.import_asset import import_asset
from export import source
from finishes import FINISHES
from model import Model
from recipes import RECIPES


def build(name, work, output):
    levels = [Model(lod) for lod in range(3)]
    for level in levels:
        RECIPES[name](level)
    path = work / f"{name}.glb"
    path.write_bytes(source(levels, FINISHES))
    asset = import_asset(path, name, output)
    counts = [level["triangles"] for level in asset.levels]
    print(f"{name:28} {len(asset.model) / 1024:7.1f} KiB   "
          f"{counts[0]:5} / {counts[1]:4} / {counts[2]:3}   {len(asset.colliders):2} COL")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("models", nargs="*", help="one or more full asset IDs")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    parser.add_argument("--work", type=Path, default=ROOT / "build/restaurant/work")
    args = parser.parse_args()
    unknown = set(args.models) - RECIPES.keys()
    if unknown:
        parser.error(f"unknown asset IDs: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.models or RECIPES:
        build(name, args.work, args.output)


if __name__ == "__main__":
    main()

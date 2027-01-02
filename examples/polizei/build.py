"""Rebuild all stations and props, or a selection of complete polizei_ IDs."""

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from objects.import_asset import import_asset
from bake import Bake
from recipes import MODELS


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kcpd", action="store_true", help="Build the English variants for Klint")
    parser.add_argument("models", nargs="*", help="Asset IDs, e.g. polizei_funkgeraet")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    parser.add_argument("--work", type=Path, default=ROOT / "build/polizei/source")
    args = parser.parse_args()
    recipes = {"polizei_" + f.__name__: f for f in MODELS}
    if args.kcpd:
        from kcpd import RECIPES
        recipes = RECIPES
    for name in args.models:
        if name not in recipes:
            parser.error(f"Unknown ID {name}. Available: {', '.join(recipes)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.models or recipes:
        path = args.work / (name + ".glb")
        path.write_bytes(Bake().assemble(recipes[name]))
        asset = import_asset(path, name, args.output)
        counts = " / ".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB   {len(asset.colliders):2} COL   {counts}", flush=True)


if __name__ == "__main__":
    main()

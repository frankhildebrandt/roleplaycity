"""Build the whole shop or selected IDs, with a private Greenware workspace."""

import argparse
import json
import os
import sys
from pathlib import Path

import greenware

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from bake import assemble
from objects.glb import Source
from objects.import_asset import import_asset
from recipes import RECIPES


def build(name, work, output):
    folder = work / name
    greenware.build(str(HERE / "shop.gw.py"), params={"model": list(RECIPES).index(name)}, out=str(folder), pictures=False)
    bundle = folder / "shop"
    metadata = json.loads((bundle / "shop.gw.json").read_bytes())
    sources = [Source((bundle / lod["file"]).read_bytes()) for lod in metadata["levels"]]
    boxes = metadata["gameplay"].get("collision", [])
    source = folder / f"{name}.glb"
    source.write_bytes(assemble(sources, boxes))
    asset = import_asset(source, name, output)
    levels = " / ".join(str(lod["triangles"]) for lod in asset.levels)
    print(f"{name:23} {len(asset.model) / 1024:7.1f} KiB   {levels}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("models", nargs="*")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    parser.add_argument("--work", type=Path, default=ROOT / "build/shop")
    args = parser.parse_args()
    unknown = set(args.models) - RECIPES.keys()
    if unknown:
        parser.error(f"Unknown models: {', '.join(sorted(unknown))}")
    cache = args.work.resolve() / "cache"
    cache.mkdir(parents=True, exist_ok=True)
    os.environ.update(HOME=str(cache), XDG_CACHE_HOME=str(cache))
    for name in args.models or RECIPES:
        build(name, args.work, args.output)


if __name__ == "__main__":
    main()

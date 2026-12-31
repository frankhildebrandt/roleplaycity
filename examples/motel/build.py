"""Build the Strandläufer set or pass individual motel_ IDs on the command line."""

import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from objects.import_asset import convert, import_asset
from model import Model
from recipes import RECIPES


def build(name, work, output, check):
    model = Model()
    RECIPES[name](model)
    data = model.encode()
    if check:
        asset = convert(data)
        folder = output / name
        if (folder / "model.glb").read_bytes() != asset.model:
            raise ValueError(f"{name}: model.glb differs from the recipe")
        if (folder / "manifest.lua").read_text() != asset.manifest():
            raise ValueError(f"{name}: manifest.lua differs from the recipe")
    else:
        work.mkdir(exist_ok=True, parents=True)
        source = work / (name + ".glb")
        source.write_bytes(data)
        asset = import_asset(source, name, output)
    levels = [level["triangles"] for level in asset.levels]
    relief = any(f.depth for f in model.finishes.values())
    assert asset.textures == 1 + bool(model.finishes) + relief and len(asset.colliders) == len(model.boxes)
    assert all(level["batches"] <= 3 for level in asset.levels)
    assert len(levels) == 3 and levels[0] > levels[1] > levels[2] > 0, (name, levels)
    print(f"{name:28} {len(asset.model)/1024:6.1f} KiB   {levels}   COL {len(asset.colliders)}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("models", nargs="*")
    parser.add_argument("--work", type=Path, default=ROOT / "build/motel/source")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    parser.add_argument("--check", action="store_true", help="Compare imported assets without writing files")
    args = parser.parse_args()
    for name in args.models or RECIPES:
        if name not in RECIPES:
            parser.error(f"Unknown ID {name}. Available: {', '.join(RECIPES)}")
        build(name, args.work, args.output, args.check)


if __name__ == "__main__":
    main()

"""Generate and import the sun lounger of South Sands."""

import argparse
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts"), str(ROOT / "examples/eigenheim")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from lounger import lounger


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--work", type=Path, default=ROOT / "build-next-strand/work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    args.work.mkdir(exist_ok=True, parents=True)
    models = [Model(i) for i in range(3)]
    for model in models:
        lounger(model)
    path = args.work / "strand_liege.glb"
    path.write_bytes(source(models))
    asset = import_asset(path, "strand_liege", args.output)
    triangles = "/".join(str(level["triangles"]) for level in asset.levels)
    print(f"strand_liege {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}")


if __name__ == "__main__":
    main()

"""Rebuild one Lindenholm story prop or the five complete locations."""

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.motel.model import Model
from examples.stories import camp, dyehouse, garden, night, panorama, rig, scrap, sorting, trail, wagon, yard
from objects.import_asset import convert, import_asset

RECIPES = {
    **panorama.assets, **trail.assets, **camp.assets, **wagon.assets, **garden.assets,
    **dyehouse.assets, **night.assets, **scrap.assets, **yard.assets, **rig.assets, **sorting.assets,
}


def build(name, destination, work, check):
    model = Model()
    RECIPES[name](model)
    source = model.encode()
    if check:
        asset = convert(source)
        folder = destination / name
        assert asset.model == (folder / "model.glb").read_bytes(), name
        assert asset.manifest() == (folder / "manifest.lua").read_text(), name
    else:
        work.mkdir(parents=True, exist_ok=True)
        path = work / (name + ".glb")
        path.write_bytes(source)
        asset = import_asset(path, name, destination)
    triangles = [level["triangles"] for level in asset.levels]
    assert len(triangles) == 3 and triangles[0] > triangles[1] > triangles[2] > 0, (name, triangles)
    assert asset.textures == 1 and len(asset.colliders) == len(model.boxes)
    assert max(level["batches"] for level in asset.levels) <= 2
    print(f"{name:28} {len(asset.model)/1024:6.1f} KiB  {triangles}  COL {len(asset.colliders)}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("models", nargs="*")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    parser.add_argument("--work", type=Path, default=ROOT / "build/stories/source")
    parser.add_argument("--check", action="store_true", help="Compare the generated files without writing")
    args = parser.parse_args()
    for name in args.models or RECIPES:
        if name not in RECIPES:
            parser.error(f"Unknown model {name}. Available: {', '.join(RECIPES)}")
        build(name, args.output, args.work, args.check)


if __name__ == "__main__":
    main()

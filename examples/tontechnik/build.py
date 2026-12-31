"""Build the standalone recording studio props using the shared Greenware exporter."""

import argparse
import sys
from functools import partial
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from examples.tontechnik.casing import desk_source
from examples.tontechnik.desks import desk
from examples.tontechnik.drums import drums
from examples.tontechnik.guitar import guitar
from examples.tontechnik.keys import keys
from examples.tontechnik.outboard import amplifier, rack
from examples.tontechnik.video import camera, softbox
from examples.tontechnik.voice import microphone
from objects.import_asset import import_asset

RECIPES = {
    "ton_regie": partial(desk, large=True),
    "ton_mix": partial(desk, large=False),
    "ton_mikro": microphone,
    "ton_drums": drums,
    "ton_keys": keys,
    "ton_amp": amplifier,
    "ton_gitarre": guitar,
    "ton_rack": rack,
    "ton_kamera": camera,
    "ton_softbox": softbox,
}


def assemble(recipe):
    models = [Model(lod) for lod in range(3)]
    for model in models:
        recipe(model)
    if recipe in (RECIPES["ton_regie"], RECIPES["ton_mix"]):
        return desk_source(models, large=recipe is RECIPES["ton_regie"])
    return source(models)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full IDs. Defaults to all studio props.")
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
        print(f"{name:16} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders)} COL  {triangles}")


if __name__ == "__main__":
    main()

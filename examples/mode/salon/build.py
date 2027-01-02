"""Build the fashion stores or individual mode_salon_* assets with Greenware 0.1.7."""

import argparse
import sys
from functools import partial
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from objects.import_asset import import_asset

from atlas import atlas
from counter import carrier, reader, till
from english import RECIPES as ENGLISH
from forms import Display
from houses import HOUSES
from outfits import figure
from rails import rack
from shelves import shelf
from surfaces import rug
from tables import table
from tailor import bust
from window import podium


def recipes():
    yield "mode_salon_kartenleser", reader
    yield "mode_salon_havn_bueste", bust
    for shop in HOUSES:
        prefix = f"mode_salon_{shop.key}_"
        yield prefix + "puppe_links", partial(figure, shop=shop, reverse=False)
        yield prefix + "puppe_rechts", partial(figure, shop=shop, reverse=True)
        for name, recipe in (("podest", podium), ("kasse", till), ("tuete", carrier),
                             ("regal", shelf), ("tisch", table), ("teppich", rug)):
            yield prefix + name, partial(recipe, shop=shop)
        for offer in shop.rails:
            yield prefix + "staender_" + offer[0], partial(rack, shop=shop, offer=offer)


ASSETS = dict(recipes()) | ENGLISH


def assemble(recipe):
    levels = [Display(lod) for lod in range(3)]
    for model in levels:
        recipe(model)
    return atlas(levels)


def build(name, work, output):
    work.mkdir(parents=True, exist_ok=True)
    path = work / f"{name}.glb"
    path.write_bytes(assemble(ASSETS[name]))
    asset = import_asset(path, name, output)
    counts = "/".join(str(level["triangles"]) for level in asset.levels)
    print(f"{name:42} {len(asset.model)/1024:6.1f} KiB   {counts:16} {len(asset.colliders)} COL")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full asset IDs. Defaults to all four sales floors.")
    parser.add_argument("--work", type=Path, default=HERE / ".work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    unknown = set(args.ids) - ASSETS.keys()
    if unknown:
        parser.error(f"Unknown assets: {sorted(unknown)}. Available: {', '.join(ASSETS)}")
    for name in args.ids or ASSETS:
        build(name, args.work, args.output)


if __name__ == "__main__":
    main()

"""Rebuild the Lindenholm studios offline with the shared Greenware exporter and object importer."""

import argparse
import sys
from functools import partial
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from chair import chair
from equipment import cabinet, lamp, pen, pigments
from finishes import GARDEN, HARBOUR
from frontage import canopy
from shell import shell
from signs import blade, fascia, gallery


def recipes():
    for design in (HARBOUR, GARDEN):
        for name, recipe in (("haus", shell), ("schild", fascia), ("ausleger", blade), ("motive", gallery),
                             ("stuhl", chair)):
            yield f"tattoo_{name}_{design.key}", partial(recipe, design=design)
    yield "tattoo_markise", canopy
    yield "tattoo_leuchte", lamp
    yield "tattoo_schrank", cabinet
    yield "tattoo_farben", pigments
    yield "tattoo_stift", pen


def assemble(recipe):
    models = [Model(lod) for lod in range(3)]
    for model in models:
        recipe(model)
    return source(models)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full IDs. Defaults to both studios.")
    parser.add_argument("--work", type=Path, default=HERE / ".work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    assets = dict(recipes())
    if unknown := set(args.ids) - assets.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or assets:
        path = args.work / f"{name}.glb"
        path.write_bytes(assemble(assets[name]))
        asset = import_asset(path, name, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}")


if __name__ == "__main__":
    main()

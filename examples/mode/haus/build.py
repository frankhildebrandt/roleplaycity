"""Build the four walk-in clothing stores with Greenware 0.1.7 and the standard GLB importer."""

import argparse
import sys
from functools import partial
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from finishes import DESIGNS
from fittings import bench, hooks, mat, mirror, slider
from lamps import flush, pendant, spot
from prints import frame
from samples import board, draft
from shell import shell
from signs import LABELS, fascia, inscription, plaque


def recipes():
    for design in DESIGNS:
        for prefix, recipe in (("", shell), ("schrift_", fascia), ("licht_", pendant),
                               ("tuer_", slider), ("bild_", frame)):
            yield prefix + design.name, partial(recipe, design=design)
    for key in LABELS:
        yield "schild_" + key, partial(plaque, artwork=partial(inscription, key))
    yield from (("bank", bench), ("spiegel", mirror), ("haken", hooks), ("muster", board),
                ("muster_en", partial(board, artwork=partial(draft, "P A T T E R N   /   0 7"))),
                ("strahler", spot), ("raumlicht", flush), ("matte", mat))


ASSETS = {"mode_haus_" + key: recipe for key, recipe in recipes()}


def assemble(recipe):
    levels = [Model(lod) for lod in range(3)]
    for model in levels:
        recipe(model)
    return source(levels)


def build(name, work, output):
    path = work / f"{name}.glb"
    path.write_bytes(assemble(ASSETS[name]))
    asset = import_asset(path, name, output)
    counts = "/".join(str(level["triangles"]) for level in asset.levels)
    print(f"{name:32} {len(asset.model) / 1024:7.1f} KiB  {len(asset.colliders):2} COL  {counts}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full asset IDs. Defaults to the entire set.")
    parser.add_argument("--work", type=Path, default=HERE / ".work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    unknown = set(args.ids) - ASSETS.keys()
    if unknown:
        parser.error(f"Unknown assets: {sorted(unknown)}. Available: {', '.join(ASSETS)}")
    args.work.mkdir(parents=True, exist_ok=True)
    for name in args.ids or ASSETS:
        build(name, args.work, args.output)


if __name__ == "__main__":
    main()

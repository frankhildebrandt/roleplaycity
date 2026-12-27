"""Rebuild all Baudi outdoor models or a list of full IDs from the project root."""

import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from examples.baudi.hof.gartenbau import erdschild, gartenschild, obstschild, pergola, zaun
from examples.baudi.hof.kastenwagen import kastenwagen
from examples.baudi.hof.parken import parkplatz
from examples.baudi.hof.pflanzen import lavendel, margeriten, petunien, sonnenhut
from examples.baudi.hof.reklame import reklame1, reklame2
from examples.baudi.hof.saatgut import saatgut
from examples.baudi.hof.verkehr import leitplanke, leuchte, poller
from examples.baudi.hof.wagen import transportwagen, wagenbox
from examples.baudi.hof.ware import erde, pflanztisch, toepfe
from examples.baudi.hof.wege import gartenboden, lieferweg
from examples.baudi.hof.wegweiser import anlieferung, ausfahrt, einfahrt
from examples.baudi.hof.zubehoer import blumenampel, giesskanne

RECIPES = (
    reklame1, reklame2, parkplatz, lieferweg, gartenboden,
    einfahrt, ausfahrt, anlieferung, poller, leitplanke, leuchte, wagenbox, transportwagen, kastenwagen,
    zaun, gartenschild, pergola, obstschild, erdschild, pflanztisch,
    sonnenhut, margeriten, lavendel, petunien, erde, toepfe, saatgut, blumenampel, giesskanne,
)
ASSETS = {"baudi_hof_" + recipe.__name__: recipe for recipe in RECIPES}


def assemble(recipe):
    models = [Model(lod) for lod in range(3)]
    for model in models:
        recipe(model)
    return source(models)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*")
    parser.add_argument("--work", type=Path, default=HERE / ".work/quellen")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    unknown = set(args.ids) - ASSETS.keys()
    if unknown:
        parser.error("Unknown assets: " + ", ".join(sorted(unknown)))
    args.work.mkdir(parents=True, exist_ok=True)
    for name in args.ids or ASSETS:
        path = args.work / f"{name}.glb"
        path.write_bytes(assemble(ASSETS[name]))
        asset = import_asset(path, name, args.output)
        counts = " / ".join(str(lod["triangles"]) for lod in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {counts}")


if __name__ == "__main__":
    main()

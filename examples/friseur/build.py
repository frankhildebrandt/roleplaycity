"""Build the complete Küstenschnitt set or selected friseur_* objects offline."""

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from objects.import_asset import import_asset

from ausbau import intarsie, leuchte, schiebetuer
from empfang import couchtisch, empfang, wartebank
from formen import Salon
from haus import haus
from material import FINISHES
from kasse import kasse, terminal, terminbuch
from kollektion import bart, farbe, schnitt
from markise import markise
from platz import konsole, regal, spiegel, wandbord
from schilder import angebot, personalschild, saeule, schriftzug, wandbild, wappen, wcschild
from stuhl import stuhl
from wagen import farbschale, rollwagen, tuecher
from waschen import waschplatz
from werkzeug import foehn, pflege, werkzeug

RECIPES = (
    haus, schriftzug, wappen, markise, saeule, angebot, wandbild, personalschild, wcschild,
    stuhl, waschplatz, spiegel, konsole, regal, foehn, werkzeug, pflege,
    couchtisch, empfang, wartebank, kasse, terminal, intarsie, leuchte, schiebetuer,
    farbschale, rollwagen, tuecher, wandbord, terminbuch, schnitt, farbe, bart,
)
ASSETS = {"friseur_" + recipe.__name__: recipe for recipe in RECIPES}


def assemble(recipe):
    """Keep the original LOD and collision nodes for independent reimports."""
    models = [Salon(i) for i in range(3)]
    for model in models:
        recipe(model)
    return source(models, FINISHES)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Default: the entire salon.")
    parser.add_argument("--work", type=Path, default=ROOT / "build/friseur/quellen")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    unknown = set(args.ids) - ASSETS.keys()
    if unknown:
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or ASSETS:
        path = args.work / f"{name}.glb"
        path.write_bytes(assemble(ASSETS[name]))
        asset = import_asset(path, name, args.output)
        tris = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {tris}")


if __name__ == "__main__":
    main()

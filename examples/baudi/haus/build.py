"""Build Baudi's architecture, loading bays, signage and separate moving leaves."""

import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path[:0] = [str(HERE), str(ROOT), str(ROOT / "scripts"), str(ROOT / "examples/autohaus")]

from objects.import_asset import import_asset

from bauzeichnung import bauzeichnung
from beschlaege import deckenfeld, schiebetuer
from fassade import gartenbild, werkzeug
from fracht import holzpaket, kartons, saecke
from frachtfinish import assemble
from hochregal import hochregal
from hubwagen import hubwagen
from lager import lager
from marke import schriftzug
from markthalle import halle
from nebenraum import nebenraum
from rolltor import rolltor
from technik import loescher, luefter
from tragwerk import binder, dach, lichtband, oberlicht
from verwaltung import lieferschein, monitor, raumplan
from wegweiser import ausgang, buero, eingang, flur, garten, kunden_wc, lagerweg, personal, team_wc

RECIPES = (
    halle, dach, binder, oberlicht, lichtband, schriftzug, werkzeug, gartenbild,
    lager, rolltor, hochregal, kartons, saecke, holzpaket, hubwagen,
    nebenraum, schiebetuer, deckenfeld, kunden_wc, team_wc, buero, flur, garten,
    eingang, ausgang, lagerweg, personal, lieferschein, monitor, raumplan,
    bauzeichnung, loescher, luefter,
)
ASSETS = {"baudi_haus_" + recipe.__name__: recipe for recipe in RECIPES}


def build(asset_id, work, output):
    """Keep the original LOD and collision nodes for independent import checks."""
    work.mkdir(parents=True, exist_ok=True)
    source = work / (asset_id + ".glb")
    source.write_bytes(assemble(ASSETS[asset_id]))
    return import_asset(source, asset_id, output)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full asset IDs. Defaults to the entire set.")
    parser.add_argument("--work", type=Path, default=ROOT / "build/baudi/haus/quellen")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    for name in args.ids:
        if name not in ASSETS:
            parser.error(f"Unknown ID {name}. Available: {', '.join(ASSETS)}")
    for name in args.ids or ASSETS:
        asset = build(name, args.work, args.output)
        counts = " / ".join(str(lod["triangles"]) for lod in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {counts}")


if __name__ == "__main__":
    main()

"""Build the showroom or individual asset IDs from any working directory."""

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from objects.import_asset import import_asset

from anbau import anbau
from auftrag import auftragsmappe
from ausstellung import fahrzeugpodest, felgendisplay, preisaufsteller, prospekt, prospektstaender
from beratung import beratungstisch, sessel, teppich
from english import RECIPES as ENGLISH
from export import assemble
from halle import halle
from inventar import treteimer, uebergabeplan
from muster import lackfaecher, lackwand
from polster import polstermusterbuch
from schilder import fassadenschild, hafenuhr, uebergabeschild, wandbild
from tueren import bueroschild, schiebetuer, wcschild
from uebergabe import ringlicht, schleife, uebergabefeld
from verkauf import schluessel, terminal, verkaufstheke
from vorplatz import kuebel, pflaster, stele, strandhafer
from wagen import kuestenwagen

RECIPES = (
    halle, fassadenschild, hafenuhr, wandbild, ringlicht, stele, pflaster, kuebel, strandhafer,
    kuestenwagen, fahrzeugpodest, preisaufsteller, uebergabefeld, schleife, uebergabeschild,
    felgendisplay, lackwand, lackfaecher, prospektstaender, prospekt, sessel, beratungstisch,
    teppich, verkaufstheke, terminal, schluessel, anbau, schiebetuer, bueroschild, wcschild,
    uebergabeplan, treteimer, polstermusterbuch, auftragsmappe,
)
ASSETS = {"autohaus_" + recipe.__name__: recipe for recipe in RECIPES} | ENGLISH


def build(asset_id, work, output):
    work.mkdir(parents=True, exist_ok=True)
    source = work / (asset_id + ".glb")
    source.write_bytes(assemble(ASSETS[asset_id]))
    return import_asset(source, asset_id, output)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full asset IDs. Defaults to the entire set.")
    parser.add_argument("--work", type=Path, default=ROOT / "build/autohaus/quellen")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    for asset_id in args.ids:
        if asset_id not in ASSETS:
            parser.error(f"Unknown asset {asset_id}. Available: {', '.join(ASSETS)}")
    for asset_id in args.ids or ASSETS:
        asset = build(asset_id, args.work, args.output)
        counts = " / ".join(str(lod["triangles"]) for lod in asset.levels)
        print(f"{asset_id:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {counts}")


if __name__ == "__main__":
    main()

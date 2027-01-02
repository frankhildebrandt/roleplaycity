"""Generate Baudi shop fittings and import their three LODs and collision volumes."""

import argparse
import sys
from functools import partial
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from objects.import_asset import import_asset
from arbeitsschutz import arbeitsschutz
from ausstellung import leitern, mietpark
from beratung import farbmischer, farbtheke, kursregal
from baeckerei import backdach, backkasse, baguettekorb, brottheke, kaffeebar
from brot import brotregal
from duschen import duschen
from eisen import beschlag, schrauben
from elektro import kabel, leuchten
from english import RECIPES as ENGLISH
from export import assemble
from farben import lack, pinsel
from holz import balken, fliesen, platten, rollen
from kaffee import siebtraeger
from kasse import einkauf, kasse, lichtwuerfel
from service import abholung, marktplan, service
from sitzgruppe import bistro, stammtisch, stuhl
from tapeten import tapeten
from terminal import kartenleser, terminal
from rohbau import daemmung, ziegel
from signs import DEPARTMENTS, marker
from treffpunkt import pinnwand
from werkbank import werkbank, zuschnitt
from wasser import bad, rohre
from werkzeug import handwerk, maschinen

PREFIX = "baudi_markt_"
RECIPES = (
    farbmischer, farbtheke, kursregal, werkbank, zuschnitt, mietpark, leitern, pinnwand,
    kasse, terminal, kartenleser, einkauf, marktplan, service, abholung,
    backdach, brottheke, brotregal, backkasse, kaffeebar, siebtraeger, baguettekorb, bistro, stammtisch, stuhl,
    balken, platten, ziegel, daemmung, rollen, fliesen, lack, pinsel,
    maschinen, handwerk, schrauben, beschlag, kabel, leuchten, rohre, bad,
    arbeitsschutz, duschen, tapeten,
)
ASSETS = {PREFIX + recipe.__name__: recipe for recipe in RECIPES}
ASSETS |= {PREFIX + name: recipe for name, recipe in ENGLISH.items()}
for i in range(1, 5):
    ASSETS[f"{PREFIX}kasse_{i}"] = partial(lichtwuerfel, index=i)
for i, (name, *_) in enumerate(DEPARTMENTS):
    ASSETS[PREFIX + "gang_" + name] = partial(marker, index=i)


def build(name, work, output):
    work.mkdir(parents=True, exist_ok=True)
    source = work / (name + ".glb")
    source.write_bytes(assemble(ASSETS[name]))
    return import_asset(source, name, output)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Default: build the complete market.")
    parser.add_argument("--work", type=Path, default=HERE / ".work/quellen")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    for name in args.ids:
        if name not in ASSETS:
            parser.error(f"Unknown object {name}. Available: {', '.join(ASSETS)}")
    for name in args.ids or ASSETS:
        asset = build(name, args.work, args.output)
        counts = " / ".join(str(lod["triangles"]) for lod in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {counts}")


if __name__ == "__main__":
    main()

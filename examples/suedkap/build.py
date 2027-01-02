"""Generate and import the furnishings of the villa garden and its football lounge."""

import argparse
from functools import partial
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.finish import Finish
from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

import colours as c
import prints as p
from banners import fence, giant, hung, pole
from carport import carport, yard
from flowers import basket
from paper import garland, honeycomb, lantern, spiral, streamers
from seating import armchair, bench, brown, cushioned, lounger, rattan, recliner
from tables import barrel, camping, toolbox, tray, wooden
from tech import canvas, cinema, projector, schedule, speaker
from wellness import brazier, sauna, whirlpool

RECIPES = {
    "fanlounge_carport": carport,
    "fanlounge_hofpflaster": yard,
    "fanlounge_riesenflagge": giant,
    "fanlounge_flagge": hung,
    "fanlounge_fahnenstab": pole,
    "fanlounge_gitterzaun": fence,
    "fanlounge_wabenball": honeycomb,
    "fanlounge_girlande": garland,
    "fanlounge_luftschlangen": streamers,
    "fanlounge_spirale": spiral,
    "fanlounge_lampion": lantern,
    "fanlounge_spielplan": schedule,
    "fanlounge_spielplan_en": partial(schedule, artwork=partial(p.fixtures, "FOOTBALL SUMMER 2026 · FIXTURES", "GROUP")),
    "fanlounge_leinwand": canvas,
    "fanlounge_beamer": projector,
    "fanlounge_partybox": speaker,
    "fanlounge_rattansessel": rattan,
    "fanlounge_rattansessel_braun": brown,
    "fanlounge_klappsessel": recliner,
    "fanlounge_polsterstuhl": cushioned,
    "fanlounge_bierbank": bench,
    "fanlounge_gartensessel": armchair,
    "fanlounge_holztisch": wooden,
    "fanlounge_campingtisch": camping,
    "fanlounge_eistee": tray,
    "fanlounge_partyfass": barrel,
    "fanlounge_sortimentskasten": toolbox,
    "fanlounge_blumenampel": basket,
    "suedkap_sonnenliege": lounger,
    "suedkap_whirlpool": whirlpool,
    "suedkap_sauna": sauna,
    "suedkap_feuerschale": brazier,
    "suedkap_kinoleinwand": cinema,
}

FINISHES = {
    p.slats: Finish(.45, 0, 5), p.cladding: Finish(.4, 0, 5), p.brick: Finish(.9, 0, 3), p.teak: Finish(.6, 0, 2),
    p.BLACK_CANE: Finish(.5, 0, 3), p.BROWN_CANE: Finish(.6, 0, 3),
    p.green_tarp: Finish(.45, 0, 1), p.blue_tarp: Finish(.5, 0, 1), p.black_tarp: Finish(.4, 0, 1),
    p.blocks: Finish(.9, 0, 3),
    p.keg: Finish(.35), p.can: Finish(.3, .3),
    c.ALU: Finish(.35, .8), c.CHROME: Finish(.2, .95), c.ZINC: Finish(.5, .75),
    c.ANTHRACITE: Finish(.55), c.CHARCOAL: Finish(.6), c.CORTEN: Finish(.75, .4),
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Defaults to the whole collection.")
    parser.add_argument("--work", type=Path, default=ROOT / "build/models-work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    if unknown := set(args.ids) - RECIPES.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or RECIPES:
        models = [Model(i) for i in range(3)]
        for model in models:
            RECIPES[name](model)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(models, FINISHES))
        asset = import_asset(path, name, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}", flush=True)


if __name__ == "__main__":
    main()

"""Build the Westhafen kit. Use the same Greenware environment as examples/shop."""

import argparse
import sys
from functools import partial
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from objects.import_asset import import_asset

import auction
import paint
import radio
import rescue
import smoke
import wrecks
from dock import Dock, FINISHES

RECIPES = {
    "fishery_halle": auction.hall,
    "fishery_rang": auction.bench,
    "fishery_waage": auction.scales,
    "fishery_fangkiste": auction.catch,
    "fishery_los": auction.board,
    "fishery_wache": rescue.shed,
    "fishery_slip": rescue.ramp,
    "fishery_uebungsboot": rescue.launch,
    "fishery_westen": rescue.jackets,
    "fishery_raeucherhof": smoke.yard,
    "fishery_buecklinge": smoke.rack,
    "fishery_verkauf": smoke.counter,
    "fishery_buchenholz": smoke.wood,
    "fishery_batterie": radio.bunker,
    "fishery_geschuetz": radio.gun_pit,
    "fishery_sendemast": radio.transmitter,
    "fishery_sendelicht": radio.studio_light,
    "fishery_kutter": wrecks.cutter,
    "fishery_spanten": wrecks.ribs,
    "fishery_beiboot": wrecks.capsized,
    "fishery_segeldach": wrecks.shelter,
    "fishery_fassofen": wrecks.heater,
    "fishery_losflut": partial(Dock.board, image=paint.auction, width=5.1, height=1.28),
    "fishery_westgrund": partial(Dock.board, image=paint.watch, width=4.2, height=1.09),
    "fishery_kielrauch": partial(Dock.board, image=paint.smoke, width=4.3, height=1.1),
    "fishery_nullwelle": partial(Dock.board, image=paint.radio, width=2.9, height=.77),
    "fishery_kielbruch": partial(Dock.board, image=paint.camp, width=2.42, height=.65),
    "fishery_wachweg": partial(Dock.waymark, image=paint.watch_path),
    "fishery_batteriepfad": partial(Dock.waymark, image=paint.bunker_path),
    "fishery_wrackgang": partial(Dock.waymark, image=paint.wreck_path),
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Defaults to the entire kit.")
    parser.add_argument("--work", type=Path, default=ROOT / "build/fishery/source")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    if unknown := set(args.ids) - RECIPES.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or RECIPES:
        models = [Dock(i) for i in range(3)]
        for model in models:
            RECIPES[name](model)
            for _, part in model.parts:
                part.positions[:] = part.positions.astype(float).round(5)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(models, FINISHES))
        asset = import_asset(path, name, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:26} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}")


if __name__ == "__main__":
    main()

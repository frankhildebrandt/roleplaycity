"""Build the five southern sites with the shared Greenware exporter and island materials."""

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts"), str(ROOT / "examples/gaengeviertel")]

from examples.finish import Finish
from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset
from surfaces import BRASS, COPPER, IRON, STEEL, ZINC

from finishes import POLISHED, piles, plate_maps, plates, rubbed_oak, straw, wet_brick
from lettering import signs
from stable import barn, stall, fence, jump, hay, saddle, bridles, trough
from grazing import horse
from orchard import press_house, press, bin_of_apples, tun
from nursery import greenhouse, flowers, honesty
from fair import stage, booth, mast, dance, tins, griddle
from sluice import house, pump, gate, walkway, quay, gauge

RECIPES = {
    **signs,
    "stall": barn, "box": stall, "sattel": saddle, "koppel": fence,
    "sprung": jump, "heu": hay, "fuchs": horse, "zaumzeug": bridles, "trog": trough,
    "kelterei": press_house, "presse": press, "lesekiste": bin_of_apples, "fass": tun,
    "glashaus": greenhouse, "hofkasse": honesty, **flowers,
    "buehne": stage, "bude": booth, "festmast": mast, "tanzdiele": dance,
    "dosen": tins, "eisen": griddle,
    "pumpenhaus": house, "pumpe": pump, "sieltor": gate, "steg": walkway,
    "kaimauer": quay, "pegel": gauge,
}
FINISHES = {
    IRON: Finish(.68, .47), STEEL: Finish(.45, .6), ZINC: Finish(.53, .42),
    COPPER: Finish(.42, .62), BRASS: Finish(.39, .58), POLISHED: Finish(.31, .76),
    rubbed_oak: Finish(.57, depth=.8), straw: Finish(.92, depth=.32),
    wet_brick: Finish(.78, depth=1.2), piles: Finish(.69, depth=.64),
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Asset IDs, with or without the marsch_ prefix.")
    parser.add_argument("--work", type=Path, default=ROOT / "build-marsh/work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or RECIPES:
        key = name.removeprefix("marsch_")
        if key not in RECIPES:
            parser.error(f"Unknown object: {name}")
        models = [Model(lod) for lod in range(3)]
        for model in models:
            RECIPES[key](model)
            for _, part in model.parts:
                part.positions[:] = part.positions.astype(float).round(5)
        path = args.work / f"marsch_{key}.glb"
        finishes = FINISHES | {plates: plate_maps()[1]} if key == "sieltor" else FINISHES
        path.write_bytes(source(models, finishes))
        asset = import_asset(path, path.stem, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{path.stem:25} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}")


if __name__ == "__main__":
    main()

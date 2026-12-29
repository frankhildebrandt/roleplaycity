"""Generate the three detail levels, collision nodes and game files for Wattfein."""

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

from counter import counter, cubbies, menu, parcel
from house import rooms, shell, slider
from machines import dryer, washer
from paint import AQUA, CLAY, CORAL, FINISHES, INK, OIL, TEAL
from pressing import iron, rail, shirt, table
from signs import awning, blade, fascia, medallion, plaque
from supplies import chart, jug, terminal
from trolley import load, trolley

RECIPES = {
    "waescherei_haus": shell,
    "waescherei_ausbau": rooms,
    "waescherei_theke": counter,
    "waescherei_kasse": terminal,
    "waescherei_sortierung": chart,
    "waescherei_feinwaschmittel": jug,
    "waescherei_buntwaschmittel": partial(jug, blue=False),
    "waescherei_fachregal": cubbies,
    "waescherei_paket": parcel,
    "waescherei_tafel": menu,
    "waescherei_tuer": slider,
    "waescherei_waschmaschine": washer,
    "waescherei_beladung": partial(washer, opened=True),
    "waescherei_trockner": dryer,
    "waescherei_wagen": trolley,
    "waescherei_ladung": load,
    "waescherei_stange": rail,
    "waescherei_hemd_blau": partial(shirt, colour=AQUA),
    "waescherei_hemd_rot": partial(shirt, colour=CORAL),
    "waescherei_buegeltisch": table,
    "waescherei_buegeleisen": iron,
    "waescherei_schild": fascia,
    "waescherei_markise": awning,
    "waescherei_wappen": medallion,
    "waescherei_ausleger": blade,
    "waescherei_schild_buero": partial(plaque, title="BÜRO", colour=OIL),
    "waescherei_schild_wc": partial(plaque, title="WC", colour=INK),
    "waescherei_schild_waschen": partial(plaque, title="WASCHRAUM", colour=TEAL),
    "waescherei_schild_trocknen": partial(plaque, title="TROCKENRAUM", colour=CLAY),
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full IDs. Defaults to the entire laundry.")
    parser.add_argument("--work", type=Path, default=HERE / ".work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    if unknown := set(args.ids) - RECIPES.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or RECIPES:
        models = [Model(lod) for lod in range(3)]
        for model in models:
            RECIPES[name](model)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(models, FINISHES))
        asset = import_asset(path, name, args.output)
        counts = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {counts}")


if __name__ == "__main__":
    main()

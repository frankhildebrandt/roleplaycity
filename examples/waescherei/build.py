"""Generate the three detail levels, collision nodes and game files for Wattfein."""

import argparse
import sys
from functools import partial
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.finish import Finish
from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from atlas import printed
from bundle import docket, parcel, terry
from carton_print import wrapper
from counter import counter, counter_sign, cubbies, menu
from glazing import dry, wash
from house import rooms, shell, slider
from machines import dryer, washer
from paint import AQUA, CLAY, CORAL, FINISHES, INK, OIL, TEAL
from powder import carton, spill
from pressing import iron, rail, shirt, table
from repair import brushed, plate
from signs import awning, blade, fascia, medallion, plaque
from supplies import chart, jug, terminal
from textiles import pressing_cloth, sock
from tools import beech, brush, hanger
from trolley import load, trolley
from weave import knit, linen

RECIPES = {
    "waescherei_haus": shell,
    "waescherei_ausbau": rooms,
    "waescherei_theke": counter,
    "waescherei_kasse": terminal,
    "waescherei_sortierung": chart,
    "waescherei_feinwaschmittel": jug,
    "waescherei_buntwaschmittel": partial(jug, blue=False),
    "waescherei_waschpulver": carton,
    "waescherei_pulverspur": spill,
    "waescherei_fleckbuerste": brush,
    "waescherei_kantenblech": plate,
    "waescherei_fachregal": cubbies,
    "waescherei_paket": parcel,
    "waescherei_fundsocke": sock,
    "waescherei_tafel": menu,
    "waescherei_tuer": slider,
    "waescherei_waschmaschine": washer,
    "waescherei_beladung": partial(washer, opened=True),
    "waescherei_trockner": dryer,
    "waescherei_waschmaschine_en": partial(washer, program=partial(wash, "COTTON")),
    "waescherei_trockner_en": partial(dryer, program=partial(dry, "EXTRA DRY")),
    "waescherei_wagen": trolley,
    "waescherei_ladung": load,
    "waescherei_stange": rail,
    "waescherei_kleiderbuegel": hanger,
    "waescherei_hemd_blau": partial(shirt, colour=AQUA),
    "waescherei_hemd_rot": partial(shirt, colour=CORAL),
    "waescherei_buegeltisch": table,
    "waescherei_buegeltuch": pressing_cloth,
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


def bake(models):
    """Keep normal maps on the wood and textiles. Flat labels share a batch with the fittings."""
    finishes = {**FINISHES, terry: Finish(.95, depth=.8), linen: Finish(.96, depth=.74),
                knit: Finish(.98, depth=.65)}
    labels = {beech: Finish(.52), brushed: Finish(.42, .69), counter_sign: Finish(.46),
              wrapper: None, docket: None}
    for label, finish in labels.items():
        if any(paint == label for paint, _ in models[0].parts):
            return printed(models, label, finish, finishes)
    return source(models, finishes)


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
        path.write_bytes(bake(models))
        asset = import_asset(path, name, args.output)
        counts = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {counts}")


if __name__ == "__main__":
    main()

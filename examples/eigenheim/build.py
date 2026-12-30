"""Generate and import three-level source GLBs for the two homes on Lindenholm."""

import argparse
from functools import partial
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from bath import shower, tub, vanity
from beds import bed
from cottage import cottage
from deck import court, low_table, sail, stepping_stones
from doors import country_gate, pocket, villa_gate
from dunes import grasses, pine
from greenery import apple, hedge, herb
from hall import console, medallion, oilskin
from island import board, cart
from kitchen import fruit, island, kitchen, kitchen_finishes
from lamps import lantern, opal, pendant, wicker
from materials import finish
from parlour import fireplace, rug, stove
from seating import dining_chair, dining_table, sofa
from storage import desk, dressing, library, wardrobe
from street import column, flowerbed, pickets, postbox
from terrace import terrace_chair
from textiles import drape, pennants
from villa import villa

RECIPES = {
    "eigenheim_deichhaus": cottage,
    "eigenheim_kuestenvilla": villa,
    "eigenheim_haustuer": country_gate,
    "eigenheim_portal": villa_gate,
    "eigenheim_kassette": partial(pocket, villa=False),
    "eigenheim_furniertuer": partial(pocket, villa=True),
    "eigenheim_oelzeug": oilskin,
    "eigenheim_konsole": console,
    "eigenheim_windrose": medallion,
    "eigenheim_gardine": partial(drape, villa=False),
    "eigenheim_store": partial(drape, villa=True),
    "eigenheim_wimpel": pennants,
    "eigenheim_bollerwagen": cart,
    "eigenheim_paddelbrett": board,
    "eigenheim_fruehstueckshof": court,
    "eigenheim_gartenplatten": stepping_stones,
    "eigenheim_sonnensegel": sail,
    "eigenheim_lattentisch": low_table,
    "eigenheim_heidehecke": partial(hedge, rose=False),
    "eigenheim_rosenhecke": partial(hedge, rose=True),
    "eigenheim_apfelbaum": apple,
    "eigenheim_kraeutertopf": herb,
    "eigenheim_gartenzaun": pickets,
    "eigenheim_briefkasten": postbox,
    "eigenheim_paketstele": column,
    "eigenheim_duenenbeet": flowerbed,
    "eigenheim_duenengras": grasses,
    "eigenheim_strandkiefer": pine,
    "eigenheim_deckenlicht": opal,
    "eigenheim_korbleuchte": wicker,
    "eigenheim_pendel": pendant,
    "eigenheim_wegleuchte": lantern,
    "eigenheim_ofen": stove,
    "eigenheim_kaminwand": fireplace,
    "eigenheim_rundteppich": rug,
    "eigenheim_dusche": shower,
    "eigenheim_wanne": tub,
    "eigenheim_waschtisch": vanity,
    "eigenheim_samtsofa": partial(sofa, villa=False),
    "eigenheim_leinensofa": partial(sofa, villa=True),
    "eigenheim_terrassensessel": terrace_chair,
    "eigenheim_flechtstuhl": dining_chair,
    "eigenheim_tafel": dining_table,
    "eigenheim_landkueche": partial(kitchen, villa=False),
    "eigenheim_wandkueche": partial(kitchen, villa=True),
    "eigenheim_kochinsel": island,
    "eigenheim_obstschale": fruit,
    "eigenheim_schrank": wardrobe,
    "eigenheim_ankleide": dressing,
    "eigenheim_schreibtisch": desk,
    "eigenheim_buecherwand": library,
    "eigenheim_sprossenbett": partial(bed, kind="spindle"),
    "eigenheim_kojenbett": partial(bed, kind="cabin"),
    "eigenheim_polsterbett": partial(bed, kind="suite"),
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Defaults to both houses and all fittings.")
    parser.add_argument("--work", type=Path, default=ROOT / "build-next-eigenheim/work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    if unknown := set(args.ids) - RECIPES.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or RECIPES:
        models = [Model(i) for i in range(3)]
        for model in models:
            RECIPES[name](model)
        fitted = name in ("eigenheim_wandkueche", "eigenheim_landkueche", "eigenheim_kochinsel")
        finishes = kitchen_finishes() if fitted else {}
        finish(name, models, finishes)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(models, finishes))
        asset = import_asset(path, name, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}")


if __name__ == "__main__":
    main()

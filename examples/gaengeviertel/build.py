"""Build, then import, the three static detail levels for the Gängeviertel."""

import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from backlot import giebel, kontor, remise
from benches import rolls, tools
from bicycle import bicycle
from courtyard import rack, tree
from furniture import door, galley, press, reel
from garden import bush, fence, postbox
from houses import blechwerk, seilerei, wohnhaus
from lines import festoon, laundry
from paper import cards, chart, notices
from plates import labels
from signs import bracket, directions, quarters, ropewalk, tinsmith
from street import passage, paving, stack
from textiles import curtains, knots
from tool_atlas import finishes

RECIPES = {
    "ganghof_seilerei": seilerei,
    "ganghof_blechwerk": blechwerk,
    "ganghof_wohnhaus": wohnhaus,
    "ganghof_kontor": kontor,
    "ganghof_giebel": giebel,
    "ganghof_remise": remise,
    "ganghof_torbogen": passage,
    "ganghof_pflaster": paving,
    "ganghof_schlot": stack,
    "ganghof_knotenbrett": knots,
    "ganghof_vorhang": curtains,
    "ganghof_hofbaum": tree,
    "ganghof_ruder": rack,
    "ganghof_werkbank": tools,
    "ganghof_walzbank": rolls,
    "ganghof_schilder": labels,
    "ganghof_waesche": laundry,
    "ganghof_lichterkette": festoon,
    "ganghof_aushang": notices,
    "ganghof_seekarte": chart,
    "ganghof_skat": cards,
    "ganghof_zaun": fence,
    "ganghof_rosen": bush,
    "ganghof_briefkasten": postbox,
    "ganghof_fahrrad": bicycle,
    "ganghof_tuer": door,
    "ganghof_kochzeile": galley,
    "ganghof_haspel": reel,
    "ganghof_presse": press,
    "ganghof_quartier": quarters,
    "ganghof_seilerschild": ropewalk,
    "ganghof_werkstattschild": tinsmith,
    "ganghof_wegweiser": directions,
    "ganghof_ausleger": bracket,
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full asset IDs. Defaults to the entire quarter.")
    parser.add_argument("--work", type=Path, default=ROOT / "build-next-gaengeviertel/work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    if unknown := set(args.ids) - RECIPES.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or RECIPES:
        models = [Model(i) for i in range(3)]
        for model in models:
            RECIPES[name](model)
            for _, part in model.parts:
                part.positions[:] = part.positions.astype(float).round(5)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(models, finishes() if RECIPES[name] is tools else None))
        asset = import_asset(path, name, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:26} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}")


if __name__ == "__main__":
    main()

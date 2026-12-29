"""Build the Ironhook Field fittings and station prints from the repository root."""

import argparse
import sys
from functools import partial
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from objects.import_asset import import_asset

from examples.finish import Finish
from examples.ironhook import aircraft, livery
from examples.ironhook import armchair, cigarettes, directory, fixtures, floor, gate, guard, prints, seat
from examples.restaurant.export import source
from examples.restaurant.model import Model

RECIPES = {
    "ironhook_twin": aircraft.plane,
    "ironhook_security_leaf": gate.security,
    "ironhook_gate_leaf": gate.leaf,
    "ironhook_gate_frame": gate.portal,
    "ironhook_guard_steel": guard.guard,
    "ironhook_seat_teal": partial(seat.pair, textile=seat.TEAL),
    "ironhook_seat_blue": seat.pair,
    "ironhook_armchair_blue": partial(armchair.chair, textile=armchair.BLUE),
    "ironhook_armchair_chestnut": partial(armchair.chair, textile=armchair.CHESTNUT),
    "ironhook_cigarettes": cigarettes.cabinet,
    "ironhook_terrazzo": floor.inset,
    "ironhook_phone": fixtures.phone,
    "ironhook_news": fixtures.news,
    "ironhook_bin": fixtures.bin,
    "ironhook_directory": partial(fixtures.case, print_image=directory.plan, w=2.7, h=1.8),
    "ironhook_harbor": partial(fixtures.case, print_image=prints.harbor, w=6.6, h=2.2),
    **{"ironhook_" + art.__name__: partial(fixtures.case, print_image=art)
       for art in (prints.signal, prints.pier, prints.sterling)},
}
FINISHES = {**livery.FINISHES, **armchair.FINISHES, **guard.FINISHES, **gate.FINISHES, cigarettes.WINE: Finish(0.42, 0.21),
            seat.TEAL: armchair.FINISHES[armchair.BLUE],
            floor.terrazzo: Finish(0.52, depth=0.36), fixtures.STEEL: Finish(0.35, 0.75), fixtures.BRASS: Finish(0.42, 0.67),
            fixtures.BLUE: Finish(0.46, 0.18), fixtures.BLACK: Finish(0.59, 0.27)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--work", type=Path, default=ROOT / "build/ironhook-assets")
    parser.add_argument("--output", type=Path)
    parser.add_argument("names", nargs="*", help="Only rebuild the listed object IDs")
    args = parser.parse_args()
    unknown = set(args.names).difference(RECIPES)
    if unknown:
        parser.error("Unknown object IDs: " + ", ".join(sorted(unknown)))
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.names or RECIPES:
        levels = [Model(lod) for lod in range(3)]
        for model in levels:
            RECIPES[name](model)
        path = args.work / (name + ".glb")
        path.write_bytes(source(levels, FINISHES))
        asset = import_asset(path, name, args.output or args.work / "objects")
        print(name, [row["triangles"] for row in asset.levels])


if __name__ == "__main__":
    main()

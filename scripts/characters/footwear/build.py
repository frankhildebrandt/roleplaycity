"""Bake one interchangeable pair per cut for the two adult character rigs."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from footwear import Shoe, boots, street, summer
from footwear.catalogue import PACKS, load
from footwear.export import pair
from footwear.feet import feet
from footwear.fit import Fit
from footwear.posture import Posture
from layers_mesh import Model
from source import OUTPUT


def bake(body, height, output, pack=None):
    fit = Fit(Model(body, height))
    library = fit.model.library
    library.document["asset"]["copyright"] = "RoleplayCity, character mesh and rig CC0 MakeHuman"
    if not pack:
        feet(fit, "shoeAnkles")
        feet(fit, "shoeShins", shaft=True)
    catalogues = (load(pack),) if pack else (street, boots, summer)
    for catalogue in catalogues:
        for cut in catalogue.CUTS:
            shoe = Shoe()
            catalogue.build(shoe, cut)
            posture = Posture(fit, shoe)
            pair(posture, cut)
            if shoe.open or pack:
                feet(fit, f"shoeFeet{cut}", posture if shoe.open else None, shaft=shoe.shaft)
    compact(library)
    prefix = f"footwear-{pack}" if pack else "footwear"
    path = output / f"{prefix}-{body}.glb"
    library.save(path)
    print(f"{path}  {len(library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--profiles", type=Path, help="Write the Lua contact table for all pairs instead of GLBs.")
    parser.add_argument("--treads", type=Path, help="Write the Lua table of heel seats for the step sounds instead of GLBs.")
    choice = parser.add_mutually_exclusive_group()
    choice.add_argument("--pack", choices=PACKS)
    choice.add_argument("--extra", dest="pack", action="store_const", const="extra", help="Bake only the separate library for cuts 32–47.")
    args = parser.parse_args()
    if args.profiles:
        from footwear import profiles
        profiles.write(args.profiles)
        sys.exit()
    if args.treads:
        from footwear import treads
        treads.write(args.treads)
        sys.exit()
    args.output.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, args.output, args.pack)
    bake("female", 1.70, args.output, args.pack)

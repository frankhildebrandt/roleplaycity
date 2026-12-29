"""Bake the adult armwear libraries from the shipped skinned layers, without original OBJ files."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from armwear import boxing, evening, faustwerk, gala, openwork, quarter, sport, wash
from armwear.hands import fingerless, glove
from armwear.mesh import Sleeve
from armwear.rig import Arm, Layers
from dresses.pack import compact
from kaizeug import cuffs, hands
from source import OUTPUT


CUTS = (
    sport.pulse, sport.sprint, sport.boxing, sport.bracer,
    openwork.slashes, openwork.diamond, openwork.corset, evening.gothic,
    evening.opera, evening.petal, evening.ruche, evening.bell,
    evening.balloon, sport.harness, openwork.spiral, evening.flounces,
)


PACKS = {
    "armwear": (2, CUTS), "armwear-quarter": (18, quarter.CUTS),
    "armwear-gala": (23, gala.CUTS), "armwear-wash": (32, (wash.gauntlet,)),
    "armwear-faustwerk": (33, (faustwerk.gauntlet, boxing.cuff)),
    "armwear-kaizeug": (35, cuffs.CUTS),
}


def bake(body, output, prefix="armwear"):
    """Keep each collection's hand finishes with its cuffs."""
    first, cuts = PACKS[prefix]
    grain = gala.grain if prefix in ("armwear-gala", "armwear-kaizeug") else None
    model = Layers(body)
    for sign in (-1, 1):
        arm = Arm(model, sign)
        if prefix == "armwear":
            fingerless(arm, glove(arm))
        elif prefix == "armwear-gala":
            gala.hands(arm)
        elif prefix == "armwear-wash":
            wash.hands(arm)
        elif prefix == "armwear-faustwerk":
            faustwerk.hands(arm)
            boxing.mitten(arm)
        elif prefix == "armwear-kaizeug":
            hands.bake(arm)
        for index, pattern in enumerate(cuts, first):
            sleeve = Sleeve(arm)
            pattern(sleeve)
            sleeve.save(f"armwear{index}{arm.side}", grain=grain)
    compact(model.library)
    path = output / f"{prefix}-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(cuts)} cuts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    pack = parser.add_mutually_exclusive_group()
    pack.add_argument("--quarter", dest="pack", action="store_const", const="armwear-quarter",
                      help="Bake only the separate library for cuts 18–22.")
    pack.add_argument("--gala", dest="pack", action="store_const", const="armwear-gala",
                      help="Bake only the formal gloves and cuts 23–31.")
    pack.add_argument("--wash", dest="pack", action="store_const", const="armwear-wash",
                      help="Bake the laundry gloves and cuff 32.")
    pack.add_argument("--faustwerk", dest="pack", action="store_const", const="armwear-faustwerk",
                      help="Bake the deck and boxing gloves, cuts 33–34.")
    pack.add_argument("--kaizeug", dest="pack", action="store_const", const="armwear-kaizeug",
                      help="Bake the six cuffs and their articulated hands, cuts 35–40.")
    parser.set_defaults(pack="armwear")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for gender in ("male", "female"):
        bake(gender, args.output, args.pack)

"""Bake the adult armwear libraries from the shipped skinned layers, without original OBJ files."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from armwear import evening, openwork, quarter, sport
from armwear.hands import fingerless, glove
from armwear.mesh import Sleeve
from armwear.rig import Arm, Layers
from dresses.pack import compact
from source import OUTPUT


CUTS = (
    sport.pulse, sport.sprint, sport.boxing, sport.bracer,
    openwork.slashes, openwork.diamond, openwork.corset, evening.gothic,
    evening.opera, evening.petal, evening.ruche, evening.bell,
    evening.balloon, sport.harness, openwork.spiral, evening.flounces,
)


def bake(body, output, quarter_only=False):
    """Keep the common hand finishes in the original library."""
    first, cuts, prefix = (18, quarter.CUTS, "armwear-quarter") if quarter_only else (2, CUTS, "armwear")
    model = Layers(body)
    for sign in (-1, 1):
        arm = Arm(model, sign)
        if not quarter_only:
            fingerless(arm, glove(arm))
        for index, pattern in enumerate(cuts, first):
            sleeve = Sleeve(arm)
            pattern(sleeve)
            sleeve.save(f"armwear{index}{arm.side}")
    compact(model.library)
    path = output / f"{prefix}-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(cuts)} cuts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--quarter", action="store_true", help="Bake only the separate library for cuts 18–22.")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for gender in ("male", "female"):
        bake(gender, args.output, args.quarter)

"""Bake Klint accessories from the shipped adult rigs and CC0 fitting surfaces.

Run python -B scripts/characters/klint_extras/build.py with NumPy, SciPy and Pillow.
Use --output to compare a clean build with the five distributed GLBs. Headwear
is lofted at runtime in games/linden/character/accessories/klint/millinery.lua.
"""

import argparse
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from armwear.gala import grain
from armwear.mesh import Sleeve
from armwear.rig import Arm, Layers
from belts import build as waist
from dresses.pack import compact
from eyewear.build import emit, pack
from eyewear.temples import temples
from garments import Library
from gltf import Wardrobe
from salon.skull import Skull
from source import OUTPUT


def glasses(output):
    from klint_extras.optics import frames

    joints = Skull.skeleton(Library(OUTPUT / "male.glb"))
    assert list(joints) == list(Skull.skeleton(Library(OUTPUT / "female.glb")))
    rig = Wardrobe(joints)
    rig.document["asset"]["copyright"] = "RoleplayCity, rig CC0 MakeHuman"
    for front in frames():
        front.build()
        temples(front)
        for key, part in (("Frame", front.frame), ("Lens", front.lens)):
            emit(rig, joints, f"eyewear{key}{front.number}", part, front.temple_spread)
    pack(rig)
    rig.save(output / "eyewear-klint.glb")


def sleeves(output):
    from klint_extras.sleeves import CUTS

    for body in ("male", "female"):
        model = Layers(body)
        for sign in (-1, 1):
            arm = Arm(model, sign)
            for index, pattern in enumerate(CUTS, 41):
                sleeve = Sleeve(arm)
                pattern(sleeve)
                sleeve.save(f"armwear{index}{arm.side}", grain=grain)
        compact(model.library)
        model.library.save(output / f"armwear-klint-{body}.glb")


def belts(output):
    """Use the Kaizeug fitter for all six raised waist corrections, isolating its output."""
    from klint_extras.straps import CUTS

    key = "belts-kaizeug"
    original = waist.PACKS[key]
    try:
        waist.PACKS[key] = (33, CUTS)
        with TemporaryDirectory(dir=output) as temp:
            for body in ("male", "female"):
                waist.bake(body, Path(temp), key)
                (Path(temp) / f"{key}-{body}.glb").replace(output / f"belts-klint-{body}.glb")
    finally:
        waist.PACKS[key] = original


if __name__ == "__main__":
    builds = {"eyewear": glasses, "armwear": sleeves, "belts": belts}
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--pack", choices=builds)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for name, bake in builds.items():
        if not args.pack or name == args.pack:
            bake(args.output)

"""Verify the shipped street coverall on both rigs without the modelling inputs or a GPU."""

import argparse
from concurrent.futures import ThreadPoolExecutor

import numpy as np

from costumes_fit import coverall, layouts, poses, read
from revier_fit import cuffs
from tattoo_layers import Part, joined
from torso_fit import build, garments
from underwear_assets import shapes
from wardrobe_assets import ASSETS, Library


PACK = "coveralls-street-"
RIGS = ("male", "female")


def zipped(lib, head, arm):
    """The deep neck joins the bare chest, both sleeves reach the wrist and the ankles stay open."""
    names = ("costume36", "costumeAccent36", "costumeTrim36")
    assert set(lib.meshes) == set(names)
    roles, parts = set(), []
    for name in names:
        part = read(lib, name, roles)
        shapes(lib, name, part)
        parts.append(part)
    assert roles == {0, 2} and joined(parts[2], head) == 85
    cuffs(parts[:2], arm, 1.87)
    points, faces = coverall(parts)
    assert 0.06 < points[faces, 1].min() < 0.15
    poses(lib, points.astype(float), faces)


def check(body, rig, fit):
    base, lib = Library(rig), Library(PACK + rig)
    arm = np.array([-base.bind[base.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
    layouts(lib)
    zipped(lib, Part(base, "skin"), arm)
    if fit:
        with ThreadPoolExecutor(max_workers=2) as pool:
            garments(fit, body, rig, arm[0, 1], pool, (PACK,))
    print(f"PASS street coverall {rig} | open neck, skin join, cuffs, ankles and seated seams")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--torso", action="store_true", help="Compile and run the native fit tests")
    native = build()[0] if parser.parse_args().torso else None
    assert sum((ASSETS / f"{PACK}{rig}.glb").stat().st_size for rig in RIGS) < 2 * 2**20
    for number, name in enumerate(RIGS, start=1):
        check(number, name, native)

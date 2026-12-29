"""Check the shipped Tidenbruch libraries against the original adult rigs and body shapes."""

import argparse
from concurrent.futures import ThreadPoolExecutor

import numpy as np

from baltic_coats_fit import openings, sleeve_radius
from separates_fit import front
from tattoo_layers import Part, joined
from tops_mode_fit import clasp, print_area
from tops_night_fit import coverage
from torso_fit import build, garments
from underwear_assets import border, shapes
from underwear_waist import section
from wardrobe_assets import Library
from dresses.shell import loops


PACKS = ("tops-shift-", "coats-shift-")
SLEEVES = {105: -1, 106: 1.32, 110: 0.82}


def fabric(lib, name):
    """Check the material mask and inverted faces independently of the dye and garment texture."""
    cloth = Part(lib, name)
    assert cloth.texture == "fabrics.png" and np.isfinite(cloth.keys).all() and np.isfinite(cloth.uv).all()
    assert cloth.faces.max() < len(cloth.points) < 65536 and cloth.keys[:, 7:11].min() >= 0
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    assert np.allclose(np.linalg.norm(lib.read(attrs["NORMAL"]).reshape(-1, 3), axis=1), 1)
    role, gradient = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    assert {0, 1, 2} <= set(role) <= {0, 1, 2, 4, 5, 6}
    assert not np.ptp(role[cloth.faces], axis=1).any() and not gradient.any()
    assert (5 in role) == (name in ("top62", "openCoat110"))
    assert (6 in role) == (name == "openCoat109")
    if name.startswith("openCoat"):
        assert 4 in role
    if name.startswith("vest"):
        shapes(lib, name, cloth)
    else:
        cloth.check_shapes()
    return cloth


def width(cloth, shoulder):
    """Measure the finished waist without counting sleeves beside it."""
    x, y, _ = cloth.points.T
    return np.ptp(x[(abs(x) < 0.235) & (abs(shoulder - y - 0.285) < 0.016)])


def straps(cloth, shoulder):
    """Measure both sewn straps above the shoulder pivot, including the binding."""
    x, _, z = section(cloth.points[cloth.faces], shoulder + 0.032).T
    for side in (-1, 1):
        strap = x[(z < -0.040) & (side * x > 0)]
        assert 0.006 < np.ptp(strap) < 0.011, np.ptp(strap)


def shirts(lib, base, rig, shoulder, hip):
    """Check skin seams, shirt coverage and the unprinted area reserved for the player's motif."""
    head = Part(base, "skin")
    bow = clasp(Library("underwear-" + rig).garment("bra4"), shoulder)
    names = set()
    waists = {}
    for family, ids in (("top", range(55, 63)), ("vest", range(8, 11))):
        for cut in ids:
            name, skin = f"{family}{cut}", f"{family}Trim{cut}"
            names.update((name, skin))
            cloth = fabric(lib, name)
            trim = Part(lib, skin)
            assert trim.texture == f"layers-{rig}11.jpg" and joined(head, trim) == 85
            trim.check_atlas()
            trim.check_shapes()
            ends = {a for a, _ in border(cloth, trim)}
            assert len(ends & set(map(tuple, head.keys))) == 82
            _, weld = np.unique(cloth.keys, axis=0, return_inverse=True)
            assert len(list(loops(weld[cloth.faces]))) == (3 if cut == 57 else 4)
            if cut in (10, 62):
                straps(cloth, shoulder)
            if family == "vest":
                assert {"underShirt", "backEase"} <= lib.garment(name)[2].keys()
                continue
            assert (clasp(lib.garment(name), shoulder) + 0.001 < bow).all()
            coverage(lib, cut, shoulder, hip)
            waists[cut] = width(cloth, shoulder)
    assert set(lib.meshes) == names
    assert waists[60] > waists[61] + 0.030 and waists[58] > waists[57] + 0.030
    print_area(lib, rig, 60, lib.garment("top60"))


def jackets(lib, base, arm, hip):
    """Keep the seven fronts open, one vest sleeveless and distinct fitted and loose waists."""
    bones = [i for i, name in enumerate(base.joints) if name.startswith(("upperarm", "lowerarm"))]
    assert set(lib.meshes) == {f"openCoat{i}" for i in range(104, 111)}
    waists, hems = {}, {}
    for i in range(104, 111):
        name = f"openCoat{i}"
        cloth = fabric(lib, name)
        front(name, cloth, hip, arm[0, 1])
        edge = openings(cloth, arm, i, SLEEVES)
        radius = sleeve_radius(cloth, arm, bones)
        assert (radius == 0 if i == 105 else 0.045 < radius < 0.080)
        waists[i] = width(cloth, arm[0, 1])
        hems[i] = hip - edge[:, 1].min()
    assert waists[109] + 0.010 < waists[108] < waists[107] - 0.015
    assert hems[110] < -0.100 and hems[104] > 0.125
    assert len({round(value, 3) for value in hems.values()}) == 7


def check(body, rig, fit):
    """Use the original inverse bind matrices and optionally the game's C++ torso field."""
    base = Library(rig)
    arm = np.array([-base.bind[base.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    hip = -base.bind[base.joints.index("pelvis"), 13]
    tops, coats = (Library(pack + rig) for pack in PACKS)
    for lib in (tops, coats):
        assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
    shirts(tops, base, rig, arm[0, 1], hip)
    jackets(coats, base, arm, hip)
    if fit:
        with ThreadPoolExecutor(max_workers=5) as pool:
            garments(fit, body, rig, arm[0, 1], pool, PACKS)
    print(f"PASS Tidenbruch {rig} | 18 cuts, 63 shapes, skin, sleeves, straps, waists and print panel")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--torso", action="store_true", help="Also compile and run the native fit tests")
    native = build()[0] if parser.parse_args().torso else None
    for number, name in enumerate(("male", "female"), start=1):
        check(number, name, native)

"""Check the shipped Hansekontor cuts against both rigs without any CC0 modelling input."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import re

import numpy as np

from costumes_fit import layouts
from drape_fit import attribute
from revier_fit import cuffs
from tattoo_layers import Part
from top_openings import check_join
from tops_mode_fit import clasp
from tops_night_fit import coverage
from torso_fit import CORNERS, Mesh, build, closing, garments, openings
from underwear_assets import material, shapes
from underwear_waist import outside, section
from wardrobe_assets import ASSETS, Library
from dresses.shell import loops


PACK = "tops-hansekontor-"
TUCKED = {68, 69, 80, 81, 84, 85, 86, 87, 91, 93}


def lengths(slot):
    """Measure cuffs against the numbers the glove fitter actually consumes."""
    path = ASSETS.parents[1] / "games/linden/character/armwear/length.lua"
    table = re.search(rf"local {slot}s = {{(.*?)}}", path.read_text(encoding="utf-8"), re.S)[1]
    return {int(cut): float(length) for cut, length in re.findall(r"\[(\d+)] = ([\d.]+)", table)}


def inner_layers(lib, name):
    """Fit the shoulder and waist simultaneously, including the release under a crop top."""
    part = Part(lib, name)
    points, _, offsets = lib.garment(name)
    tucked = points + offsets["underShirt"] + offsets.get("underPoint", 0)
    for ease in (0, offsets["backEase"]):
        part.points = tucked + ease
        part.check_shapes()


def seams(lib, head, rig, slot, cut, arm, sleeve):
    """Weld moving boundaries, including UV islands at the neck and hands."""
    name, skin = f"{slot}{cut}", f"{slot}Trim{cut}"
    cloth, trim = Part(lib, name), Part(lib, skin)
    material(lib, skin, trim, rig)
    shapes(lib, skin, trim)
    shapes(lib, name, cloth)
    assert cloth.texture == "fabrics.png" and np.isfinite(cloth.keys).all() and np.isfinite(cloth.uv).all()
    assert np.allclose(np.linalg.norm(attribute(lib, name, "NORMAL", 3), axis=1), 1)
    role, across = attribute(lib, name, "TEXCOORD_1", 2).T
    assert {0, 1, 2} <= set(role) <= {0, 1, 2, 4, 5, 6, 9, 10, 12, 13}
    assert not np.ptp(role[cloth.faces], axis=1).any() and not across.any()
    check_join(lib, cloth, trim, head, cut if slot == "top" else None)
    keys, weld = np.unique(cloth.keys, axis=0, return_inverse=True)
    rings = [keys[edge, :3] for edge in loops(weld[cloth.faces])]
    assert len(rings) == 4
    if sleeve:
        cuffs([cloth], arm, sleeve, trim)
    else:
        assert max(abs(p[:, 0]).max() for p in rings) < arm[0, 0] + 0.025
    return tuple(sorted(tuple(np.rint(1000 * p.mean(axis=0))) for p in rings))


def profile(lib, name, hip, target=None, levels=(0.051, 0.075, 0.110, 0.140)):
    """Sample a strip above the pelvis on 180 rays, excluding the moving lower arms."""
    points, faces, morphs = lib.garment(name)
    triangles = (points + morphs.get(target, 0) - [0, hip, -0.026])[faces]
    torso = triangles[abs(triangles[:, :, 0]).max(axis=1) < 0.25]
    return np.array([outside(section(torso, y)) for y in levels])


def covered(lib, cut, hip):
    """Bare skin stays below the shirt tail, whether it is tucked in or let out."""
    for target in (None, "underShirt"):
        cloth, skin = (profile(lib, f"{name}{cut}", hip, target, (0.051,)) for name in ("top", "topTrim"))
        assert np.min(cloth - skin) > 0.001, (cut, target, np.min(cloth - skin))


def waistbands(lib, rig, hip):
    """A shirt must cover every undershirt and fall consistently inside or outside the waistband."""
    waistband = profile(Library("bottoms-kaje-" + rig), "bottom67", hip, "backEase", (0.051,))[0]
    for cut in range(13, 19):
        gap = profile(lib, f"vest{cut}", hip, levels=(0.051,))[0] - waistband
        assert 0.007 < gap.min() and gap.max() < 0.021, (rig, cut, gap.min(), gap.max())
    older = profile(Library("tops-shift-" + rig), "vest9", hip, "underShirt")
    under = np.maximum.reduce([profile(lib, f"vest{i}", hip, "underShirt") for i in range(13, 19)])
    for cut in range(68, 98):
        name = f"top{cut}"
        worn = profile(lib, name, hip)
        assert np.min(worn - under) > 0.002, (rig, name)
        distance = waistband - worn[0] if cut in TUCKED else worn[0] - waistband
        assert distance.min() > 0.004, (rig, name, distance.min())
        assert np.min(profile(lib, name, hip, "underShirt") - older) > 0.004, (rig, name)
        if cut in TUCKED:
            covered(lib, cut, hip)


def check(body, rig, fit):
    """Compare actual seam geometry independently of dyes, material boundaries and trim count."""
    base, lib = Library(rig), Library(PACK + rig)
    assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
    layouts(lib)
    head = Part(base, "skin")
    arm = np.array([-base.bind[base.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    shoulder, hip = arm[0, 1], -base.bind[base.joints.index("pelvis"), 13]
    bow = clasp(Library("underwear-" + rig).garment("bra4"), shoulder)
    depths = openings("tops")
    seen, signatures = set(), set()
    for slot, cuts in (("top", range(68, 98)), ("vest", range(13, 19))):
        sleeves = lengths(slot)
        for cut in cuts:
            sleeve = sleeves.get(cut, 0)
            name = f"{slot}{cut}"
            seen.update((name, f"{slot}Trim{cut}"))
            shape = seams(lib, head, rig, slot, cut, arm, sleeve)
            assert shape not in signatures, (rig, name)
            signatures.add(shape)
            targets = lib.meshes[name]["extras"]["targetNames"]
            if slot == "vest":
                assert {"underShirt", "backEase"} <= set(targets)
                assert ("underPoint" in targets) == bool(sleeve)
                inner_layers(lib, name)
                continue
            assert ("underShirt" in targets) == (cut in TUCKED)
            coverage(lib, cut, shoulder, hip)
            assert (clasp(lib.garment(name), shoulder) + 0.001 < bow).all(), (rig, name)
            depth = closing(Mesh(lib, name, shapes=CORNERS), shoulder)
            assert abs(depth - depths[cut]) < 0.005 if cut in depths else depth <= 0.060
    assert set(lib.meshes) == seen and len(signatures) == 36
    waistbands(lib, rig, hip)
    if fit:
        with ThreadPoolExecutor(max_workers=2) as pool:
            garments(fit, body, rig, shoulder, pool, (PACK,))
    print(f"PASS Hansekontor {rig} | 36 cuts, 63 shapes, cuffs, necklines, waistband and layered fits")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--torso", action="store_true", help="Also run the native fit tests")
    native = build()[0] if parser.parse_args().torso else None
    rigs = ("male", "female")
    assert sum((ASSETS / f"{PACK}{rig}.glb").stat().st_size for rig in rigs) < 45 * 2**20
    for number, name in enumerate(rigs, start=1):
        check(number, name, native)

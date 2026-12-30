"""Measure the shipped Kaimasche garments on both rigs, without modelling inputs or a window."""

import argparse
from concurrent.futures import ThreadPoolExecutor

import numpy as np

from baltic_coats_fit import openings, sleeve_radius
from costumes_fit import coverall, envelope, layouts, poses, read
from drape_fit import attribute, falls, hangs, piped
from separates_fit import front
from tattoo_layers import Part, joined
from tops_night_fit import coverage
from torso_fit import CORNERS, Mesh, build, closing, garments
from trade_fit import covered, fabric
from underwear_assets import border, shapes
from underwear_waist import outside, section
from wardrobe_assets import ASSETS, Library


PACKS = ("tops-revier-", "coats-revier-", "coveralls-revier-", "dresses-revier-")
RIGS = ("male", "female")


def cuffs(parts, arm, length, trim=None):
    """Measure the glove cut at its skin anchor, or a free sleeve where its 8 mm return ends inside."""
    ends = border(*parts)
    if trim is None:
        edge = np.array([a[:3] for a, _ in ends])
    else:
        anchors = {tuple(p[3:]): p[:3] for p in trim.keys}
        edge = np.array([anchors[a[3:]] for a, _ in ends])
    segment = int(length > 1)
    axis = arm[segment + 1] - arm[segment]
    for side in (-1, 1):
        cuff = edge[(side * edge[:, 0] > 0.145) & (edge[:, 1] > arm[0, 1] - 0.350)]
        cuff[:, 0] *= side
        along = segment + (cuff - arm[segment]) @ axis / (axis @ axis)
        assert len(along) >= 12 and abs(along.mean() - length) < 0.012, (length, along)


def shirts(lib, head, rig, arm, hip):
    """Keep the smock outside trousers and both tucked waists below the waistband all around."""
    assert set(lib.meshes) == {f"top{prefix}{i}" for i in (65, 66, 67) for prefix in ("", "Trim")}
    shoulder = arm[0, 1]
    origin = [0, hip, -0.026]
    trousers = Library("bottoms-yard-" + rig)
    for cut, sleeve, lower in ((65, 1.77, "bottom63"), (66, 0.72, "bottom63"), (67, 1.87, "overShorts5")):
        top, trim = covered(lib, head, rig, "top", cut)
        coverage(lib, cut, shoulder, hip)
        cuffs([top], arm, sleeve, trim)
        neck = closing(Mesh(lib, f"top{cut}", shapes=CORNERS), shoulder)
        assert abs(neck - 0.094) < 0.002 if cut == 66 else neck < 0.012
        points, faces, morphs = trousers.garment(lower)
        waistband = outside(section((points + morphs["backEase"] - origin)[faces], 0.051))
        width = outside(section((top.points - origin)[top.faces], 0.051))
        clearance = width - waistband if cut == 65 else waistband - width
        assert clearance.min() > 0.004, (rig, cut, clearance.min())


def jackets(lib, arm, hip):
    """Check all six openings, the uncovered climbing belt and the length of the robe."""
    assert set(lib.meshes) == {f"openCoat{i}" for i in range(114, 120)}
    bones = [i for i, name in enumerate(lib.joints) if name.startswith(("upperarm", "lowerarm"))]
    for i in range(114, 120):
        name = f"openCoat{i}"
        cloth = fabric(lib, name)
        front(name, cloth, hip, arm[0, 1])
        edge = openings(cloth, arm, i, {116: 1.32, 117: -1})
        radius = sleeve_radius(cloth, arm, bones)
        assert radius == 0 if i == 117 else 0.044 < radius < 0.092
        if i == 115:
            assert edge[:, 1].min() > hip + 0.07
        if i == 116:
            assert hip - edge[:, 1].min() > 0.30
        if i == 118:
            x, y, z = edge.T
            fronts = [y[(abs(side * x - 0.120) < 0.015) & (z < -0.09)].min() for side in (-1, 1)]
            assert fronts[0] - fronts[1] > 0.025


def apiary(lib, head, arm):
    """The hat is separate. Only the raised collar, suit, trims and wrists belong to the outfit."""
    assert set(lib.meshes) == {"costume25", "costumeAccent25", "costumeTrim25"}
    roles, parts = set(), []
    for name in ("costume25", "costumeAccent25", "costumeTrim25"):
        part = read(lib, name, roles)
        shapes(lib, name, part)
        parts.append(part)
    assert roles == {0, 1, 2, 4} and joined(parts[2], head) == 85
    assert 0.110 < parts[1].points[:, 1].max() - arm[0, 1] < 0.122
    cuffs(parts[:2], arm, 1.82)
    points, faces = coverall(parts)
    assert 0.07 < points[faces, 1].min() < 0.12
    poses(lib, points.astype(float), faces)


def gowns(lib, head, rig, arm):
    """The hems follow the knee and hip pivots and must stay clear of both legs when seated."""
    assert set(lib.meshes) == {f"dress{prefix}{i}" for i in (57, 58) for prefix in ("", "Trim")}
    lower = Library("dresses-" + rig)
    shorts, legs = [Part(lower, name) for name in ("danceShorts", "dressLegs")]
    hip, knee = [-lib.bind[lib.joints.index(j + "_r"), 13] for j in ("thigh", "calf")]
    for cut in (57, 58):
        cloth, trim = covered(lib, head, rig, "dress", cut)
        assert np.allclose(cloth.uv, [-hip, -knee])
        if cut == 57:
            cuffs([cloth], arm, 0.39)
        else:
            piped(lib, cut)
        role = attribute(lib, f"dress{cut}", "TEXCOORD_1", 2)[:, 0]
        hem = cloth.points[role == 7, 1]
        assert hem.max() < knee and (np.ptp(hem) > 0.080) == (cut == 57)
        triangles = cloth.points[cloth.faces]
        hangs(triangles, np.vstack([p.points[p.faces] for p in (shorts, legs)]), hem.max(), hip, (rig, cut))
        falls(triangles, hem.max(), (rig, cut))
        points, faces, _ = envelope((cloth, trim))
        poses(lib, np.vstack((points, shorts.keys)), np.vstack((faces, shorts.faces + len(points))))


def check(body, rig, fit):
    """Verify bind poses before testing the individual cuts and optional native torso deformation."""
    base = Library(rig)
    arm = np.array([-base.bind[base.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    hip = -base.bind[base.joints.index("pelvis"), 13]
    head = Part(base, "skin")
    tops, coats, suit, dresses = [Library(pack + rig) for pack in PACKS]
    for lib in (tops, coats, suit, dresses):
        assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
        layouts(lib)
    shirts(tops, head, rig, arm, hip)
    jackets(coats, arm, hip)
    apiary(suit, head, arm)
    gowns(dresses, head, rig, arm)
    if fit:
        with ThreadPoolExecutor(max_workers=2) as pool:
            garments(fit, body, rig, arm[0, 1], pool, PACKS)
    print(f"PASS Kaimasche {rig} | twelve cuts, 63 shapes, skin joins, cuffs, waist, collars and drape")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--torso", action="store_true", help="Compile and run the native fit tests")
    native = build()[0] if parser.parse_args().torso else None
    assert sum((ASSETS / f"{pack}{rig}.glb").stat().st_size for pack in PACKS for rig in RIGS) < 23 * 2**20
    for number, name in enumerate(RIGS, start=1):
        check(number, name, native)

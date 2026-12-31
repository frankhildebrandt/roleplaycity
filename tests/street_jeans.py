"""Measure the shipped denim and leather, including the openings, exposed pocket bags and separate belts."""

from pathlib import Path
import sys

import numpy as np

from bottoms_fit import fitted, seated
from bottoms_legs import check_fold, hems, lining
from cloth_edges import one_loop
from kaje_motion import flex, motions
from tattoo_layers import Part, at_origin, joined
from underwear_assets import SHAPES, border, shapes
from underwear_waist import closed, outside, section
from wardrobe_assets import Library, morph


CUTS = ("streetShorts", "streetJeans", "streetRipped", "streetLow", "streetMini", "streetHide")
SKIN = ("streetShortsLegs", "streetMiniLegs", "streetRippedLegs")
LAYERS = ("streetShortsPockets", "streetLowBoxers", "streetLowBelt", "streetMiniBelt")


def front(triangles, point):
    """Trace one ray from the front. A missing layer is behind all visible fabric."""
    hit, weights = at_origin(triangles[:, :, :2] - point)
    return (triangles[hit, :, 2] * weights).sum(axis=1).min(initial=1)


def torn(lib, part, hip, scale, travel):
    """Require two distinct openings per leg with real, texture-mapped skin visible through each."""
    edges = border(part, fitted=True)
    cuff = {(a, b) for a, b in edges if a[1] < hip[1] - 680 * scale}
    name = "streetRipped"
    check_fold(name, part.keys, hems(lib, name, part), cuff, travel, None)
    cloth, legs = lib.garment(name), lib.garment(name + "Legs")
    rings = []
    for side in (-1, 1):
        for thigh in (True, False):
            ring = {(a, b) for a, b in edges - cuff if a[0] * side > 0 and (a[1] > hip[1] - 365 * scale) == thigh}
            one_loop(ring)
            points = np.array([a[:3] for a, _ in ring])
            assert np.ptp(points[:, 0]) > 0.075 and np.ptp(points[:, 1]) > 0.130
            rings.append(points[:, :2].mean(axis=0) - hip[:2])
    for build, fitness in SHAPES:
        denim = morph(cloth, hip, build, fitness)[cloth[1]]
        skin = morph(legs, hip, build, fitness)[legs[1]]
        for xy in rings:
            assert front(skin, xy) + 0.025 < front(denim, xy), (name, build, fitness, xy)


def bags(lib, hip, scale):
    """See white cloth in front of skin below each cuff, with both attachment lines hidden."""
    cuts = [lib.garment(n) for n in ("streetShorts", "streetShortsPockets", "streetShortsLegs")]
    for build, fitness in SHAPES:
        denim, pocket, skin = [morph(g, hip, build, fitness)[g[1]] for g in cuts]
        for side in (-1, 1):
            at = [side * 0.134, -172 * scale]
            assert front(pocket, at) < front(skin, at) < front(denim, at)
            top = [side * 0.151, -91 * scale]
            assert front(denim, top) < front(pocket, top) < 1


def waistband(lib, name, hip, trim, jacket):
    """Cover the pelvis with bare skin above the rise and with a seated legacy jacket."""
    names = [name, "streetLowBoxers"] if name == "streetLow" else [name]
    plain = [fitted(lib, item, "backEase") for item in names]
    seat = [seated(lib, n, fitted(lib, n, "underShirt")) for n in names]
    belt = name == "streetLow" and fitted(lib, "streetLowBelt", "backEase")
    for build, fitness in SHAPES:
        def band(item):
            points = morph(item, hip, build, fitness)[item[1]]
            y = points[:, :, 1]
            return points[(y.max(axis=1) > -0.084) & (y.min(axis=1) < 0.105)]

        cloth = np.vstack([band(p) for p in plain])
        clothed = np.vstack([band(jacket), *(band(p) for p in seat)])
        for y in (-0.075, -0.042, -0.008, 0.019):
            assert closed(cloth, y), (name, build, fitness, y)
        for y in (0.025, 0.057, 0.080, 0.098):
            assert closed(clothed, y), (name, build, fitness, y, "seated")
        level = 0.019 if name == "streetMini" else 0.045
        assert (outside(section(cloth, level)) > outside(section(band(trim), level)) + 0.004).all()
        if name == "streetLow":
            gap = outside(section(band(belt), -0.014)) - outside(section(cloth, -0.014))
            assert gap.min() > 0.003


def swing(lib, name, part, hip):
    """Let the wide legs swing below the hip. Leather clings to the leg and stays put."""
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    if name == "streetHide":
        assert "_DRAPE" not in attrs
        return None
    travel = lib.read(attrs["_DRAPE"]).reshape(-1, 3)
    assert not travel[part.points[:, 1] > hip[1]].any()
    for side in (-1, 1):
        assert (travel[side * part.points[:, 0] > 0, 1] > 0).sum() > 50
    return travel


def check(body):
    base, layers, lib = map(Library, (body, "layers-" + body, "street-bottoms-" + body))
    hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
    scale = (hip[1] + base.bind[base.joints.index("calf_r"), 13]) / 440
    assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
    assert set(lib.meshes) == set(CUTS + SKIN + LAYERS)
    jacket = seated(base, "upper3", base.garment("upper3"))
    trim = Library("tops-" + body).garment("topTrim5")
    parts = {name: Part(lib, name) for name in lib.meshes}
    for name, part in parts.items():
        shapes(lib, name, part)
        attrs = lib.meshes[name]["primitives"][0]["attributes"]
        assert np.allclose(np.linalg.norm(lib.read(attrs["NORMAL"]).reshape(-1, 3), axis=1), 1)
        if name in SKIN:
            assert part.texture == f"layers-{body}11.jpg"
            part.check_atlas()
            if name != "streetRippedLegs":
                assert all(joined(part, Part(layers, foot)) == 42 for foot in ("feet", "ankles"))
            continue
        assert part.texture == "fabrics.png"
        roles = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2)[:, 0]
        assert not np.ptp(roles[part.faces], axis=1).any()
        if name in LAYERS:
            assert not border(part, fitted=True)
            if name.endswith("Belt"):
                assert (roles == 4).sum() > 500
            if name != "streetShortsPockets":
                assert "_DRAPE" not in attrs
                continue
        travel = swing(lib, name, part, hip)
        if name not in CUTS:
            continue
        assert set(roles) == {0, 1, 2, 4, 6}
        waistband(lib, name, hip, trim, jacket)
        if name == "streetRipped":
            torn(lib, part, hip, scale, travel)
        else:
            lining(lib, name, part, parts.get(name + "Legs"))
    bags(lib, hip, scale)
    assert parts["streetJeans"].points[:, 1].max() > hip[1] + 0.100
    assert parts["streetLowBoxers"].points[:, 1].max() - parts["streetLow"].points[:, 1].max() > 0.060
    print(f"PASS {body} | 5 denim cuts, 1 leather cut, 63 shapes, 4 tears, open hems, pockets, layered waist and seat")


def animation(game):
    """Run the same motion samples as the dockside wardrobe for both fits and both rigs."""
    bones, poses = motions(game)
    checks = 0
    for i, body in enumerate(("male", "female"), 1):
        lib = Library("street-bottoms-" + body)
        rows = poses[(poses[:, 0] == i) & (poses[:, 1] == 164), 2:]
        assert len(rows) >= 377
        for name in lib.meshes:
            for fit in (None,) if name in SKIN else ("backEase", "underShirt"):
                flex(lib, name, bones, rows.reshape(len(rows), -1, 3), fit)
                checks += len(rows)
    print(f"PASS street denim | {checks} skinned mesh poses")


if __name__ == "__main__":
    check("male")
    check("female")
    if len(sys.argv) > 1:
        animation(Path(sys.argv[1]).resolve())

"""Verify the shipped streetwear, service shorts and coveralls without the modelling inputs."""

import numpy as np

from bottoms_fit import fitted, material, waist
from bottoms_legs import lining
from bottoms_night_fit import coverage
from costumes_fit import coverall, layouts, poses, read
from footwear_clearance import covered
from stockings_fit import shape
from tattoo_layers import Part, joined, original_corners
from underwear_assets import SHAPES, shapes
from underwear_waist import outside, section
from wardrobe_assets import ASSETS, Library, morph


def width(parts, height):
    """Measure a shin section through all dye panels, clear of the pockets."""
    ring = section(np.vstack([part.points[part.faces] for part in parts]), height)
    return np.ptp(ring[ring[:, 0] > 0, 0])


def clearances(body, lib, hip, cuts):
    """Keep the leggings inside the shorts and the cropped racerback tucked in above the belt."""
    tights = Library("bottoms-" + body)
    racer = Library("tops-" + body).garment("top11")
    hem = 0.091 if body == "male" else 0.084
    for mode in ("backEase", "underShirt"):
        inside = [fitted(tights, f"bottom{i}", mode) for i in (5, 6, 7)]
        outside_cuts = [fitted(lib, f"overShorts{i}", mode) for i in cuts]
        for build, fitness in SHAPES:
            def sample(item, heights=(-0.040, 0, 0.035, 0.055)):
                cloth = morph(item, hip, build, fitness)[item[1]]
                return np.array([outside(section(cloth, h)) for h in heights])

            lining = np.maximum.reduce([sample(item) for item in inside])
            for cut, item in zip(cuts, outside_cuts, strict=True):
                assert (sample(item) - lining).min() > 0.001, (body, mode, cut, build, fitness)
                if mode == "backEase":
                    assert (sample(item, [hem]) - sample(racer, [hem])).min() > 0.001, (body, cut, "racerback")


def separates(body, base, yard):
    """Check all waist transitions and the five different folded overshorts."""
    hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
    trim = Library("tops-" + body).garment("topTrim5")
    layers = Library("layers-" + body)
    feet = [Part(layers, name) for name in ("ankles", "feet")]
    widths, lengths = {}, {}
    service = Library("bottoms-service-" + body)
    assert service.joints == base.joints and np.array_equal(service.bind, base.bind)
    layouts(service)
    assert len(yard.meshes) == 10 and len(service.meshes) == 4
    for i in (*range(61, 65), *range(4, 9)):
        lib = service if i in (7, 8) else yard
        name = f"bottom{i}" if i >= 61 else f"overShorts{i}"
        cloth = Part(lib, name)
        material(lib, name, cloth, body)
        shapes(lib, name, cloth)
        coverage(lib, name, hip, trim)
        assert {"backEase", "underShirt"} <= lib.garment(name)[2].keys()
        if i >= 61:
            lining(lib, name, cloth)
            widths[i] = width([cloth], 0.235)
            continue
        name = f"overShortsLegs{i}"
        legs = Part(lib, name)
        material(lib, name, legs, body)
        legs.check_shapes()
        assert not {"underShirt", "backEase", "underPoint"} & lib.garment(name)[2].keys()
        assert all(joined(legs, foot) == 42 for foot in feet)
        lengths[i] = hip[1] - lining(lib, f"overShorts{i}", cloth, legs)
    assert widths[62] < widths[64] < widths[61] < widths[63] - 0.070
    assert lengths[6] + 0.07 < lengths[4] < lengths[5] - 0.05
    assert lengths[8] + 0.090 < lengths[7] < lengths[5] - 0.030
    clearances(body, yard, hip, (4, 5, 6))
    clearances(body, service, hip, (7, 8))
    waist(body, hip, base, yard, range(61, 65))


def coveralls(body, base, lib):
    """Weld both dyes and the exposed skin with exact weights before flexing the legs."""
    head = Part(base, "skin")
    skin, widths, travel = [], {}, {}
    assert len(lib.meshes) == 12
    for i in range(20, 24):
        parts, roles = [], set()
        for tag in ("", "Accent", "Trim"):
            name = f"costume{tag}{i}"
            part = read(lib, name, roles)
            shapes(lib, name, part)
            parts.append(part)
        assert roles == {0, 1, 2, 4}
        assert parts[2].texture == f"layers-{body}11.jpg" and joined(parts[2], head) == 85
        skin.append(parts[2])
        vertices, faces = coverall(parts)
        assert 0.06 < vertices[faces, 1].min() < 0.14
        poses(lib, vertices.astype(float), faces)
        widths[i] = width(parts[:2], 0.18)
        attrs = lib.meshes[f"costume{i}"]["primitives"][0]["attributes"]
        displacement = lib.read(attrs["_DRAPE"])[:, 1] if "_DRAPE" in attrs else np.zeros(len(parts[0].points))
        assert not displacement[parts[0].points[:, 1] > 0.30].any()
        travel[i] = displacement.max()
    original_corners(skin)
    assert widths[22] < widths[21] < widths[20] < widths[23]
    assert 0 <= travel[22] < travel[21] < travel[20] < travel[23] <= 61


def ankles(body):
    """Keep the original boot, sock and ankle meshes behind each full-length hem."""
    feet = Library("footwear-" + body)
    trousers, suits = Library("bottoms-yard-" + body), Library("coveralls-" + body)
    origin = -feet.bind[feet.joints.index("foot_r"), 12:15].copy()
    origin[1] = 0
    origin[2] += 0.009
    footwear = [feet.garment("shoe" + name) for name in ("Ankles", "AnklesSock", "Shins", "ShinsSock", "13", "18")]
    cuts = {i: [trousers.garment(f"bottom{i}")] for i in range(61, 65)}
    for i in range(20, 24):
        cuts[i] = [suits.garment(f"costume{tag}{i}") for tag in ("", "Accent")]
    for build, fitness in SHAPES:
        def shin(item):
            points = shape(item, build, fitness) + item[2].get("tucked", 0)
            faces = item[1]
            use = (points[faces[:, 0], 0] > 0) & (points[faces, 1].min(axis=1) < 0.215)
            return points[faces[use]] - origin

        inside = np.vstack([shin(part) for part in footwear])
        for i, parts in cuts.items():
            cloth = np.vstack([shin(part) for part in parts])
            heights = np.arange(cloth[:, :, 1].min() + 0.003, 0.199, 0.007)
            covered(cloth, inside, heights, (body, i, build, fitness))


if __name__ == "__main__":
    for body in ("male", "female"):
        base = Library(body)
        for prefix, check in (("bottoms-yard-", separates), ("coveralls-", coveralls)):
            lib = Library(prefix + body)
            assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
            layouts(lib)
            check(body, base, lib)
        ankles(body)
        print(f"PASS {body} | 13 cuts, 63 shapes, skin joins, boots, folded hems, seated poses and silhouettes")
    total = sum((ASSETS / f"{prefix}-{body}.glb").stat().st_size
                for prefix in ("bottoms-yard", "coveralls") for body in ("male", "female"))
    service = sum((ASSETS / f"bottoms-service-{body}.glb").stat().st_size for body in ("male", "female"))
    assert total < 17 * 2**20 and service < 3 * 2**20
    print(f"Six libraries, {(total + service) / 2**20:.2f} MiB")

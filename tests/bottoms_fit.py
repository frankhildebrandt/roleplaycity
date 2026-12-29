"""Verify the shipped trousers, joint weights, UV masks and adjoining layers without a window."""

import numpy as np

from bottoms_legs import fasteners, lining, silhouettes
from tattoo_layers import Part, at_origin, joined
from underwear_assets import SHAPES, border, shapes
from underwear_waist import closed
from wardrobe_assets import ASSETS, Library, morph


CROPPED = {2, 3, 4, 6, 7, 8, 13, 16, 19, 24, 36, 38, 39, 40, 41, 47}


def material(lib, name, part, body):
    """Keep paint, contrast, thread and hardware separate across shared UV corners."""
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    normals = lib.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.allclose(np.linalg.norm(normals, axis=1), 1)
    assert np.isfinite(part.keys).all() and np.isfinite(part.uv).all()
    assert part.faces.max() < len(part.points) < 65536
    role, across = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    assert not across.any()
    if name.startswith(("bottomLegs", "overShortsLegs")):
        assert part.texture == f"layers-{body}11.jpg"
        assert not role.any() and not lib.read(attrs["_DETAIL"]).any()
        part.check_atlas()
        return
    assert part.texture == "fabrics.png" and (np.ptp(part.uv, axis=0) > 0.1).all()
    assert {0, 1, 2} <= set(role) <= {0, 1, 2, 4}
    assert (np.ptp(role[part.faces], axis=1) == 0).all()
    if name.startswith("overShorts"):
        assert 4 in role
        return
    index = int(name.removeprefix("bottom"))
    if index in (47, 49):
        fasteners(part, role, 6 if index == 47 else 32)
    if index in (12, 18, 19, 20) or index >= 25:
        assert (4 in role) == (index != 33), name


def fitted(lib, name, target):
    """Apply one wardrobe fit before varying build and fitness."""
    points, faces, offsets = lib.garment(name)
    return points + offsets[target], faces, offsets


def rear(triangles):
    """Measure the outside of the back seam where even the lowest waistband meets the torso."""
    y = triangles[:, :, 1]
    band = triangles[(y.min(axis=1) < 0.045) & (y.max(axis=1) >= 0.045)]
    depths = []
    for x in (-0.045, 0, 0.045):
        hits, weights = at_origin(band[:, :, :2] - [x, 0.045])
        depths.append((band[hits, :, 2] * weights).sum(axis=1).max())
    return np.array(depths)


def seated(lib, name, item):
    """Flex both thighs by 82 degrees, including the weighted offsets of every body shape."""
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    joints = lib.read(attrs["JOINTS_0"]).reshape(-1, 4)
    weights = lib.read(attrs["WEIGHTS_0"]).reshape(-1, 4)
    angle = np.deg2rad(82)
    c, s = np.cos(angle), np.sin(angle)
    turn = np.array([[c - 1, s], [-s, c - 1]])
    points, faces, offsets = item
    rest, targets = points.copy(), {key: value.copy() for key, value in offsets.items()}
    for side in ("thigh_l", "thigh_r"):
        bone = lib.joints.index(side)
        amount = (weights * (joints == bone)).sum(axis=1, keepdims=True)
        rest[:, 1:] += amount * ((points[:, 1:] + lib.bind[bone, 13:15]) @ turn)
        for key in targets:
            targets[key][:, 1:] += amount * (offsets[key][:, 1:] @ turn)
    return rest, faces, targets


def waist(body, hip, base, lib, indices):
    """Require overlapping closed rings on each side of the two waistband transitions."""
    tops, bras = Library("tops-" + body), Library("underwear-" + body)
    shirts = [base.garment(f"upper{i}") for i in range(1, 10)]
    cuts = [int(suffix) for name in tops.meshes if (suffix := name.removeprefix("topTrim")).isdigit()]
    separates = {i: (tops.garment(f"top{i}"), tops.garment(f"topTrim{i}")) for i in cuts}
    bridge = fitted(bras, "waist", "backEase")
    tucked = [fitted(lib, f"bottom{i}", "underShirt") for i in indices]
    exposed = [fitted(lib, f"bottom{i}", "backEase") for i in indices]
    jacket = seated(base, "upper3", shirts[2])
    belly = seated(bras, "waist", bridge)
    seated_pairs = [(seated(lib, f"bottom{i}", plain), seated(lib, f"bottom{i}", curved))
                    for i, plain, curved in zip(indices, tucked, exposed)]
    for build, fitness in SHAPES:
        def band(item):
            triangles = morph(item, hip, build, fitness)[item[1]]
            y = triangles[:, :, 1]
            return triangles[(y.min(axis=1) < 0.130) & (y.max(axis=1) > -0.030)]

        def seal(name, triangles, levels):
            for level in levels:
                assert closed(triangles, level), (body, name, build, fitness, level)

        for i, garment in enumerate(shirts, 1):
            seal(f"upper{i}", band(garment), (0.100, 0.112, 0.125))
        upper = np.linspace(0.030, 0.125, 9)
        seal("bra", band(bridge), upper)
        for i, pair in separates.items():
            seal(f"top{i}", np.vstack([band(item) for item in pair]), upper)
        back = np.maximum(rear(band(bridge)), rear(band(separates[5][1])))
        for i, plain, curved in zip(indices, tucked, exposed):
            seal(f"tucked{i}", band(plain), np.linspace(-0.027, 0.102, 12))
            fit = band(curved)
            seal(f"exposed{i}", fit, np.linspace(-0.027, 0.033, 6))
            assert (rear(fit) > back + 0.001).all(), (body, i, build, fitness, "back")
        jacket_band, belly_band = band(jacket), band(belly)
        for i, (plain, curved) in zip(indices, seated_pairs):
            seal(f"seat-shirt{i}", np.vstack((jacket_band, band(plain))), (0.025, 0.057, 0.080, 0.098))
            seal(f"seat-bra{i}", np.vstack((belly_band, band(curved))), (0.025, 0.037, 0.055))
    return len(separates)


def check(body, prefix, indices):
    base, layers, lib = map(Library, (body, "layers-" + body, prefix + body))
    assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
    cropped = CROPPED.intersection(indices)
    assert set(lib.meshes) == {f"bottom{i}" for i in indices} | {f"bottomLegs{i}" for i in cropped}
    hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
    feet = [Part(layers, name) for name in ("feet", "ankles")]
    profiles = set()
    for i in indices:
        name = f"bottom{i}"
        cloth = Part(lib, name)
        material(lib, name, cloth, body)
        shapes(lib, name, cloth)
        tuck, back = cloth.fits[:2]
        assert tuck[:, 1].max() > 0.020 and not back[:, :2].any()
        assert 0.005 < back[:, 2].max() <= 0.023001 and back.min() >= 0
        assert not back[cloth.points[:, 1] < hip[1] - 0.03].any()
        profiles.add(tuple(np.round(np.percentile(cloth.points[:, 1], [1, 25, 50, 75, 99]), 3)))
        if i not in CROPPED:
            assert not border(cloth, fitted=True)
            continue
        if i >= 25:
            lining(lib, name, cloth)
        name = f"bottomLegs{i}"
        legs = Part(lib, name)
        material(lib, name, legs, body)
        legs.check_shapes()
        assert legs.points[:, 1].max() < hip[1] - 0.14
        assert not {"underShirt", "backEase", "underPoint"} & lib.garment(name)[2].keys()
        legs.fits = [np.zeros_like(legs.points)] * len(cloth.fits)
        assert len(border(cloth, legs, fitted=True)) == 40
        assert all(joined(legs, foot) == 42 for foot in feet)
    assert len(profiles) == len(indices)
    if 50 in indices:
        silhouettes(body, hip[1], lib)
    tops = waist(body, hip, base, lib, indices)
    print(f"PASS {prefix}{body} | {len(indices)} cuts, 63 shapes, {len(cropped)} ankle pairs, "
          f"9 shirts, {tops} tops, bra waist and seat")


if __name__ == "__main__":
    bodies = ("male", "female")
    for prefix, cuts, budget in (("bottoms-", range(2, 25), 25), ("bottoms-extra-", range(25, 51), 24)):
        assert sum((ASSETS / f"{prefix}{body}.glb").stat().st_size for body in bodies) <= budget * 2**20
        for body in bodies:
            check(body, prefix, cuts)

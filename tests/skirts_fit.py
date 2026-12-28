"""Check the released skirts, their fitted waist and the continuous open hems offline."""

import numpy as np

from bottoms_fit import fitted, rear, seated
from tattoo_layers import Part
from underwear_assets import SHAPES, border, shapes
from underwear_waist import closed
from wardrobe_assets import ASSETS, Library, morph


CUTS = range(2, 22)


def roles(lib, name):
    """Keep the original fabric panels separate from lace, hardware and turned edges."""
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    normals = lib.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.allclose(np.linalg.norm(normals, axis=1), 1)
    return lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2)[:, 0]


def waistband(body, hip):
    """Compare the cargo band including four body targets, bone influences and back ease."""
    lib = Library("bottoms-" + body)
    part = Part(lib, "bottom14")
    back = lib.garment("bottom14")[2]["backEase"]
    band = (roles(lib, "bottom14") == 1) & (part.points[:, 1] > hip[1])
    keys = np.column_stack((part.keys, back))[band]
    assert len(keys) > 120
    return set(map(tuple, keys))


def edge(lib, part, index, hip):
    """Keep the hem and waistband open through any vents, including their tips."""
    role = roles(lib, f"skirt{index}")
    fabric = 8 if index == 4 else 0
    assert {fabric, 2, 7} <= set(role) <= {fabric, 1, 2, 3, 4, 7}
    assert (np.ptp(role[part.faces], axis=1) == 0).all()
    assert not (role[part.points[:, 1] > hip[1]] == 4).any()
    rim = np.array(list(border(part, fitted=True)))[:, :, :3]
    assert np.array_equal(rim[:, 0, 1] > hip[1], rim[:, 1, 1] > hip[1])
    hem = rim[rim[:, 0, 1] < hip[1], 0]
    assert len(hem) >= 48 and len(rim) - len(hem) >= 60
    assert hem[:, 1].max() < hip[1] - 0.175 and hem[:, 1].min() > 0.07
    assert np.hypot(hem[:, 0], hem[:, 2]).min() > 0.089
    if index in (10, 13, 18):
        assert np.ptp(hem[:, 1]) > 0.140 and len(hem) > 48
    folded = part.points[part.faces[role[part.faces[:, 0]] == 7]]
    lengths = np.linalg.norm(np.roll(folded, 1, axis=1) - folded, axis=2)
    assert lengths.min(axis=1).max() < 0.009
    assert len(folded) == len(hem) * (6 if index == 16 else 2)
    return tuple(np.round(np.percentile(hem, [0, 50, 100], axis=0).ravel(), 3))


def waist_fits(lib, body, hip):
    """Check both fits and the shared opaque shorts when the open hem lifts onto the lap."""
    base, bras, tops = map(Library, (body, "underwear-" + body, "tops-" + body))
    jacket = seated(base, "upper3", base.garment("upper3"))
    bridge = fitted(bras, "waist", "backEase")
    belly = seated(bras, "waist", bridge)
    dresses = Library("dresses-" + body)
    shorts = seated(dresses, "danceShorts", dresses.garment("danceShorts"))
    top = tops.garment("topTrim5")
    tucked = fitted(lib, "skirt2", "underShirt")
    exposed = fitted(lib, "skirt2", "backEase")
    shirt = seated(lib, "skirt2", tucked)
    bra = seated(lib, "skirt2", exposed)
    for build, fitness in SHAPES:
        def band(item):
            points = morph(item, hip, build, fitness)
            triangles = points[item[1]]
            y = triangles[:, :, 1]
            return triangles[(y.min(axis=1) < 0.130) & (y.max(axis=1) > -0.035)]

        inner, outer = band(tucked), band(exposed)
        assert all(closed(inner, h) for h in np.linspace(-0.027, 0.102, 12))
        assert all(closed(outer, h) for h in np.linspace(-0.027, 0.033, 6))
        assert (rear(outer) > np.maximum(rear(band(bridge)), rear(band(top))) + 0.001).all()
        for outfit, levels in (((jacket, shirt, shorts), (0.025, 0.057, 0.080, 0.098)),
                               ((belly, bra, shorts), (0.025, 0.037, 0.055))):
            joint = np.vstack([band(item) for item in outfit])
            assert all(closed(joint, h) for h in levels), (body, build, fitness)


def check(body):
    base, lib = Library(body), Library("skirts-" + body)
    assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
    assert set(lib.meshes) == {f"skirt{i}" for i in CUTS}
    hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
    expected = [lib.bind[18, 13], -lib.bind[19, 13]]
    cargo = waistband(body, hip)
    profiles = set()
    for i in CUTS:
        name = f"skirt{i}"
        part = Part(lib, name)
        assert part.texture == "fabrics.png" and np.isfinite(part.keys).all()
        assert np.allclose(part.uv, expected) and part.faces.max() < len(part.keys) < 65536
        shapes(lib, name, part)
        tuck, back = part.fits
        assert tuck[:, 1].max() > 0.020 and not back[part.points[:, 1] < hip[1] - 0.03].any()
        band = np.column_stack((part.keys, back))[part.points[:, 1] > hip[1]]
        assert cargo <= set(map(tuple, band)), (body, i, "cargo waist")
        profiles.add(edge(lib, part, i, hip))
    assert len(profiles) == len(CUTS)
    waist_fits(lib, body, hip)
    return (ASSETS / f"skirts-{body}.glb").stat().st_size


if __name__ == "__main__":
    size = sum(check(body) for body in ("male", "female"))
    assert size <= 13 * 2**20
    print(f"PASS skirts | 40 open hems, 63 builds per fit, cargo waist, {size / 2**20:.2f} MiB")

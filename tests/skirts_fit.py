"""Check the released skirts, their fitted waist and the continuous open hems offline."""

import numpy as np

from bottoms_fit import fitted, rear, seated
from tattoo_layers import Part
from underwear_assets import SHAPES, border, shapes
from underwear_waist import closed, section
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


def tulip(part, pivot):
    """Prevent a second hip below the seat on either side of the gathered panel."""
    for build, fitness in ((-1, 0), (0, 0), (1, -1), (-1, 1)):
        points = part.points + abs(build) * part.offsets[int(build > 0)]
        points += abs(fitness) * part.offsets[2 + int(fitness > 0)]
        triangles = points[part.faces]
        sides = []
        for drop in (0, 0.10, 0.15, 0.20, 0.25, 0.30, 0.35):
            x = section(triangles, pivot - drop)[:, 0]
            sides.append([-x.min(), x.max()])
        widths = np.array(sides)
        assert (widths.max(axis=0) - widths[0] < 0.065).all(), "Balloon below the waistband"
        assert (np.ptp(widths[2:], axis=0) < 0.020).all(), "Kink in the tulip side seam"


def folds(hem, index):
    """Measure the actual flutes around the unprinted rim, independent of the two rig sizes."""
    counts = {3: 14, 7: 10, 11: 16, 12: 7, 14: 22, 16: 12, 17: 8,
              19: 9, 20: 14, 21: 8, 22: 12, 24: 18, 49: 18, 50: 12}
    if index not in counts:
        return
    plane = hem[:, [0, 2]]
    size = np.ptp(plane, axis=0)
    x, z = ((plane - plane.mean(axis=0)) / size).T
    angle = np.linspace(0, 2 * np.pi, 96, endpoint=False)
    phase = np.arctan2(x, z)
    if index == 21:
        height = hem[np.argsort(phase), 1]
        low = height < height.mean()
        assert np.ptp(height) > 0.21 and np.count_nonzero(low & ~np.roll(low, 1)) == 4
    radii = np.interp(angle, phase, np.hypot(x, z) * size.mean(), period=2 * np.pi)
    depth = 2 * abs(np.fft.rfft(radii)[counts[index]]) / len(angle)
    assert 0.006 < depth < 0.030, (index, "fold depth", depth)


def edge(lib, part, index, hip):
    """Keep the hem and waistband open through any vents, including their tips."""
    role = roles(lib, f"skirt{index}")
    fabric = 8 if index == 4 else 0
    trim = {8} if index == 24 else set()
    assert {fabric, 2, 7} | trim <= set(role) <= {fabric, 1, 2, 3, 4, 7} | trim
    assert (np.ptp(role[part.faces], axis=1) == 0).all()
    assert not (role[part.points[:, 1] > hip[1]] == 4).any()
    rim = np.array(list(border(part, fitted=True)))[:, :, :3]
    assert np.array_equal(rim[:, 0, 1] > hip[1], rim[:, 1, 1] > hip[1])
    hem = rim[rim[:, 0, 1] < hip[1], 0]
    folds(hem, index)
    assert len(hem) >= 48 and len(rim) - len(hem) >= 60
    assert hem[:, 1].max() < hip[1] - 0.175 and hem[:, 1].min() > 0.07
    assert np.hypot(hem[:, 0], hem[:, 2]).min() > 0.089
    if index in (10, 13, 18, 23):
        assert np.ptp(hem[:, 1]) > (0.130 if index == 23 else 0.140) and len(hem) > 48
    folded = part.points[part.faces[role[part.faces[:, 0]] == 7]]
    lengths = np.linalg.norm(np.roll(folded, 1, axis=1) - folded, axis=2)
    assert lengths.min(axis=1).max() < 0.009
    assert len(folded) == len(hem) * (6 if index == 16 else 2)
    return tuple(np.round(np.percentile(hem, [0, 50, 100], axis=0).ravel(), 3))


def waist_fits(lib, body, hip, name):
    """Check both fits and the shared opaque shorts when the open hem lifts onto the lap."""
    base, bras, tops = map(Library, (body, "underwear-" + body, "tops-" + body))
    jacket = seated(base, "upper3", base.garment("upper3"))
    bridge = fitted(bras, "waist", "backEase")
    belly = seated(bras, "waist", bridge)
    dresses = Library("dresses-" + body)
    shorts = seated(dresses, "danceShorts", dresses.garment("danceShorts"))
    top = tops.garment("topTrim5")
    tucked = fitted(lib, name, "underShirt")
    exposed = fitted(lib, name, "backEase")
    shirt = seated(lib, name, tucked)
    bra = seated(lib, name, exposed)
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


def check(body, prefix="skirts", cuts=CUTS):
    base, lib = Library(body), Library(f"{prefix}-{body}")
    assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
    assert set(lib.meshes) == {f"skirt{i}" for i in cuts}
    hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
    expected = [lib.bind[18, 13], lib.bind[19, 13]]
    cargo = waistband(body, hip)
    profiles = set()
    for i in cuts:
        name = f"skirt{i}"
        part = Part(lib, name)
        assert part.texture == "fabrics.png" and np.isfinite(part.keys).all()
        assert np.allclose(part.uv, expected) and part.faces.max() < len(part.keys) < 65536
        shapes(lib, name, part)
        if i == 12:
            tulip(part, -lib.bind[18, 13])
        tuck, back = part.fits[:2]
        assert tuck[:, 1].max() > 0.020 and not back[part.points[:, 1] < hip[1] - 0.03].any()
        band = np.column_stack((part.keys, back))[part.points[:, 1] > hip[1]]
        if i >= 22:
            assert {key[:-1] for key in cargo} <= set(map(tuple, band[:, :-1]))
            assert -0.0051 < band[:, -1].min() < -0.0049
        else:
            assert cargo <= set(map(tuple, band)), (body, i, "cargo waist")
        profiles.add(edge(lib, part, i, hip))
    assert len(profiles) == len(cuts)
    waist_fits(lib, body, hip, f"skirt{cuts[0]}")
    return (ASSETS / f"{prefix}-{body}.glb").stat().st_size


if __name__ == "__main__":
    size = sum(check(body) for body in ("male", "female"))
    assert size <= 13 * 2**20
    service = sum(check(body, "skirts-service", (22, 23)) for body in ("male", "female"))
    assert service <= 2 * 2**20
    print(f"PASS skirts | 44 open hems, 63 builds per fit, cargo waist, {(size + service) / 2**20:.2f} MiB")

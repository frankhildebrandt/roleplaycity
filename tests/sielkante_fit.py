"""Check the Sielkante garment shapes, real seams and layer transitions in the four shipped GLBs."""

from itertools import combinations

import numpy as np

from bottoms_fit import material, waist
from bottoms_legs import lining
from bottoms_night_fit import coverage
from costumes_fit import layouts, poses
from separates_fit import BOTTOM, TOP, combine
from sielkante_legs import ankles, jersey, profile, released
from swimwear_fit import panels
from tattoo_layers import Part, joined
from underwear_assets import SHAPES, border, shapes
from wardrobe_assets import ASSETS, Library
from workwear_fit import clearances


TROUSERS, SHORTS, SWIM = range(71, 97), range(10, 16), range(16, 24)


def distinct(profiles, margin):
    """Reject identical cuts and tiny changes to a trim or fabric print."""
    for a, b in combinations(profiles, 2):
        delta = np.max(np.abs(np.subtract(profiles[a], profiles[b])))
        assert delta > margin, (a, b, delta)


def land(body, base, lib, feet):
    """Test the outer leg from thigh to cuff, the exposed skin below shorts and both waist modes."""
    hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
    scale = (hip[1] + base.bind[base.joints.index("calf_r"), 13]) / 440
    trim = Library("tops-" + body).garment("topTrim5")
    assert set(lib.meshes) == {f"bottom{i}" for i in TROUSERS} | {
        prefix + str(i) for i in SHORTS for prefix in ("overShorts", "overShortsLegs")
    }
    profiles, hems = {}, {}
    for i in (*TROUSERS, *SHORTS):
        name = f"bottom{i}" if i in TROUSERS else f"overShorts{i}"
        cloth = Part(lib, name)
        material(lib, name, cloth, body)
        shapes(lib, name, cloth)
        coverage(lib, name, hip, trim)
        assert {"backEase", "underShirt"} <= lib.garment(name)[2].keys()
        if i in TROUSERS:
            assert not border(cloth, fitted=True)
            attrs = lib.meshes[name]["primitives"][0]["attributes"]
            normals = lib.read(attrs["NORMAL"]).reshape(-1, 3)
            calf = (cloth.points[:, 1] > 0.22) & (cloth.points[:, 1] < 0.41)
            assert np.mean(abs(normals[calf, 1]) < 0.9) > 0.75, (body, name, "shin shading")
            profiles[i] = profile(cloth, hip[1], scale)
            continue
        lining(lib, name, cloth)
        name = f"overShortsLegs{i}"
        legs = Part(lib, name)
        material(lib, name, legs, body)
        legs.check_shapes()
        assert not {"underShirt", "backEase", "underPoint"} & lib.garment(name)[2].keys()
        legs.fits = [np.zeros_like(legs.points)] * len(cloth.fits)
        assert len(border(cloth, legs, fitted=True)) == 40
        assert all(joined(legs, foot) == 42 for foot in feet)
        hems[i] = hip[1] - legs.points[:, 1].max()
    distinct(profiles, 0.008)
    released(body, hip[1], scale, profiles)
    distinct(hems, 0.012)
    assert profiles[72][0] > profiles[71][0] + 0.025
    assert profiles[79][3] > profiles[79][1] + 0.045
    assert profiles[81][3] > profiles[77][3] + 0.125
    assert profiles[84][1] > profiles[84][3] + 0.085
    clearances(body, lib, hip, SHORTS)
    jersey(body, lib, hip, SHORTS)
    waist(body, hip, base, lib, TROUSERS)


def water(body, lib, feet):
    """Keep the original waist seam, check opaque coverage and flex a mixed rashguard outfit."""
    assert set(lib.meshes) == {prefix + str(i + 6) for i in SWIM for prefix in BOTTOM}
    previous = Library("separates-" + body)
    upper = [Part(previous, key + "15") for key in TOP]
    released = border(*(Part(previous, key + "15") for key in BOTTOM))
    shoulder, hip = [-lib.bind[lib.joints.index(name), 13] for name in ("upperarm_r", "pelvis")]
    hems = {}
    for i in SWIM:
        parts = []
        for prefix in BOTTOM:
            name = prefix + str(i + 6)
            part = Part(lib, name)
            shapes(lib, name, part)
            part.check_shapes()
            attrs = lib.meshes[name]["primitives"][0]["attributes"]
            normals = lib.read(attrs["NORMAL"]).reshape(-1, 3)
            assert np.allclose(np.linalg.norm(normals, axis=1), 1)
            roles, across = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
            assert not across.any() and not np.ptp(roles[part.faces], axis=1).any()
            if prefix == "swimBottom":
                assert {0, 1, 2} <= set(roles) <= {0, 1, 2, 4}
            else:
                assert not roles.any()
            if "Trim" in name or "Legs" in name:
                part.check_atlas()
                assert part.texture == f"layers-{body}11.jpg"
            else:
                assert part.texture == "fabrics.png"
            parts.append(part)
        assert all(joined(parts[-1], foot) == 42 for foot in feet)
        assert border(*parts) == released and len(border(*parts, fitted=True)) == 98
        panels(combine(upper[:2]), combine(parts[:2]), shoulder, hip)
        mixed = combine(upper + parts)
        poses(lib, mixed.keys.astype(float), mixed.faces)
        hems[i] = (parts[-1].points[:, 1].max(), parts[0].points[:, 1].min())
    distinct(hems, 0.016)


def check(body):
    base, layers = Library(body), Library("layers-" + body)
    feet = [Part(layers, name) for name in ("ankles", "feet")]
    cloth, swim = (Library(f"{pack}-sielkante-{body}") for pack in ("bottoms", "swimwear"))
    for lib in (cloth, swim):
        assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
        layouts(lib)
    water(body, swim, feet)
    land(body, base, cloth, feet)
    ankles(body, cloth, TROUSERS)
    print(f"PASS {body} | 40 silhouettes, {len(SHAPES)} shapes, folded hems, seated waists, layers and boots")


if __name__ == "__main__":
    for body in ("male", "female"):
        check(body)
    files = list(ASSETS.glob("*-sielkante-*.glb"))
    size = sum(f.stat().st_size for f in files) / 2**20
    assert len(files) == 4 and size < 37
    print(f"Four libraries, {size:.2f} MiB")

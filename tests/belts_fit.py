"""Verify the shipped belt libraries, including seated shapes and contact with the actual trousers."""

from itertools import product

import numpy as np

from bottoms_fit import fitted, seated
from tattoo_layers import Part
from underwear_assets import SHAPES, WAISTS
from underwear_waist import outside, section
from wardrobe_assets import ASSETS, Library, morph


FITS = {"belt": ("lowRise", "highRise", "underShirt"),
        "beltClassic": ("waistJeans", "waistSuit", "waistWork")}
SHAPE_KEYS = {"build-decr", "build-incr", "fitness-decr", "fitness-incr"}


def material(lib, name, part):
    """Keep hardware separate from leather, cloth or cord on every face."""
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    normals = lib.read(attrs["NORMAL"]).reshape(-1, 3)
    roles, secondary = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    assert part.texture == "fabrics.png" and np.isfinite(part.keys).all() and np.isfinite(part.uv).all()
    assert np.allclose(np.linalg.norm(normals, axis=1), 1)
    assert not secondary.any() and (np.ptp(roles[part.faces], axis=1) == 0).all()
    assert 1 in roles and set(roles) & {0, 8} and set(roles) <= {0, 1, 2, 3, 4, 6, 8}
    assert part.faces.max() < len(part.points) < 65536


def straps(part, count):
    """Find each rolled strap by its UV seam and check that all four sides close."""
    seams = np.flatnonzero(part.uv[:, 0] == part.uv[0, 0])
    n = seams[1]
    rows = []
    for start in seams[:4 * count:4]:
        quad = start + np.arange(4 * n).reshape(4, n)
        assert np.all(part.uv[quad[:, 0], 0] == -np.float32(0.44))
        faces = part.faces[(part.faces >= start).all(1) & (part.faces < start + quad.size).all(1)]
        edges = np.c_[faces.ravel(), np.roll(faces, -1, axis=1).ravel()]
        assert len(edges) == 24 * n and len(np.unique(edges, axis=0)) == len(edges)
        assert (np.unique(np.sort(edges, axis=1), axis=0, return_counts=True)[1] == 2).all()
        rows.append(quad[1:3])
    return np.stack(rows)


def shapes(lib, name, part, bands, fits):
    """A seated thigh must not fold the strap or invert a small facet on its clasp."""
    def normals(points):
        a, b, c = points[part.faces].transpose(1, 0, 2)
        return np.cross(b - a, c - a)

    rest = normals(part.points)
    assert np.linalg.norm(rest, axis=1).min() > 1e-10
    garment = lib.garment(name)
    assert garment[2].keys() == SHAPE_KEYS | set(fits) | {"underTop"}
    for posed, (points, faces, offsets) in enumerate((garment, seated(lib, name, garment))):
        for fit, covered in product((None, *fits), (False, True)):
            if fit == "underShirt" and covered:
                continue
            base = points + offsets.get(fit, 0)
            if covered:
                base += offsets["underTop"]
            item = base, faces, offsets
            for shape in SHAPES:
                vertices = morph(item, 0, *shape)
                assert (np.sum(rest * normals(vertices), axis=1) > 0).all(), (name, posed, fit, covered, shape)
                width = vertices[bands[:, 1]] - vertices[bands[:, 0]]
                assert width[:, :, 1].min() > 0 and np.linalg.norm(width, axis=2).min() > 0.008


def clearance(belts, body, origin):
    """Measure the plain 33 mm strap, excluding its keeper and buckle, on 180 rays at mid-height."""
    base, skin, modern = (Library(prefix + body) for prefix in ("", "underwear-", "bottoms-"))
    gaps = []

    def measure(name, fit, level, *panels):
        points, faces, offsets = belts.garment(name)
        columns = straps(Part(belts, name), 1).shape[-1]
        strap = points + offsets.get(fit, 0), faces[faces.max(axis=1) < 4 * columns], offsets
        for shape in SHAPES:
            def triangles(item):
                return morph(item, origin, *shape)[item[1]]

            cloth = np.vstack([triangles(panel) for panel in panels])
            gaps.append(outside(section(triangles(strap), level)) - outside(section(cloth, level)))

    for i, waist in enumerate(WAISTS[:7], 1):
        measure("beltClassic2", waist, 0.015, base.garment(f"trousers{i}"), fitted(skin, waist, "backEase"))
    for i in range(2, 25):
        fit, level = None, 0.033
        if i in (12, 13, 16, 17):
            fit, level = "lowRise", 0.020
        if i in (5, 6, 7, 20, 21, 23, 24):
            fit, level = "highRise", 0.045
        measure("belt2", fit, level, fitted(modern, f"bottom{i}", "backEase"))
    yard = Library("bottoms-yard-" + body)
    for i in range(61, 65):
        measure("belt2", None, 0.033, fitted(yard, f"bottom{i}", "backEase"))
    for i in range(4, 7):
        measure("belt2", "highRise", 0.045, fitted(yard, f"overShorts{i}", "backEase"))
    mm = np.concatenate(gaps) * 1000
    assert 1 < mm.min() and mm.max() < 21 and 4 < np.median(mm) < 9
    return np.percentile(mm, [0, 50, 100])


def check(body):
    base, belts = Library(body), Library("belts-" + body)
    assert belts.joints == base.joints and np.array_equal(belts.bind, base.bind)
    origin = np.array([0, -base.bind[base.joints.index("pelvis"), 13], -0.026])
    assert set(belts.meshes) == {prefix + str(i) for prefix in FITS for i in range(2, 22)}
    designs = []
    for i in range(2, 22):
        profiles = []
        for prefix, fits in FITS.items():
            name = prefix + str(i)
            part = Part(belts, name)
            material(belts, name, part)
            bands = straps(part, 2 if i == 10 else 1)
            shapes(belts, name, part, bands, fits)
            profiles.append((part.faces.tobytes(), part.uv.tobytes()))
        assert profiles[0] == profiles[1]
        designs.append(profiles[0])
    assert len(set(designs)) == 20
    low, middle, high = clearance(belts, body, origin)
    print(f"PASS {body} | 20 belts, 63 shapes, standing and seated, 37 lower garments, "
          f"outer surface min/median/max {low:.1f}/{middle:.1f}/{high:.1f} mm")
    return designs


if __name__ == "__main__":
    size = sum((ASSETS / f"belts-{body}.glb").stat().st_size for body in ("male", "female"))
    assert size < 8 * 2**20, size
    assert check("male") == check("female")
    print(f"PASS belts | {size} bytes")

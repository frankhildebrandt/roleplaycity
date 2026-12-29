"""Verify the shipped belt libraries, including seated shapes and contact with the actual trousers."""

from functools import cache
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
    if name.endswith("28"):
        face = part.points[roles == 6]
        radii = np.linalg.norm(face - face.mean(axis=0), axis=1)
        assert len(face) == 41 and np.isclose(radii, 0.0215, atol=1e-6).sum() == 40
        assert not np.ptp(part.keys[roles == 6, 3:], axis=0).any()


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


def clearance(libraries, body, origin):
    """Measure the original plain strap and each new band on 180 rays, excluding buckles and trim."""
    base, skin, modern = (Library(prefix + body) for prefix in ("", "underwear-", "bottoms-"))
    gaps = []

    def radii(level, *panels):
        samples = []
        for shape in SHAPES:
            cloth = np.vstack([morph(panel, origin, *shape)[panel[1]] for panel in panels])
            samples.append(outside(section(cloth, level)))
        return np.array(samples)

    @cache
    def bands(prefix, fit, level):
        samples = []
        for cut, lib in libraries.items():
            name = prefix + str(cut)
            points, faces, offsets = lib.garment(name)
            columns = straps(Part(lib, name), 1).shape[-1]
            strap = points + offsets.get(fit, 0), faces[faces.max(axis=1) < 4 * columns], offsets
            samples.append(radii(level, strap))
        return np.array(samples)

    for i, waist in enumerate(WAISTS[:7], 1):
        cloth = radii(0.015, base.garment(f"trousers{i}"), fitted(skin, waist, "backEase"))
        gaps.append(bands("beltClassic", waist, 0.015) - cloth)
    for i in range(2, 25):
        fit, level = None, 0.033
        if i in (12, 13, 16, 17):
            fit, level = "lowRise", 0.020
        if i in (5, 6, 7, 20, 21, 23, 24):
            fit, level = "highRise", 0.045
        cloth = radii(level, fitted(modern, f"bottom{i}", "backEase"))
        gaps.append(bands("belt", fit, level) - cloth)
    yard = Library("bottoms-yard-" + body)
    for i in range(61, 65):
        cloth = radii(0.033, fitted(yard, f"bottom{i}", "backEase"))
        gaps.append(bands("belt", None, 0.033) - cloth)
    service = Library("bottoms-service-" + body)
    for i in range(4, 9):
        cloth = radii(0.045, fitted(yard if i <= 6 else service, f"overShorts{i}", "backEase"))
        gaps.append(bands("belt", "highRise", 0.045) - cloth)
    mm = np.concatenate(gaps, axis=1) * 1000
    for band in mm:
        assert 1 < band.min() and band.max() < 21 and 4 < np.median(band) < 9
    return np.percentile(mm, [0, 50, 100])


def designs(base, belts, cuts):
    """Compare the two waistband variants of each cut against the same flat pattern."""
    assert belts.joints == base.joints and np.array_equal(belts.bind, base.bind)
    assert set(belts.meshes) == {prefix + str(i) for prefix in FITS for i in cuts}
    for i in cuts:
        profiles = []
        for prefix, fits in FITS.items():
            name = prefix + str(i)
            part = Part(belts, name)
            material(belts, name, part)
            bands = straps(part, 2 if i in (10, 30) else 1)
            shapes(belts, name, part, bands, fits)
            profiles.append((part.faces.tobytes(), part.uv.tobytes()))
        assert profiles[0] == profiles[1]
        yield profiles[0]


def check(body):
    base, belts = Library(body), Library("belts-" + body)
    origin = np.array([0, -base.bind[base.joints.index("pelvis"), 13], -0.026])
    patterns = list(designs(base, belts, range(2, 22)))
    libraries = {2: belts}
    for pack, cuts in (("quarter", range(22, 27)), ("vintage", range(27, 29)), ("hakenort", range(29, 31))):
        extra = Library(f"belts-{pack}-{body}")
        patterns.extend(designs(base, extra, cuts))
        libraries.update(dict.fromkeys(cuts, extra))
    assert len(set(patterns)) == 29
    low, middle, high = clearance(libraries, body, origin)
    print(f"PASS {body} | 29 belts, 63 shapes, standing and seated, 39 lower garments, "
          f"outer surface min/median/max {low:.1f}/{middle:.1f}/{high:.1f} mm")
    return patterns


if __name__ == "__main__":
    size = sum((ASSETS / f"belts-{body}.glb").stat().st_size for body in ("male", "female"))
    assert size < 8 * 2**20, size
    extra = sum((ASSETS / f"belts-quarter-{body}.glb").stat().st_size for body in ("male", "female"))
    assert extra < 3 * 2**20, extra
    vintage = sum((ASSETS / f"belts-vintage-{body}.glb").stat().st_size for body in ("male", "female"))
    assert vintage < 4 * 2**20, vintage
    hakenort = sum((ASSETS / f"belts-hakenort-{body}.glb").stat().st_size for body in ("male", "female"))
    assert hakenort < 2 * 2**20, hakenort
    assert check("male") == check("female")
    print(f"PASS belts | {size + extra + vintage + hakenort} bytes")

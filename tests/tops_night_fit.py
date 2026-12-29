"""Verify the shipped nightlife cuts on both adult rigs, without modelling inputs."""

import numpy as np

from tattoo_layers import Part, joined
from tops_fit import TROUSERS, material
from tops_mode_fit import clasp, print_area
from tops_relief import cuffs, harness, straps, ties
from underwear_assets import SHAPES, border
from underwear_waist import closed, overlap, section
from wardrobe_assets import ASSETS, Library, morph, seated, section as covered
from dresses.shell import loops


CUTS = range(43, 55)


def coverage(lib, cut, shoulder, hip):
    """Start below the open back on #43 and stop above the high knot on #50."""
    origin = [0, shoulder, -0.036]
    cloth, trim = (lib.garment(f"{prefix}{cut}") for prefix in ("top", "topTrim"))
    chest = (-0.25,) if cut == 43 else (-0.14, -0.16, -0.18)
    if cut != 50:
        chest += (-0.30, -0.39)
    waist = hip - shoulder + np.array([0.002, 0.043, 0.051, 0.125])
    for build, fitness in SHAPES:
        top, skin = (morph(part, origin, build, fitness)[part[1]] for part in (cloth, trim))
        for triangles, levels in ((top, chest), (np.vstack((top, skin)), waist)):
            heights = triangles[:, :, 1]
            low, high = heights.min(axis=1), heights.max(axis=1)
            for h in levels:
                band = triangles[(low <= h) & (high > h)]
                assert closed(band, h), (cut, build, fitness, h)


def fabric(lib, cut, cloth):
    """Check turned openings, continuous cords and material roles on the opaque surface."""
    assert cloth.texture == "fabrics.png" and np.isfinite(cloth.keys).all()
    assert np.isfinite(cloth.uv).all() and (np.ptp(cloth.uv, axis=0) > 0.1).all()
    _, welded = np.unique(cloth.keys, axis=0, return_inverse=True)
    expected = {46: 3, 47: 2, 52: 3, 54: 3}
    assert len(list(loops(welded[cloth.faces]))) == expected.get(cut, 4), cut
    attrs = lib.meshes[f"top{cut}"]["primitives"][0]["attributes"]
    role, lace = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    assert {0, 1, 2} <= set(role) <= set(range(5))
    assert (np.ptp(role[cloth.faces], axis=1) == 0).all()
    assert (4 in role) == (cut in (43, 45, 46, 47, 48, 49, 50, 52, 54))
    assert (3 in role) == (cut in (49, 54))
    assert (lace[role != 3] == 0).all() and ((0 <= lace) & (lace <= 1)).all()
    if 3 in role:
        assert np.ptp(lace[role == 3]) > 0.98
    if cut == 43:
        links = cloth.points[role == 4]
        assert (links[:, 2] > 0).all() and np.ptp(links[:, 1]) > 0.155


def silhouettes(lib, body, shoulder):
    """Measure the bare back, pointed bodice, flared sleeve, print panel and loose waist."""
    x, y, z = lib.garment("topTrim43")[0].T
    spine = (abs(x) < 0.012) & (z > 0.005) & (y > shoulder - 0.28)
    assert 0.229 < shoulder - y[spine].min() < 0.235
    assert lib.garment("top47")[0][:, 1].max() < shoulder - 0.02
    x = lib.garment("top54")[0][:, 0]
    assert x.min() > -0.20 and x.max() > 0.34
    for cut in (43, 53):
        print_area(lib, body, cut, lib.garment(f"top{cut}"))
    width = {}
    for cut in (44, 47, 48, 53):
        points, faces, _ = lib.garment(f"top{cut}")
        waist = section(points[faces], shoulder - 0.295)
        width[cut] = abs(waist[:, 0]).max()
    assert width[44] > max(width[47], width[48]) + 0.020
    assert width[53] > width[44] + 0.010


def blouse(lib, body, base, layers, pelvis):
    """Test the exposed waist against each fly and the long back independently while seated."""
    shirt = lib.garment("top50")
    rear = np.deg2rad(np.arange(-60, 61))
    for build, fitness in SHAPES:
        cloth = seated(lib, "top50", shirt, pelvis, build, fitness)
        low, high = cloth[:, :, 1].min(axis=1), cloth[:, :, 1].max(axis=1)
        for level in np.linspace(0, 0.12, 9):
            row = cloth[(low <= level) & (high > level)]
            assert covered(row, level, rear).all(), (body, build, fitness, level)
    for waist, trouser in TROUSERS.items():
        trim = lib.garment("topTrim50_" + waist)
        pants = (layers if trouser == "shorts" else base).garment(trouser)
        for build, fitness in SHAPES:
            def band(part):
                points = morph(part, pelvis, build, fitness)[part[1]]
                y = points[:, :, 1]
                return points[(y.min(axis=1) < 0.046) & (y.max(axis=1) > 0.018)]

            overlap(band(trim), band(pants), (body, trouser, build, fitness))


def check(body):
    base, lib, layers = Library(body), Library("tops-night-" + body), Library("layers-" + body)
    assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
    pairs = {f"{prefix}{n}" for n in CUTS for prefix in ("top", "topTrim")}
    assert set(lib.meshes) == pairs | {f"topTrim50_{waist}" for waist in TROUSERS}
    head = Part(base, "skin")
    skin = set(map(tuple, head.keys))
    pelvis = -lib.bind[lib.joints.index("pelvis"), 12:15].astype(float)
    shoulder = -lib.bind[lib.joints.index("upperarm_r"), 13]
    bow = clasp(Library("underwear-" + body).garment("bra4"), shoulder)
    silhouettes(lib, body, shoulder)
    blouse(lib, body, base, layers, pelvis)
    for cut in CUTS:
        cloth = Part(lib, f"top{cut}")
        if cut == 46:
            ties(cloth, shoulder)
        elif cut == 48:
            harness(cloth, shoulder)
        elif cut == 50:
            cuffs(cloth, shoulder)
        cloth.check_shapes()
        fabric(lib, cut, cloth)
        assert (clasp(lib.garment(f"top{cut}"), shoulder) + 0.001 < bow).all(), (body, cut)
        coverage(lib, cut, shoulder, pelvis[1])
        for waist in ((None, *TROUSERS) if cut == 50 else (None,)):
            name = f"topTrim{cut}" + (f"_{waist}" if waist else "")
            trim = Part(lib, name)
            if cut == 52:
                straps(cloth, trim, shoulder)
            assert trim.texture == f"layers-{body}11.jpg"
            material(lib, name, trim, cut)
            trim.check_shapes()
            ends = {a for a, _ in border(cloth, trim)}
            assert joined(head, trim) == 85 and len(ends & skin) == 82, name
            assert len(ends - skin) >= 30 and all(abs(a[1] - pelvis[1] + 0.008) < 1e-6 for a in ends - skin)
    print(f"PASS tops-night-{body} | 12 cuts, 63 shapes, 5 waists, seated back, bralette and print area")


if __name__ == "__main__":
    rigs = ("male", "female")
    assert sum((ASSETS / f"tops-night-{rig}.glb").stat().st_size for rig in rigs) <= 14 * 2**20
    for rig in rigs:
        check(rig)

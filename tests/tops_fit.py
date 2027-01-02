"""Verify the shipped tops against the main rig, without the modelling inputs or a window."""

import numpy as np

from tattoo_layers import Part, at_origin
from top_openings import check_join
from tops_mode_fit import fashion
from tops_relief import hanging_trim, ties
from underwear_assets import SHAPES, WAISTS
from underwear_waist import closed, overlap
from wardrobe_assets import ASSETS, Library, morph
from dresses.shell import loops


KLINT = ("business", "evening", "club", "street", "daily", "sport", "work", "retro", "summer", "avantgarde")
LIBRARIES = {"tops": range(2, 26), "tops-mode": range(27, 43), "tops-corsets": range(98, 123)}
LIBRARIES.update({f"tops-klint-{group}": range(first, first + 10)
                  for first, group in zip(range(123, 223, 10), KLINT)})
SHOULDERLESS = {27, 28, 29, 34, 109, 110, 111, 116, 141, 143, 144, 145, 205, 206, 215}
STRAPLESS = {99, 102, 105, 108, 113, 115, 121, 133, 204, 216}
CROPS = {*range(2, 10), 11, 14, 16, 30, 37, 42, *range(113, 118)}
SHAPED = {"build-decr", "build-incr", "fitness-decr", "fitness-incr"}
CURVED = {112, 198}
PRINTED = {*range(7), *range(9, 14)}
TROUSERS = {WAISTS[i - 1]: f"trousers{i}" for i in (1, 2, 3, 7)}
TROUSERS[WAISTS[7]] = "shorts"
LACE = {2, 4, 8, 14, 16, 22, 30, 32, 38, 41, 103, 105, 106, 107, 115, 119, 120}


def material(lib, name, part, cut):
    """Keep cloth coordinates independent of the integer mask and the lace gradient."""
    mesh = lib.meshes[name]
    sleeve = {"backEase"} if cut >= 123 and name.startswith("topTrim") else set()
    bust = {"bustSmall", "bustLarge", "bustFull", "bustLift"} if lib.name.endswith("-female") else set()
    names = set(mesh["extras"]["targetNames"])
    assert SHAPED <= names <= SHAPED | sleeve | bust
    # Skin trims outside the chest omit zero deltas.
    if not name.startswith("topTrim"):
        assert bust <= names, name
    attrs = mesh["primitives"][0]["attributes"]
    normals = lib.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.allclose(np.linalg.norm(normals, axis=1), 1)
    assert np.isfinite(part.keys).all() and np.isfinite(part.uv).all()
    assert part.faces.max() < len(part.points) < 65536
    role, across = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    if name.startswith("topTrim"):
        assert not role.any() and not across.any() and not lib.read(attrs["_DETAIL"]).any()
        part.check_atlas()
        return
    assert (np.ptp(part.uv, axis=0) > 0.1).all()
    assert {0, 1, 2} <= set(role) <= (PRINTED if cut >= 123 else set(range(5)))
    assert (np.ptp(role[part.faces], axis=1) == 0).all()
    assert (across[role != 3] == 0).all() and ((0 <= across) & (across <= 1)).all()
    assert (3 in role) == (cut in LACE)
    if cut in LACE:
        assert np.ptp(across[role == 3]) > 0.98
    if cut in (2, 8):
        arms = [lib.joints.index("upperarm_" + side) for side in ("l", "r")]
        joints = lib.read(attrs["JOINTS_0"])
        assert lib.read(attrs["WEIGHTS_0"])[np.isin(joints, arms)].max(initial=0) < 0.25


def neckline(trim, shoulder):
    """Measure exposed skin below the shoulder joint without counting sleeves or the waist."""
    x, y, z = trim.points.T
    front = (abs(x) < 0.126) & (z < -0.060) & (y > shoulder - 0.280)
    depth = shoulder - y[front].min()
    width = abs(x[front & (y < shoulder - 0.030)]).max()
    return depth, width


def openings(cloth, cut):
    """Count neck, hem and arm openings, including halters and strapless bodices."""
    _, welded = np.unique(cloth.keys, axis=0, return_inverse=True)
    expected = 3 if cut in SHOULDERLESS else 4
    if cut in STRAPLESS:
        expected = 2
    assert len(list(loops(welded[cloth.faces]))) == expected, cut


def coverage(cloth, trim, shoulder, hip, cut):
    """Sample the opaque chest panel alone and the full waist across both sides of the tuck.

    The curved hems of cuts 112 and 198 rise to 381 mm below the shoulder, so their lowest sample sits higher.
    """
    origin = np.array([0, shoulder, -0.036])
    chest = (-0.14, -0.16, -0.18)
    if cut >= 20 and cut not in CROPS:
        chest += (-0.30, -0.37 if cut in CURVED else -0.39)
    waist = hip - shoulder + np.array([0.002, 0.043, 0.051, 0.125])
    for build, fitness in SHAPES:
        def fit(part):
            points = part.points - origin + abs(build) * part.offsets[int(build > 0)]
            points += abs(fitness) * part.offsets[2 + int(fitness > 0)]
            return points[part.faces]

        top = fit(cloth)
        for triangles, levels in ((top, chest), (np.vstack((top, fit(trim))), waist)):
            low, high = triangles[:, :, 1].min(axis=1), triangles[:, :, 1].max(axis=1)
            for level in levels:
                band = triangles[(low <= level) & (high > level)]
                assert closed(band, level), (cut, build, fitness, level)


def pockets(base, tops, hip):
    """Keep the original suit's pocket corners behind the shared waist, even on the slimmest build."""
    probes = [(x, y) for x in (-0.110, -0.087, 0.087, 0.110) for y in (0.054, 0.073, 0.093)]
    waist, suit = tops.garment("topTrim8_waistSuit"), base.garment("trousers3")
    for build, fitness in SHAPES:
        def front(data):
            triangles = morph(data, [0, hip, 0], build, fitness)[data[1]]
            y = triangles[:, :, 1]
            belt = triangles[(y.min(axis=1) < 0.095) & (y.max(axis=1) > 0.050)]
            result = []
            for point in probes:
                hit, weights = at_origin(belt[:, :, :2] - point)
                result.append((belt[hit, :, 2] * weights).sum(axis=1).min(initial=np.inf))
            return np.array(result)

        assert (front(waist) + 0.001 < front(suit)).all(), (build, fitness)


def waistband(body, trousers, lib, hip, cut, waist):
    """Include the folded corset point when testing clearance above the fly and side pockets."""
    name = TROUSERS[waist]
    cloth, trim = lib.garment(f"top{cut}"), lib.garment(f"topTrim{cut}_{waist}")
    for build, fitness in SHAPES:
        def band(item):
            triangles = morph(item, hip, build, fitness)[item[1]]
            y = triangles[:, :, 1]
            return triangles[(y.min(axis=1) < 0.046) & (y.max(axis=1) > 0.018)]

        bridge = np.vstack((band(trim), band(cloth)))
        overlap(bridge, band(trousers), (body, name, build, fitness))


def check(body, library, cuts):
    base, lib, layers = Library(body), Library(f"{library}-{body}"), Library("layers-" + body)
    trousers = {waist: (layers if name == "shorts" else base).garment(name) for waist, name in TROUSERS.items()}
    assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
    standard = {prefix + str(i) for prefix in ("top", "topTrim") for i in cuts}
    variants = {f"topTrim{i}_{waist}" for i in CROPS.intersection(cuts) for waist in TROUSERS}
    assert set(lib.meshes) == standard | variants
    pelvis = -lib.bind[lib.joints.index("pelvis"), 12:15].astype(float)
    hip, shoulder = pelvis[1], -lib.bind[lib.joints.index("upperarm_r"), 13]
    head = Part(base, "skin")
    profiles, necks = set(), {}
    for cut in cuts:
        cloth = Part(lib, f"top{cut}")
        if cut in (15, 37):
            hanging_trim(lib, cut, cloth, shoulder)
        if cut in (27, 28, 29, 30):
            ties(cloth, shoulder)
        assert cloth.texture == "fabrics.png"
        material(lib, f"top{cut}", cloth, cut)
        cloth.check_shapes()
        waists = (None, *TROUSERS) if cut in CROPS else (None,)
        for waist in waists:
            name = f"topTrim{cut}" + (f"_{waist}" if waist else "")
            trim = Part(lib, name)
            assert trim.texture == f"layers-{body}11.jpg"
            material(lib, name, trim, cut)
            trim.check_shapes()
            check_join(lib, cloth, trim, head, cut)
            if waist:
                waistband(body, trousers[waist], lib, pelvis, cut, waist)
            else:
                coverage(cloth, trim, shoulder, hip, cut)
        if cut >= 20:
            openings(cloth, cut)
        if 20 <= cut <= 25:
            necks[cut] = neckline(trim, shoulder)
        profiles.add(tuple(np.round(np.percentile(cloth.points[:, 1], [1, 25, 50, 75, 99]), 3)))
    assert len(profiles) == len(cuts)
    if library == "tops":
        assert 0.035 < necks[20][0] < 0.055 < necks[23][0] < necks[21][0] < necks[24][0] < 0.130
        assert necks[24][1] < necks[25][1] < necks[21][1] < necks[22][1]
        pockets(base, lib, hip)
    elif library == "tops-mode":
        fashion(lib, body, shoulder, cuts)
    print(f"PASS {library}-{body} | {len(cuts)} cuts, 63 shapes, {len(variants)} waist fits, rolled edges and skinning")


if __name__ == "__main__":
    rigs = ("male", "female")
    assert sum((ASSETS / f"tops-mode-{rig}.glb").stat().st_size for rig in rigs) <= 26 * 2**20
    for rig in rigs:
        for name, numbers in LIBRARIES.items():
            check(rig, name, numbers)

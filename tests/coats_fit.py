"""Verify the shipped jackets in every adult body shape without an OpenGL context."""

import numpy as np

import coat_motion
from cloth_edges import cuff_motion, one_loop, open_cuffs
from costumes_fit import layouts
from separates_fit import front
from tattoo_layers import Part, at_origin, joined
from underwear_assets import SHAPES, border
from underwear_waist import closed
from wardrobe_assets import ASSETS, Library
from dresses.shell import loops


CUTS = range(2, 22)
OPEN = range(23, 54)
SLEEVES = {25: 1.32, 28: 0, 31: 1.32, 35: 0.68, 37: 0.82, 39: 0}
SLEEVES.update(dict.fromkeys(range(40, 50), 0))
TARGETS = {"build-decr", "build-incr", "fitness-decr", "fitness-incr"}


def crew_marks(part, role, shoulder, cut):
    """Keep contrast stitching and raised studs on both sizes of every crew emblem."""
    x, y, z = part.points.T
    front = {2: 0.118, 3: 0.184, 4: 0.193, 5: 0.157}[cut]
    rear = 0.243 if cut == 4 else 0.172
    badge = (z < 0) & (abs(x - 0.091) < 0.040) & (abs(shoulder - y - front) < 0.040)
    back = (z > 0) & (abs(x) < 0.140) & (abs(shoulder - y - rear) < 0.105)
    for region in (badge, back):
        assert {1, 4} <= set(role[region])


def material(library, name, part, cut, shoulder):
    """Keep skin UVs intact and distinguish binding, stitch, lace, hardware and sequins."""
    mesh = library.meshes[name]
    assert set(mesh["extras"]["targetNames"]) == TARGETS
    attrs = mesh["primitives"][0]["attributes"]
    assert np.isfinite(part.keys).all() and np.isfinite(part.uv).all()
    assert part.faces.max() < len(part.points) < 65536
    normals = library.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.allclose(np.linalg.norm(normals, axis=1), 1)
    role, across = library.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    if name.startswith("coatTrim"):
        assert not role.any() and not across.any() and not library.read(attrs["_DETAIL"]).any()
        part.check_atlas()
        return
    assert (np.ptp(part.uv, axis=0) > 0.1).all()
    assert {0, 1, 2, 4} <= set(role) <= set(range(7))
    assert (6 in role) == (cut in CUTS)
    assert not np.ptp(role[part.faces], axis=1).any()
    assert not across[role != 3].any() and ((0 <= across) & (across <= 1)).all()
    assert (3 in role) == (cut in (17, 21, 37))
    assert (5 in role) == (cut == 37)
    if 3 in role:
        assert np.ptp(across[role == 3]) > 0.98
    if cut in (2, 3, 4, 5):
        crew_marks(part, role, shoulder, cut)
    return role


def back_patch(part, role, shoulder):
    """Measure the patch area and identify its hardware independently of the shape of the vest."""
    x, y, z = part.points.T
    back = (z > 0) & (abs(x) < 0.136) & (abs(shoulder - y - 0.174) < 0.137)
    patch = back & ((role == 1) | (role == 4))
    assert {1, 4} == set(role[patch])
    assert (np.ptp(part.points[patch, :2], axis=0) > [0.17, 0.12]).all()
    return frozenset(map(tuple, np.round(part.points[back & (role == 4), :2], 3)))


def sealed(part, hip, levels, name):
    """Check the entire angular interval at each seam, including both sides of the rear wrap."""
    offset = np.array([0, hip, -0.024])
    for build, fitness in SHAPES:
        points = part.points - offset + abs(build) * part.offsets[int(build > 0)]
        points += abs(fitness) * part.offsets[2 + int(fitness > 0)]
        triangles = points[part.faces]
        low, high = triangles[:, :, 1].min(axis=1), triangles[:, :, 1].max(axis=1)
        for level in levels:
            row = triangles[(low <= level) & (high > level)]
            assert len(row) and closed(row, level), (name, build, fitness, level)


def high_waist(body, coat, hip):
    """Keep the back of the fan jacket clear of the high jeans waistband on each extreme build."""
    jeans, _, shapes = Library("bottoms-extra-" + body).garment("bottom26")
    fitted = jeans + shapes["underShirt"]
    x, y, z = fitted.T
    belt = (abs(x) < 0.090) & (y > hip + 0.118) & (z > 0.03)
    assert belt.any()
    for i, size in enumerate(("build-decr", "build-incr")):
        for j, tone in enumerate(("fitness-decr", "fitness-incr"), 2):
            jacket = (coat.points + coat.offsets[i] + coat.offsets[j])[coat.faces]
            back = jacket[(jacket[:, :, 2].max(axis=1) > 0.02) & (jacket[:, :, 1].min(axis=1) < hip + 0.15)]
            for x, y, z in (fitted + shapes[size] + shapes[tone])[belt]:
                hit, weights = at_origin(back[:, :, :2] - [x, y])
                assert hit.any() and (back[hit, :, 2] * weights).sum(axis=1).max() > z + 0.002


def openings(part, arm, cut):
    """A continuous front and hem leave just two other rings, at the cuffs or armholes."""
    border(part)
    keys, weld = np.unique(part.keys, axis=0, return_inverse=True)
    edge, left, right = sorted(loops(weld[part.faces]), key=len, reverse=True)
    cuffs = np.array([keys[ring, :3].mean(axis=0) for ring in (left, right)])
    assert cuffs[0, 0] * cuffs[1, 0] < 0
    cuffs[:, 0] = abs(cuffs[:, 0])
    length = SLEEVES.get(cut, 1.86)
    segment = int(length > 1)
    span = arm[segment + 1] - arm[segment]
    along = segment + (cuffs - arm[segment]) @ span / (span @ span)
    assert np.allclose(along, length, atol=0.05 if length else 0.08), (cut, along)
    return keys[edge, 1].min()


def check_open(body):
    base, library = Library(body), Library("coats-open-" + body)
    assert base.joints == library.joints and np.array_equal(base.bind, library.bind)
    assert set(library.meshes) == {f"openCoat{i}" for i in OPEN}
    arm = np.array([-base.bind[base.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    shoulder, hip = arm[0, 1], -base.bind[base.joints.index("pelvis"), 13]
    shapes, waists, patches = set(), {}, set()
    for i in OPEN:
        name = f"openCoat{i}"
        part = Part(library, name)
        assert part.texture == "fabrics.png" and part.keys[:, 7:11].min() >= 0
        role = material(library, name, part, i, shoulder)
        if 39 <= i <= 49:
            patches.add(back_patch(part, role, shoulder))
        part.check_shapes()
        front(name, part, hip, shoulder)
        hem = openings(part, arm, i)
        shapes.add(tuple(np.round([hem, *np.ptp(part.points, axis=0)], 3)))
        if i in (24, 25, 26, 29, 30, 31, 34, 36):
            x, y, _ = part.points.T
            waists[i] = np.ptp(x[(abs(x) < 0.245) & (abs(shoulder - y - 0.285) < 0.018)])
    assert len(shapes) == len(OPEN)
    assert len(patches) == 11
    fitted = max(waists[i] for i in (24, 25, 30, 36))
    loose = min(waists[i] for i in (26, 29, 31, 34))
    assert 0.034 < loose - fitted < 0.047
    print(f"PASS {body} | 31 open jackets, 63 shapes, fitted and loose waists, cuffs, hems, armholes and masks")


def check(body):
    base, library = Library(body), Library("coats-" + body)
    layouts(library)
    assert base.joints == library.joints and np.array_equal(base.bind, library.bind)
    assert set(library.meshes) == {prefix + str(i) for prefix in ("coat", "coatTrim") for i in CUTS}
    hip, shoulder = (-base.bind[base.joints.index(joint), 13] for joint in ("pelvis", "upperarm_r"))
    head = Part(base, "skin")
    keys = set(map(tuple, head.keys))
    elbow, wrist = (-base.bind[base.joints.index(joint), 12:15] for joint in ("lowerarm_r", "hand_r"))
    overlap = (-0.027, -0.012, 0.0, 0.010, 0.020)
    for i in range(1, 8):
        name = f"trousers{i}"
        sealed(Part(base, name), hip, overlap, name)
    sealed(Part(Library("layers-" + body), "shorts"), hip, overlap, "shorts")
    shapes = set()
    for i in CUTS:
        cloth, trim = (Part(library, f"{prefix}{i}") for prefix in ("coat", "coatTrim"))
        assert cloth.texture == "fabrics.png" and trim.texture == f"layers-{body}11.jpg"
        role = material(library, f"coat{i}", cloth, i, shoulder)
        material(library, f"coatTrim{i}", trim, i, shoulder)
        cloth.check_shapes()
        trim.check_shapes()
        ends = border(cloth, trim)
        free = {(a, b) for a, b in ends if a not in keys}
        assert len(ends - free) == 82 and joined(head, trim) == 85
        lining = set(map(tuple, cloth.keys[role == 6]))
        waist = {(a, b) for a, b in free if a[1] < hip and abs(a[0]) < 0.26}
        one_loop(waist)
        assert all(a in lining for a, _ in waist)
        rim = np.array([a[:3] for a, _ in waist])
        assert np.ptp(rim[:, 0]) > 0.32 and np.ptp(rim[:, 2]) > 0.24
        if i in (8, 11, 13, 14, 17, 18):
            open_cuffs(free - waist, lining, wrist - elbow)
            cuff_motion(library, f"coat{i}", cloth)
        else:
            assert free == waist
        if i == 17:
            high_waist(body, cloth, hip)
        x, y, _ = trim.points.T
        assert not ((abs(x) < 0.145) & (y < shoulder - 0.045)).any()
        chest = shoulder - hip
        levels = tuple(h for h in overlap if hip + h > rim[:, 1].max())
        levels += (0.046, 0.124, chest - 0.180, chest - 0.130, chest - 0.087)
        sealed(cloth, hip, levels, f"coat{i}")
        shapes.add(tuple(np.round(np.ptp(cloth.points, axis=0), 3)))
    assert len(shapes) == len(CUTS)
    print(f"PASS {body} | 20 opaque jackets, 63 shapes, chest, waist, 7 trousers, shorts, skin seams and UV masks")


if __name__ == "__main__":
    bodies = ("male", "female")
    for family, limit in (("coats", 24), ("coats-open", 36)):
        assert sum((ASSETS / f"{family}-{body}.glb").stat().st_size for body in bodies) < limit * 2**20
    for body in bodies:
        check(body)
        check_open(body)
        coat_motion.check(body)

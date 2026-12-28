"""Verify the shipped jackets in every adult body shape without an OpenGL context."""

import numpy as np

from tattoo_layers import Part, joined
from underwear_assets import SHAPES, border
from underwear_waist import closed
from wardrobe_assets import ASSETS, Library


CUTS = range(2, 22)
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
    """Keep skin UVs intact and separate prints from binding, stitch, lace and hardware masks."""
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
        assert ((part.uv >= 0) & (part.uv <= 1)).all()
        return
    assert (np.ptp(part.uv, axis=0) > 0.1).all()
    assert {0, 1, 2, 4} <= set(role) <= set(range(5))
    assert not np.ptp(role[part.faces], axis=1).any()
    assert not across[role != 3].any() and ((0 <= across) & (across <= 1)).all()
    assert (3 in role) == (cut in (17, 21))
    if 3 in role:
        assert np.ptp(across[role == 3]) > 0.98
    if cut in (2, 3, 4, 5):
        crew_marks(part, role, shoulder, cut)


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


def check(body):
    base, library = Library(body), Library("coats-" + body)
    assert base.joints == library.joints and np.array_equal(base.bind, library.bind)
    assert set(library.meshes) == {prefix + str(i) for prefix in ("coat", "coatTrim") for i in CUTS}
    hip, shoulder = (-base.bind[base.joints.index(joint), 13] for joint in ("pelvis", "upperarm_r"))
    head = Part(base, "skin")
    keys = set(map(tuple, head.keys))
    overlap = (-0.027, -0.012, 0.0)
    for i in range(1, 8):
        name = f"trousers{i}"
        sealed(Part(base, name), hip, overlap, name)
    sealed(Part(Library("layers-" + body), "shorts"), hip, overlap, "shorts")
    shapes = set()
    for i in CUTS:
        cloth, trim = (Part(library, f"{prefix}{i}") for prefix in ("coat", "coatTrim"))
        assert cloth.texture == "fabrics.png" and trim.texture == f"layers-{body}11.jpg"
        for prefix, part in (("coat", cloth), ("coatTrim", trim)):
            material(library, f"{prefix}{i}", part, i, shoulder)
            part.check_shapes()
        ends = {a for a, _ in border(cloth, trim)}
        assert len(ends & keys) == 82 and joined(head, trim) == 85
        waist = ends - keys
        assert len(waist) >= 30 and all(abs(a[1] - hip + 0.045) < 1e-6 for a in waist)
        x, y, _ = trim.points.T
        assert not ((abs(x) < 0.145) & (y < shoulder - 0.045)).any()
        chest = shoulder - hip
        levels = overlap + (0.046, 0.124, chest - 0.180, chest - 0.130, chest - 0.087)
        sealed(cloth, hip, levels, f"coat{i}")
        shapes.add(tuple(np.round(np.ptp(cloth.points, axis=0), 3)))
    assert len(shapes) == len(CUTS)
    print(f"PASS {body} | 20 opaque jackets, 63 shapes, chest, waist, 7 trousers, shorts, skin seams and UV masks")


if __name__ == "__main__":
    bodies = ("male", "female")
    assert sum((ASSETS / f"coats-{body}.glb").stat().st_size for body in bodies) < 24 * 2**20
    for body in bodies:
        check(body)

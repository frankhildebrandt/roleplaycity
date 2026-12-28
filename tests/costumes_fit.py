"""Check the shipped meshes offline and compare the original UV corners when available."""

from collections import defaultdict
from itertools import product

import numpy as np

import costumes_heads
from tattoo_layers import Part, joined, original_corners
from wardrobe_assets import ANGLES, ASSETS, Library, section


RAYS = ANGLES + np.pi / len(ANGLES)
SHAPES = ("build-decr", "build-incr", "fitness-decr", "fitness-incr")


def read(library, name, roles):
    """Check all morphs, skin influences and the two fabric coordinates."""
    part = Part(library, name)
    mesh = library.meshes[name]
    attrs = mesh["primitives"][0]["attributes"]
    normals = library.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.isfinite(part.keys).all() and np.isfinite(part.uv).all()
    assert np.allclose(np.linalg.norm(normals, axis=1), 1)
    assert library.read(attrs["WEIGHTS_0"]).min() >= 0
    targets = set(mesh["extras"]["targetNames"])
    assert targets <= set(SHAPES)
    part.check_shapes()
    if name.startswith(("costumeTrim", "costumeLegs")):
        return part
    assert targets == set(SHAPES)
    uv = library.doc["accessors"][attrs["TEXCOORD_0"]]
    assert uv["componentType"] == 5123 and uv["normalized"]
    expected = [0.5, 1] + part.points[:, :2] * [0.5, -0.43]
    assert np.allclose(part.uv / 65535, expected, rtol=0, atol=1 / 65535)
    assert part.texture == "fabrics.png" and np.ptp(part.uv / 65535, axis=0).min() > 0.02
    role, across = library.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    assert np.isin(role, range(6)).all() and np.ptp(role[part.faces], axis=1).max() == 0
    assert np.all(across[(role != 3) & (role != 5)] == 0)
    assert np.any(role == 0) or name == "costume19"
    glitter = role == 5
    assert glitter.any() == (name in {"costume19", "costumePlush19", "costumeGold19"})
    if glitter.any():
        sequins(name, across[glitter])
    roles.update(np.unique(role))
    if np.any(role == 3):
        assert set(across[role == 3]) == {0, 1}
    return part


def sequins(name, gradient):
    """Require full-length rows, a lavender hood and glints on both golden hands and feet."""
    assert np.all((0 <= gradient) & (gradient <= 1))
    if name == "costume19":
        assert len(gradient) >= 2600 and len(np.unique(np.floor(gradient * 10))) == 11
    elif name == "costumePlush19":
        assert len(gradient) >= 700 and gradient.min() > 0.65 and gradient.max() < 0.95
    else:
        assert name == "costumeGold19" and len(gradient) >= 150 and np.allclose(gradient, 0.11)


def envelope(parts):
    """Weld UV and material splits, then follow the enclosed outfit behind the ornaments."""
    values = np.vstack([part.keys for part in parts])
    sizes = np.cumsum([0] + [len(part.keys) for part in parts])
    faces = np.vstack([part.faces + offset for part, offset in zip(parts, sizes)])
    vertices, mapped = np.unique(values, axis=0, return_inverse=True)
    faces = mapped.ravel()[faces]
    edges = defaultdict(list)
    for i, (a, b, c) in enumerate(faces.tolist()):
        for x, y in ((a, b), (b, c), (c, a)):
            edges[min(x, y), max(x, y)].append(i)
    neighbors = defaultdict(set)
    for adjacent in edges.values():
        for i in adjacent:
            neighbors[i].update(adjacent)
    active, pending = {0}, [0]
    while pending:
        for i in neighbors[pending.pop()] - active:
            active.add(i)
            pending.append(i)
    assert len(active) > 4000
    outer = []
    for edge, adjacent in edges.items():
        if adjacent[0] in active:
            assert len(adjacent) <= 2, edge
            if len(adjacent) == 1:
                outer.append(edge)
    cloth = faces[sorted(active)]
    directed = cloth * len(vertices) + np.roll(cloth, -1, axis=1)
    assert np.unique(directed).size == directed.size
    return vertices, cloth, vertices[np.unique(np.asarray(outer, dtype=int))]


def mask(parts, rig):
    """Check both eye centres and their upper and lower margins at the spacing extremes."""
    eye = -rig.bind[rig.joints.index("eye_r"), 12:15]
    for part in parts[:2]:
        values, faces = part.keys, part.faces
        head = (values[:, 3] == rig.joints.index("head")) & (values[:, 7] == 1)
        assert head.sum() >= 32 and not values[head, 11:].any()
        triangles = values[faces[head[faces].all(axis=1)], :2]
        edge = np.roll(triangles, -1, axis=1) - triangles
        for sign, dx, dy in product((-1, 1), (-0.007, 0, 0.007), (-0.005, 0, 0.005)):
            delta = [sign * eye[0] + dx, eye[1] + dy] - triangles
            cross = edge[:, :, 0] * delta[:, :, 1] - edge[:, :, 1] * delta[:, :, 0]
            assert not ((cross.min(axis=1) > 0) | (cross.max(axis=1) < 0)).any()


def closed(points, faces, heights):
    """Cast between the symmetry axes to avoid double-counting exact seam vertices."""
    triangles = points[faces]
    low, high = triangles[:, :, 1].min(axis=1), triangles[:, :, 1].max(axis=1)
    for h in heights:
        ring = triangles[(low <= h) & (high > h)]
        assert len(ring) and section(ring, h, RAYS).all(), h


def poses(rig, values, faces):
    """Probe the opaque base at the pelvis, waist and chest, then flex both thighs by 82 degrees."""
    pelvis = -rig.bind[rig.joints.index("pelvis"), 12:15]
    angle = np.deg2rad(82)
    c, s = np.cos(angle), np.sin(angle)
    legs = []
    for side in ("l", "r"):
        thigh = rig.joints.index("thigh_" + side)
        weight = (values[:, 7:11] * np.isin(values[:, 3:7], [thigh, rig.joints.index("calf_" + side)])).sum(axis=1)
        legs.append((-rig.bind[thigh, 13:15] - pelvis[1:], weight[:, None]))
    for build, fitness in product(np.linspace(-1, 1, 9), np.linspace(-1, 1, 7)):
        points = values[:, :3] - pelvis
        points += abs(build) * (values[:, 11:14] if build < 0 else values[:, 14:17])
        points += abs(fitness) * (values[:, 17:20] if fitness < 0 else values[:, 20:23])
        closed(points, faces, (-0.043, 0.002, 0.057, 0.133, 0.211, 0.297))
        seated = points.copy()
        for pivot, weight in legs:
            yz = points[:, 1:] - pivot
            seated[:, 1:] += weight * (yz @ [[c, s], [-s, c]] - yz)
        closed(seated, faces, (0.046, 0.067, 0.081))


def layouts(rig):
    """Repeated byte blocks need separate attribute views unless a stride is explicit."""
    owners = {}
    for mesh in rig.meshes.values():
        for index in mesh["primitives"][0]["attributes"].values():
            view = rig.doc["accessors"][index]["bufferView"]
            if owners.setdefault(view, index) != index:
                assert "byteStride" in rig.doc["bufferViews"][view]


def animal(vertices, rig, cut):
    """Check that the head, tail, mittens and floor-level soles follow the correct bones."""
    def rigid(bone):
        selected = (vertices[:, 3] == rig.joints.index(bone)) & (vertices[:, 7] == 1)
        return vertices[selected, :3]

    head = rigid("head")
    assert len(head) > 1600 and np.all(np.ptp(head, axis=0) > [0.36, 0.30, 0.29])
    top = head[:, 1].max() + rig.bind[rig.joints.index("head"), 13]
    assert top > (0.25 if cut == 17 else 0.40)
    tail = rigid("pelvis") + rig.bind[rig.joints.index("pelvis"), 12:15]
    assert np.count_nonzero(tail[:, 2] > 0.21) >= 25
    for side in ("l", "r"):
        assert len(rigid("hand_" + side)) > 80
        for bone in ("foot_", "ball_"):
            foot = rigid(bone + side)
            assert len(foot) > 10 and abs(foot[:, 1].min()) < 0.0001


def check(body):
    base, layers, rig = Library(body), Library("layers-" + body), Library("costumes-" + body)
    assert rig.joints == base.joints and np.array_equal(rig.bind, base.bind)
    assert len(rig.meshes) == 125
    layouts(rig)
    head = Part(base, "skin")
    feet = [Part(layers, name) for name in ("ankles", "feet")]
    exposed = {uv.tobytes() for name in ("sportSkin", "legs") for uv in Part(layers, name).corners()}
    skin = []
    for cut in range(2, 17):
        roles = set()
        parts = [read(rig, f"costume{key}{cut}", roles) for key in ("", "Accent", "Trim", "Legs")]
        assert roles == set(range(5)), (cut, roles)
        trim, legs = parts[2:]
        assert joined(trim, head) == 85 and all(joined(legs, foot) == 42 for foot in feet)
        for part in (trim, legs):
            assert part.texture == f"layers-{body}11.jpg"
            assert all(uv.tobytes() in exposed for uv in part.corners())
            skin.append(part)
        vertices, faces, rim = envelope(parts)
        assert len(rim) == 122 and (rim[:, 1] < 0.22).sum() == 40
        if cut == 12:
            mask(parts, rig)
        poses(rig, vertices.astype(float), faces)
    original_corners(skin)
    for cut in (17, 18, 19):
        roles = set()
        tags = ["", "Accent", "Plush", "Ink", "Milk", "Rose", "Gold"]
        if cut == 19:
            tags.extend(("Sea", "Iris"))
        parts = [read(rig, f"costume{tag}{cut}", roles) for tag in tags]
        assert roles == set(range(6 if cut == 19 else 5))
        vertices, faces, rim = envelope(parts)
        assert not len(rim), "Open mascot shell"
        animal(vertices, rig, cut)
        poses(rig, vertices.astype(float), faces)
    costumes_heads.check(base, rig, read(rig, "costumeNeck", set()), envelope)
    print(f"PASS {body} | 18 costumes, 63 shapes, seams, seated waist, eye openings and detachable heads")


if __name__ == "__main__":
    check("male")
    check("female")
    size = sum(path.stat().st_size for path in ASSETS.glob("costumes-*.glb"))
    assert size < 18 * 2**20
    print(f"Costume libraries {size / 2**20:.2f} MiB")

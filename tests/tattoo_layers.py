"""Verify the clothed tattoo preview offline. Also compare OBJ corners when the CC0 source is installed."""

from itertools import product
import struct
import sys

import numpy as np

from wardrobe_assets import ASSETS, Library

sys.path.insert(0, str(ASSETS.parents[1] / "scripts/characters"))
from layers_mesh import boundary
from source import DATA, Mesh


class Part:
    """Keep skinning data in the weld key so matching positions alone cannot hide a moving gap."""

    def __init__(self, library, name):
        mesh = library.meshes[name]
        part, = mesh["primitives"]
        material = library.doc["materials"][part["material"]]
        assert material["alphaMode"] == "OPAQUE"
        texture = material["pbrMetallicRoughness"]["baseColorTexture"]["index"]
        self.texture = library.doc["images"][library.doc["textures"][texture]["source"]]["uri"]

        def attribute(key, width):
            return library.read(part["attributes"][key]).reshape(-1, width)

        self.faces = library.read(part["indices"]).reshape(-1, 3)
        self.points = attribute("POSITION", 3)
        self.uv = attribute("TEXCOORD_0", 2)
        joints, weights = attribute("JOINTS_0", 4), attribute("WEIGHTS_0", 4)
        assert np.allclose(weights.sum(axis=1), 1) and joints.max() < len(library.joints)
        targets = dict(zip(mesh["extras"]["targetNames"], part["targets"], strict=True))
        names = ("build-decr", "build-incr", "fitness-decr", "fitness-incr")
        self.offsets = [library.read(targets[key]["POSITION"]).reshape(-1, 3) if key in targets
                        else np.zeros_like(self.points) for key in names]
        self.keys = np.column_stack((self.points, joints, weights, *self.offsets))

    def corners(self):
        return self.uv[self.faces]

    def check_atlas(self):
        """Every triangle needs a distinct, consistently wound area for picking and pigment."""
        assert np.all((self.uv >= 0) & (self.uv <= 1))
        a, b, c = self.corners().transpose(1, 0, 2)
        area = (b[:, 0] - a[:, 0]) * (c[:, 1] - a[:, 1]) - (c[:, 0] - a[:, 0]) * (b[:, 1] - a[:, 1])
        assert (area < -1e-12).all()

    def check_shapes(self):
        """Check that fitting either garment never turns triangles inside out."""
        def normals(points):
            a, b, c = points[self.faces].transpose(1, 0, 2)
            return np.cross(b - a, c - a)

        rest = normals(self.points)
        for build, fitness in product(np.linspace(-1, 1, 9), np.linspace(-1, 1, 7)):
            points = self.points + abs(build) * self.offsets[int(build > 0)]
            points += abs(fitness) * self.offsets[2 + int(fitness > 0)]
            assert (np.sum(rest * normals(points), axis=1) > 0).all(), (build, fitness)


def original_corners(parts):
    """Check all six OBJ indices per triangle, including duplicated vertices across UV seams."""
    path = DATA / "3dobjs/base.obj"
    if not path.exists():
        return
    source = Mesh(path, "body")
    uv = source.uv[source.triangles[:, :, 1]].astype("<f4")
    index = {triangle.tobytes(): i for i, triangle in enumerate(uv)}
    for part in parts:
        rows = [index[triangle.tobytes()] for triangle in part.corners()]
        assert (np.diff(rows) > 0).all()
        pairs, indices = np.unique(source.triangles[rows].reshape(-1, 2), axis=0, return_inverse=True)
        assert np.array_equal(part.faces.ravel(), indices.ravel())
        assert np.array_equal(part.uv, source.uv[pairs[:, 1]].astype("<f4"))
        assert len(pairs) > len(np.unique(pairs[:, 0]))


def joined(first, second):
    """Count only joints that agree in UV, pose and every body shape."""
    a = np.column_stack((first.keys, first.uv))
    b = np.column_stack((second.keys, second.uv))
    return len(set(map(tuple, a)) & set(map(tuple, b)))


def outfit(library, head, skin, cloth):
    """Leave only the shared neck, wrist and ankle rings open. Exclude covered torso and pelvic skin."""
    keys, weld = np.unique(np.vstack((skin.keys, cloth.keys)), axis=0, return_inverse=True)
    faces = weld[np.vstack((skin.faces, cloth.faces + len(skin.points)))]
    edges = np.column_stack((faces.ravel(), np.roll(faces, -1, axis=1).ravel()))
    assert len(np.unique(edges, axis=0)) == len(edges), "Duplicated or inconsistently wound edge"
    ends = keys[np.unique(boundary(faces))]
    assert len(ends) == 122 and len(set(map(tuple, ends)) & set(map(tuple, head.keys))) == 82
    assert (ends[:, 1] < 0.22).sum() == 40
    x, y, z = skin.points.T
    width, shoulder, _ = -library.bind[library.joints.index("upperarm_r"), 12:15]
    hip = -library.bind[library.joints.index("pelvis"), 13]
    assert not ((abs(x) < 0.8 * width) & (z < -0.054) & (y < shoulder - 0.076) & (y > shoulder - 0.190)).any()
    assert not ((abs(x) < 0.28) & (y > hip - 0.16) & (y < hip + 0.05)).any()
    assert cloth.points[:, 1].min() < hip and cloth.points[:, 1].max() > shoulder
    assert np.all(cloth.uv.min(axis=0) < 0) and np.all(cloth.uv.max(axis=0) > 0.02)
    for part in (skin, cloth):
        part.check_shapes()


def at_origin(triangles, padding=0):
    """Locate the origin, allowing a fixed distance from an edge when UVs have been quantised."""
    a, b, c = triangles.transpose(1, 0, 2)

    def cross(p, q):
        return p[:, 0] * q[:, 1] - p[:, 1] * q[:, 0]

    weights = np.column_stack((cross(b, c), cross(c, a), cross(a, b)))
    area = weights.sum(axis=1)
    edges = np.roll(triangles, 1, axis=1) - np.roll(triangles, -1, axis=1)
    margin = padding * np.linalg.norm(edges, axis=2)
    keep = (area != 0) & (weights * np.sign(area[:, None]) >= -margin).all(axis=1)
    return keep, weights[keep] / area[keep, None]


def anchors(stream, parts):
    """Compare visible GLB faces and packed anchors on the same 1/32-texel grid at UV seams."""
    visible = np.vstack([part.corners() for part in parts]).astype(float) * 65536
    lower, upper = visible.min(axis=1) - 1, visible.max(axis=1) + 1
    for region in range(1, 49):
        vertices, count, _, _ = struct.unpack("<4H", stream.read(8))
        raw = np.frombuffer(stream.read(8 * vertices), "<u2").reshape(-1, 4)
        faces = np.frombuffer(stream.read(6 * count), "<u2").reshape(-1, 3)
        selected, weights = at_origin(raw[:, 2:].view("<i2")[faces].astype(float))
        centres = (raw[:, :2][faces[selected]] * weights[:, :, None]).sum(axis=1)
        for centre in centres:
            near = ((lower <= centre) & (centre <= upper)).all(axis=1)
            if at_origin(visible[near] - centre, padding=1)[0].any():
                break
        else:
            raise AssertionError(f"Covered or missing tattoo anchor {region}")


def check(body, stream):
    base, layers = Library(body), Library("layers-" + body)
    assert base.joints == layers.joints and np.array_equal(base.bind, layers.bind)
    head, cloth = Part(base, "skin"), Part(layers, "sport")
    legs, feet, ankles, skin = [Part(layers, key) for key in ("legs", "feet", "ankles", "sportSkin")]
    for leg, foot in product((legs, skin), (feet, ankles)):
        assert joined(leg, foot) == 42
    for part in (legs, feet, ankles, skin):
        assert part.texture == f"layers-{body}11.jpg"
        assert np.all((part.uv >= 0) & (part.uv <= 1))
    for tone, age in product(range(1, 4), repeat=2):
        assert (ASSETS / f"layers-{body}{tone}{age}.jpg").is_file()
    original_corners((legs, feet, ankles, skin))
    outfit(layers, head, skin, cloth)
    anchors(stream, (head, skin, feet))
    print(f"PASS {body} | 48 visible anchors, 63 shapes, opaque sport outfit and matching seams")


if __name__ == "__main__":
    with (ASSETS / "ink/regions.bin").open("rb") as stream:
        assert stream.read(8) == b"RPCINK1\n"
        for body in ("male", "female"):
            check(body, stream)
        assert not stream.read(1)

"""Verify the shipped dress libraries, including welded skin, trim and all body shapes."""

from itertools import product
from types import SimpleNamespace

import numpy as np

from costumes_fit import envelope, layouts, poses
from stockings_fit import seam
from tattoo_layers import Part, at_origin, joined, original_corners
from underwear_assets import border
from wardrobe_assets import ASSETS, Library

from layers_mesh import boundary
from underwear.finish import swatches
from underwear.panels import SKIN


CUTS = range(2, 25)
LACE = {5, 8, 15, 17, 19, 23}


def lace_rings(faces, across):
    """A single lace border has one closed attachment edge and one closed free edge."""
    edges = boundary(faces)
    assert np.all(across[edges[:, 0]] == across[edges[:, 1]])
    for level in (0, 1):
        ring = edges[across[edges[:, 0]] == level]
        assert len(ring) >= 40
        following = dict(ring)
        first = current = ring[0, 0]
        for _ in ring:
            current = following.pop(current)
        assert first == current and not following


def details(library, number, part):
    """Keep the shader's integer roles constant per face, even along shared edges."""
    item = library.meshes[f"dress{number}"]
    assert set(item["extras"]["targetNames"]) == {"build-decr", "build-incr", "fitness-decr", "fitness-incr"}
    primitive, = item["primitives"]
    attrs = primitive["attributes"]
    assert part.texture == "fabrics.png"
    normals = library.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.allclose(np.linalg.norm(normals, axis=1), 1)
    role, across = library.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    assert 0 in role and set(role) <= set(range(5))
    assert (np.ptp(role[part.faces], axis=1) == 0).all()
    assert set(across) <= {0, 1} and not across[role != 3].any()
    assert (3 in role) == (number in LACE)
    if number in LACE:
        lace_rings(part.faces[role[part.faces[:, 0]] == 3], across)
    return set(role)


def corners(part):
    """Compare triangle corners against the existing painted skin islands, including UV splits."""
    return {triangle.tobytes() for triangle in part.corners()}


def check_lobes(part, seam, shoulder):
    """Both panels at the sweetheart seam must face forward on every build."""
    touches = np.array([tuple(key) in seam for key in part.keys])
    faces = part.faces[touches[part.faces].any(axis=1)]
    x, y, z = part.points[faces].mean(axis=1).T
    faces = faces[(abs(x) < 0.100) & (y > shoulder - 0.143) & (y < shoulder + 0.008) & (z < -0.080)]
    assert len(faces) > 30
    for build, fitness in product(np.linspace(-1, 1, 9), np.linspace(-1, 1, 7)):
        points = part.points[faces] + abs(build) * part.offsets[int(build > 0)][faces]
        points += abs(fitness) * part.offsets[2 + int(fitness > 0)][faces]
        a, b, c = points.transpose(1, 0, 2)
        assert np.all(np.cross(b - a, c - a)[:, 2] < 0), ("Fold at neckline", build, fitness)


def neckline(model, number, dress, trim, painted):
    """Verify the four silhouettes and restrict borrowed collar texels to the upper chest."""
    width, shoulder, _ = model.joints["upperarm_r"]
    uv = trim.corners()
    extra = np.array([face.tobytes() not in painted for face in uv])
    points = trim.points[trim.faces[extra]]
    assert len(points) > 10
    assert (abs(points[:, :, 0]) < width * 0.63).all()
    assert (points[:, :, 1] > shoulder - 0.135).all() and (points[:, :, 2] < -0.05).all()
    expected = swatches(points, model, SKIN, True)
    assert np.max(abs(uv[extra] * 2048 - 0.5 - expected)) < 0.001
    shared = set(map(tuple, dress.keys)) & set(map(tuple, trim.keys))
    if number == 21:
        check_lobes(dress, shared, shoulder)
        check_lobes(trim, shared, shoulder)
    x, y, z = np.array(list(shared))[:, :3].T
    front = (z < -0.080) & (y > shoulder - 0.15) & (abs(x) < width * 0.75)
    for side in (-1, 1):
        order = np.argsort(side * x[front])
        curve = np.interp([0, 0.02, 0.04, 0.07], side * x[front][order], shoulder - y[front][order])
        centre, inner, arch, edge = curve
        if number == 21:
            assert centre - arch > 0.047 and edge - arch > 0.010
        elif number == 22:
            assert centre > 0.080 and np.ptp(curve) < 0.012
        elif number == 23:
            assert centre > 0.100 and centre - inner < 0.008 and centre - edge > 0.025
        else:
            assert centre > 0.115 and centre - arch > 0.040


def tennis(cloth, legs, hip):
    """Keep the front pleats clear of the upper thighs above the double stripe."""
    for build, fitness in ((0, 1 / 3), (1, 1), (1, -1), (-1, 1), (-1, -1)):
        def fit(part):
            points = part.points + abs(build) * part.offsets[int(build > 0)]
            return points + abs(fitness) * part.offsets[2 + int(fitness > 0)]

        triangles = fit(cloth)[cloth.faces]
        low, high = triangles[:, :, :2].min(axis=1), triangles[:, :, :2].max(axis=1)
        thighs = fit(legs)
        probes = thighs[thighs[:, 1] > 0.705 * hip + 0.012]
        assert len(probes) > 10
        for point in probes:
            candidates = triangles[((low <= point[:2]) & (high >= point[:2])).all(axis=1)]
            selected, weights = at_origin(candidates[:, :, :2] - point[:2])
            front = (candidates[selected, :, 2] * weights).sum(axis=1).min()
            assert point[2] > front + 0.008, (build, fitness, point)


def check(body):
    base, layers, library = map(Library, (body, "layers-" + body, "dresses-" + body))
    layouts(library)
    views = library.doc["bufferViews"]
    assert len({v["byteOffset"] for v in views}) < len(views)
    assert base.joints == library.joints and np.array_equal(base.bind, library.bind)
    head = Part(base, "skin")
    feet = [Part(layers, name) for name in ("feet", "ankles")]
    sport = Part(layers, "sportSkin")
    expected = border(sport, Part(layers, "sport"))
    assert len(expected) == 122
    painted = corners(sport) | corners(Part(layers, "legs"))
    hip = -base.bind[base.joints.index("thigh_r"), 13]
    width, shoulder, _ = -base.bind[base.joints.index("upperarm_r"), 12:15]
    joints = {name: -matrix[12:15] for name, matrix in zip(base.joints, base.bind, strict=True)}
    model = SimpleNamespace(gender=body, joints=joints)
    skin, roles = [], set()
    assert len(library.meshes) == 3 * len(CUTS)
    for number in CUTS:
        dress, trim, legs = [Part(library, name + str(number)) for name in ("dress", "dressTrim", "dressLegs")]
        assert border(dress, trim, legs) == expected, (body, number)
        vertices, faces, openings = envelope((dress, trim, legs))
        assert len(openings) == len(expected)
        poses(library, vertices, faces)
        assert joined(trim, head) == 85 and all(joined(legs, foot) == 42 for foot in feet)
        for lower in ("feet", "ankles"):
            seam(library, f"dressLegs{number}", layers, lower)
        assert trim.texture == legs.texture == f"layers-{body}11.jpg"
        assert corners(legs) <= painted
        assert legs.points[:, 1].max() < 0.78 * hip
        skin.append(legs)
        if number >= 21:
            neckline(model, number, dress, trim, painted)
        else:
            assert corners(trim) <= painted
            x, y, z = trim.points.T
            assert not ((abs(x) < 0.80 * width) & (z < -0.054) & (y < shoulder - 0.076)).any()
            skin.append(trim)
        roles |= details(library, number, dress)
        for part in (dress, trim, legs):
            assert np.isfinite(part.keys).all() and (part.keys[:, 7:11] >= 0).all()
            part.check_shapes()
        if number == 7:
            tennis(dress, legs, hip)
    assert roles == set(range(5))
    original_corners(skin)
    print(f"PASS {body} | {len(CUTS)} opaque dresses, 63 shapes, standing and seated, skin UVs, weights and seams")


if __name__ == "__main__":
    bodies = ("male", "female")
    assert sum((ASSETS / f"dresses-{body}.glb").stat().st_size for body in bodies) <= 25 * 2**20
    for body in bodies:
        check(body)

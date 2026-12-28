"""Check the two baked libraries, including all cut combinations, with NumPy and no window."""

from itertools import product
import struct

import numpy as np

from tattoo_layers import Part, anchors, joined
from underwear_mannequin import Mannequin
from wardrobe_assets import ASSETS, Library
from layers_mesh import boundary
from underwear.finish import GRADIENT


BRAS = range(2, 17)
BRIEFS = range(2, 14)
WAISTS = ("waistJeans", "waistDenim", "waistSuit", "waistDenim", "waistDenim", "waistDenim", "waistWork", "waistShorts")
BRIDGES = sorted({"waist", *WAISTS})
SHAPES = tuple(product(np.linspace(-1, 1, 9), np.linspace(-1, 1, 7)))


def uninked(stream, body):
    """Keep the sampled strips and their bilinear footprints outside all tattoo triangles."""
    strips = np.array(GRADIENT[body]) + 0.5
    low, high = strips.min(axis=1) - 1, strips.max(axis=1) + 1
    for region in range(1, 49):
        vertices, count, _, _ = struct.unpack("<4H", stream.read(8))
        packed = np.frombuffer(stream.read(8 * vertices), "<u2").reshape(-1, 4)
        faces = np.frombuffer(stream.read(6 * count), "<u2").reshape(-1, 3)
        triangles = packed[faces, :2] / 32
        overlap = (triangles.min(axis=1)[:, None] <= high) & (triangles.max(axis=1)[:, None] >= low)
        assert not overlap.all(axis=2).any(), (body, region)


def border(*parts, fitted=False):
    """Weld only vertices sharing the same position, bone influences and four body targets."""
    offsets = np.cumsum([0] + [len(p.keys) for p in parts[:-1]])
    rows = [np.column_stack((p.keys, *p.fits)) if fitted else p.keys for p in parts]
    keys, weld = np.unique(np.vstack(rows), axis=0, return_inverse=True)
    faces = weld[np.vstack([p.faces + offset for p, offset in zip(parts, offsets)])]
    directed = faces * len(keys) + np.roll(faces, -1, axis=1)
    assert np.unique(directed).size == directed.size, "Duplicate or inconsistently wound edge"
    edges = boundary(faces)
    assert len(np.unique(edges)) == len(edges), "Broken seam loop"
    return {(tuple(keys[a]), tuple(keys[b])) for a, b in edges}


def shapes(library, name, part):
    """Check all morphs against the original winding, including the fit under an existing shirt."""
    def normals(points):
        a, b, c = points[part.faces].transpose(1, 0, 2).astype(float)
        return np.cross(b - a, c - a)

    rest = normals(part.points)
    assert np.linalg.norm(rest, axis=1).min() > 1e-10, name
    _, _, targets = library.garment(name)
    assert {"build-decr", "build-incr", "fitness-decr", "fitness-incr"} <= targets.keys()
    part.fits = [targets.get(key, np.zeros_like(part.points)) for key in ("underShirt", "backEase")]
    for mode in (None, "underShirt", "backEase"):
        if mode and mode not in targets:
            continue
        base = part.points + targets.get(mode, 0)
        for build, fitness in SHAPES:
            fit = base + abs(build) * part.offsets[int(build > 0)]
            fit += abs(fitness) * part.offsets[2 + int(fitness > 0)]
            assert (np.sum(rest * normals(fit), axis=1) > 0).all(), (name, mode, build, fitness)


def material(library, name, part, body):
    """Keep contrast, piping, lace and buttons separate even at a shared corner."""
    attrs = library.meshes[name]["primitives"][0]["attributes"]
    normal = library.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.allclose(np.linalg.norm(normal, axis=1), 1)
    secondary = library.read(attrs["TEXCOORD_1"]).reshape(-1, 2)
    if not name.startswith(("bra", "briefs")):
        assert part.texture == f"layers-{body}11.jpg"
        assert not secondary.any() and not library.read(attrs["_DETAIL"]).any()
        assert np.all((part.uv >= 0) & (part.uv <= 1))
        return set()
    assert part.texture == "fabrics.png"
    roles, across = secondary.T
    assert (np.ptp(roles[part.faces], axis=1) == 0).all()
    assert {0, 2} <= set(roles) <= set(range(5))
    assert np.all((across >= 0) & (across <= 1)) and not across[roles != 3].any()
    if 3 in roles:
        lace = across[roles == 3]
        assert lace.min() < 0.04 and lace.max() > 0.96
    return set(roles)


def studio(stream, base, layers, parts, shoulder):
    """Keep the adhesive panel entirely on the front and every tattoo anchor visible with a slip."""
    _, y, z = parts["bra14"].points.T
    assert z.max() < -0.090 and y.max() < shoulder - 0.065 and y.min() > shoulder - 0.20
    exposed = [Part(base, "skin"), Part(layers, "feet"), parts["arms"]]
    start = stream.tell()
    for torso, i in product(("torso14", "torso17"), (4, 5, 6)):
        stream.seek(start)
        anchors(stream, exposed + [parts[torso], parts[f"waist{i}"], parts[f"legs{i}"]])


def necklines(parts, shoulder):
    """Distinguish a high front, a scoop, two strapless arches and the low V."""
    def centre(index):
        x, y, z = parts[f"bra{index}"].points.T
        return y[(abs(x) < 0.010) & (z < -0.10)].max()

    assert centre(13) > centre(2) + 0.05
    assert centre(2) > centre(16) + 0.02
    assert centre(16) > centre(15) + 0.02
    x, y, z = parts["bra16"].points.T
    assert y.max() < shoulder - 0.045
    for side in (-1, 1):
        arch = (x * side > 0.050) & (x * side < 0.100) & (z < -0.10)
        assert y[arch].max() > centre(16) + 0.035


def check(body, stream):
    base, layers, library = map(Library, (body, "layers-" + body, "underwear-" + body))
    assert base.joints == library.joints and np.array_equal(base.bind, library.bind)
    parts = {name: Part(library, name) for name in library.meshes if name != "torso17"}
    assert len(parts) == 2 * len(BRAS) + 3 * len(BRIEFS) + 1 + len(BRIDGES)
    roles = set()
    for name, part in parts.items():
        used = material(library, name, part, body)
        if name == "bra14":
            assert used == {0, 2}
        roles |= used
        shapes(library, name, part)
    assert roles == set(range(5))

    head = set(map(tuple, Part(base, "skin").keys))
    feet = [Part(layers, name) for name in ("feet", "ankles")]
    hip = -library.bind[library.joints.index("pelvis"), 13]
    shoulder = -library.bind[library.joints.index("upperarm_r"), 13]
    form = parts["torso17"] = Mannequin(library)
    shapes(library, "torso17", form)
    bridges = [parts[name] for name in BRIDGES]
    form.atlas(parts["arms"], bridges + [parts[f"waist{i}"] for i in BRIEFS])
    form.profile(shoulder)
    studio(stream, base, layers, parts, shoulder)
    necklines(parts, shoulder)
    outline = border(form, parts["arms"])
    tops = [{(b, a) for a, b in outline if a not in head}]
    bottoms = []
    fitted_waists = [{(b, a) for a, b in border(part, fitted=True)} for part in bridges]
    fitted_form = border(form, parts["arms"], fitted=True)
    assert len(fitted_form) == 140 and all(len(fitted_form & waist) == 58 for waist in fitted_waists)
    for i in BRAS:
        torso = parts[f"torso{i}"]
        upper = border(parts[f"bra{i}"], torso, parts["arms"])
        if i == 14:
            assert upper == outline
        fitted = border(parts[f"bra{i}"], torso, parts["arms"], fitted=True)
        assert len(fitted) == len(upper) and all(len(fitted & waist) == 58 for waist in fitted_waists)
        assert len(upper) == 140
        assert sum(a in head for a, _ in upper) == 82
        tops.append({(b, a) for a, b in upper if a not in head})
        x, y, z = torso.points.T
        depth = np.maximum(0.113, 0.141 - abs(x)) if i == 15 else 0.113
        assert not ((abs(x) < 0.10) & (z < -0.075) & (y < shoulder - depth) & (y > shoulder - 0.170)).any()
    for i in BRIEFS:
        legs, waist = parts[f"legs{i}"], parts[f"waist{i}"]
        lower = border(parts[f"briefs{i}"], legs, waist)
        assert len(border(parts[f"briefs{i}"], legs, waist, fitted=True)) == len(lower) == 98
        assert all(joined(legs, foot) == 42 for foot in feet)
        bottoms.append({(a, b) for a, b in lower if a[1] > 0.22})
        assert waist.points[:, 1].min() > hip + 0.02
        x, y, _ = legs.points.T
        assert not ((abs(x) < 0.047) & (y > hip - 0.095)).any()
    for top, bottom in product(tops, bottoms):
        assert len(top) == 58 and top == bottom
    assert all(tops[0] <= border(part) for part in bridges)
    print(f"PASS {body} | 180 fabric + 12 mannequin pairs, 63 shapes, 48 studio anchors, matching seams")


if __name__ == "__main__":
    bodies = ("male", "female")
    assert sum((ASSETS / f"underwear-{body}.glb").stat().st_size for body in bodies) < 23 * 2**20
    with (ASSETS / "ink/regions.bin").open("rb") as stream:
        assert stream.read(8) == b"RPCINK1\n"
        for body in bodies:
            start = stream.tell()
            uninked(stream, body)
            stream.seek(start)
            check(body, stream)
        assert not stream.read(1)

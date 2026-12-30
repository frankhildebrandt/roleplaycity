"""Check both baked collections, including all cut combinations, with NumPy and no window."""

from itertools import product

import numpy as np

import underwear_cuts
from tattoo_layers import Part, anchors, joined
from tops_relief import ties
from underwear_mannequin import Mannequin
from wardrobe_assets import ASSETS, Library
from layers_mesh import boundary


BRAS = (*range(2, 17), *range(18, 24))
HALTERS = (11, 21)
BRIEFS = range(2, 19)
LOOSE = (3, 11, 13)
SHIFT_BRAS = range(24, 27)
SHIFT_BRIEFS = range(19, 22)
FACED = {f"briefs{index}" for index in LOOSE}
PANELS = {
    "bra24": {1, 2, 4, 9, 10}, "briefs19": {1, 2, 9, 10},
    "bra25": {1, 2, 11, 13}, "briefs20": {1, 2, 11, 13},
    "bra26": {0, 1, 2, 12, 13}, "briefs21": {0, 1, 2, 12, 13},
    "bra27": {0, 1, 2, 4, 13}, "briefs33": {0, 1, 2, 13},
}
WAISTS = ("waistJeans", "waistDenim", "waistSuit", "waistDenim", "waistDenim", "waistDenim", "waistWork", "waistShorts")
BRIDGES = sorted({"waist", *WAISTS})
SHAPES = tuple(product(np.linspace(-1, 1, 9), np.linspace(-1, 1, 7)))


def atlas(library, parts, body):
    """Cover both sides of the waistband in the journal, including every lower-cut variant."""
    lining = Part(library, "inkLining")
    assert len(lining.faces) == (1516 if body == "male" else 1562)
    assert joined(lining, parts["waist5"]) == 85
    assert joined(lining, parts["legs5"]) == 86
    assert len(border(parts["waist5"], lining, parts["legs5"])) == 98
    lining.check_atlas()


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


def shapes(library, name, part, omitted=()):
    """Check all morphs against the original winding, including the fit under an existing shirt."""
    def normals(points):
        a, b, c = points[part.faces].transpose(1, 0, 2).astype(float)
        return np.cross(b - a, c - a)

    rest = normals(part.points)
    assert np.linalg.norm(rest, axis=1).min() > 1e-10, name
    _, _, targets = library.garment(name)
    required = {"build-decr", "build-incr", "fitness-decr", "fitness-incr"}
    assert required - targets.keys() == set(omitted), name
    fits = ("underShirt", "backEase", "underPoint")
    part.fits = [targets.get(key, np.zeros_like(part.points)) for key in fits]
    for mode in (None, *fits):
        if mode and mode not in targets:
            continue
        base = part.points + targets.get(mode, 0)
        if mode == "underPoint":
            base += targets["backEase"]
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
        part.check_atlas()
        return set()
    assert part.texture == "fabrics.png"
    roles, across = secondary.T
    assert (np.ptp(roles[part.faces], axis=1) == 0).all()
    if name in PANELS:
        assert set(roles) == PANELS[name], name
    else:
        facing = {6} if name in FACED else set()
        assert {0, 2} <= set(roles) - facing <= set(range(5)) and facing <= set(roles)
    assert np.all((across >= 0) & (across <= 1)) and not across[roles != 3].any()
    if 3 in roles:
        lace = across[roles == 3]
        assert lace.min() < 0.04 and lace.max() > 0.96
    return set(roles) - {6}


def studio(stream, base, layers, parts, shoulder):
    """Keep the adhesive panel entirely on the front and every tattoo anchor visible with a slip."""
    _, y, z = parts["bra14"].points.T
    assert z.max() < -0.090 and y.max() < shoulder - 0.065 and y.min() > shoulder - 0.20
    exposed = [Part(base, "skin"), Part(layers, "feet"), parts["arms"]]
    start = stream.tell()
    for torso, i in product(("torso14", "torso17", "torso18"), (4, 5, 6, 14, 15, 16, 17)):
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
    parts = {name: Part(library, name) for name in library.meshes if name not in ("torso17", "inkLining")}
    trims = {name: parts.pop(name) for name in list(parts) if "Trim" in name}
    assert set(trims) == {f"braTrim{index}" for index in HALTERS}
    assert len(parts) == 2 * len(BRAS) + 3 * len(BRIEFS) + 1 + len(BRIDGES) + 1
    atlas(library, parts, body)
    roles = set()
    for name, part in parts.items():
        used = material(library, name, part, body)
        if name == "bra14":
            assert used == {0, 2}
        roles |= used
        shapes(library, name, part)
    assert roles == set(range(5))

    shifts = Library("underwear-shifts-" + body)
    assert len(shifts.meshes) == 2 * len(SHIFT_BRAS) + 3 * len(SHIFT_BRIEFS)
    service = Library("underwear-service-" + body)
    assert set(service.meshes) == {"bra27", "torso27", "briefs33", "waist33", "legs33", "stockingFeet27"}
    for lib in (shifts, service):
        assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
        for name in lib.meshes:
            assert name not in parts
            parts[name] = part = Part(lib, name)
            material(lib, name, part, body)
            if name == "stockingFeet27":
                part.check_shapes()
            else:
                lower_calf = body == "female" and name == "legs19"
                shapes(lib, name, part, ("fitness-decr",) if lower_calf else ())
    bras, briefs = (*BRAS, *SHIFT_BRAS, 27), (*BRIEFS, *SHIFT_BRIEFS, 33)
    head = set(map(tuple, Part(base, "skin").keys))
    feet = [Part(layers, name) for name in ("feet", "ankles")]
    hip = -library.bind[library.joints.index("pelvis"), 13]
    shoulder = -library.bind[library.joints.index("upperarm_r"), 13]
    form = parts["torso17"] = Mannequin(library)
    shapes(library, "torso17", form)
    bridges = [parts[name] for name in BRIDGES]
    form.atlas(parts["arms"], bridges + [parts[f"waist{i}"] for i in briefs])
    form.profile(shoulder)
    studio(stream, base, layers, parts, shoulder)
    necklines(parts, shoulder)
    for name, trim in trims.items():
        shapes(library, name, trim)
        ties(trim, shoulder)
    underwear_cuts.bras(parts, shoulder)
    underwear_cuts.briefs(parts, hip)
    underwear_cuts.shifts(parts, shoulder, hip)
    outline = border(form, parts["arms"])
    tops = [{(b, a) for a, b in outline if a not in head}]
    bare = parts["torsoBare"]
    assert border(bare, parts["arms"]) == outline
    assert joined(bare, parts["arms"]) == 58
    assert all(joined(bare, waist) == 59 for waist in bridges + [parts[f"waist{i}"] for i in briefs])
    assert len(border(bare, parts["arms"], fitted=True)) == 140
    bare.check_atlas()
    bottoms = []
    fitted_waists = [{(b, a) for a, b in border(part, fitted=True)} for part in bridges]
    fitted_form = border(form, parts["arms"], fitted=True)
    assert len(fitted_form) == 140 and all(len(fitted_form & waist) == 58 for waist in fitted_waists)
    for i in bras:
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
    for i in briefs:
        legs, waist = parts[f"legs{i}"], parts[f"waist{i}"]
        lower = border(parts[f"briefs{i}"], legs, waist)
        assert len(border(parts[f"briefs{i}"], legs, waist, fitted=True)) == len(lower)
        if i in LOOSE:
            lower &= border(parts["briefs5"], parts["legs5"], parts["waist5"])
        assert len(lower) == 98
        assert all(joined(legs, foot) == 42 for foot in feet)
        assert not joined(legs, waist)
        bottoms.append({(a, b) for a, b in lower if a[1] > 0.22})
        assert waist.points[:, 1].min() > hip + 0.02
        x, y, _ = legs.points.T
        assert not ((abs(x) < 0.047) & (y > hip - 0.095)).any()
    for top, bottom in product(tops, bottoms):
        assert len(top) == 58 and top == bottom
    assert all(tops[0] <= border(part) for part in bridges)
    print(f"PASS {body} | {len(bras) * len(briefs)} fabric + {len(briefs)} mannequin pairs, "
          "63 shapes, 48 studio anchors, matching seams")


if __name__ == "__main__":
    bodies = ("male", "female")
    original = 11_479_664 + 11_797_760
    assert sum((ASSETS / f"underwear-{body}.glb").stat().st_size for body in bodies) <= original + 12 * 2**20
    with (ASSETS / "ink/regions.bin").open("rb") as stream:
        assert stream.read(8) == b"RPCINK1\n"
        for body in bodies:
            check(body, stream)
        assert not stream.read(1)

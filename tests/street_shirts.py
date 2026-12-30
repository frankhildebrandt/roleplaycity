"""Check the real openings and the matching skin of the shipped street tops on both adult rigs."""

from io import BytesIO
from pathlib import Path
import subprocess
import sys

import numpy as np
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

from bottoms_fit import fitted
from cloth_edges import cuff_motion, facings
from costumes_fit import layouts, poses
from kaje_motion import flex
from separates_fit import combine
from street_jeans import front
from tattoo_layers import Part, joined
from top_openings import rings, turned_hem
from underwear_assets import SHAPES, border, shapes
from underwear_waist import outside, section
from wardrobe_assets import Library, morph


PAIRS = {"Biker": "Shorts", "Lace": "Jeans", "Race": "Ripped", "Frill": "Mini", "Hood": "Low"}
ROLES = {"Biker": {0, 2}, "Lace": {0, 2}, "Race": {0, 1, 2}, "Hood": {0, 1, 2, 4, 5},
         "Frill": {0, 2}, "College": {0, 1, 2, 3, 4}, "Vinyl": {0, 1, 2}}


def islands(part, faces):
    """Count actual pieces of cloth or hardware after welding surface and UV splits."""
    keys, weld = np.unique(part.keys, axis=0, return_inverse=True)
    triangles = weld[faces]
    a, b = triangles.ravel(), np.roll(triangles, 1, axis=1).ravel()
    graph = csr_matrix((np.ones(len(a)), (a, b)), shape=(len(keys), len(keys)))
    _, labels = connected_components(graph, directed=False)
    return [keys[labels == i, :3] for i in np.unique(labels[a])]


def biker(lib, shoulder):
    """A frontal ray must see the skin through the stay and leather above and below it."""
    top = lib.garment("topStreetBiker")
    skin = lib.garment("topTrimStreetBiker")
    for build, fitness in SHAPES:
        cloth, exposed = (morph(p, [0, shoulder, 0], build, fitness)[p[1]] for p in (top, skin))
        for x in (-0.028, 0.028):
            for y in (-0.114, -0.180, -0.232):
                a, b = front(cloth, (x, y)), front(exposed, (x, y))
                assert min(a, b) < -0.08 and (a > b) == (y == -0.180), (build, fitness, x, y)


def lace(lib, top, rims, motion):
    """Match all eight punched holes to closed metal rings and check two independently hanging ends."""
    eyes = Part(lib, "streetLaceEyelets")
    shapes(lib, "streetLaceEyelets", eyes)
    assert not border(eyes)
    facing = {tuple(p[3:]): p[:2] for p in sorted(top.keys, key=lambda row: -row[2])}
    holes = [np.array([facing[tuple(p[3:])] for p in rim]) for rim in rims if np.ptp(rim[:, 0]) < 0.015]
    rings = islands(eyes, eyes.faces)
    assert len(holes) == len(rings) == 8
    for ring in rings:
        centre = ring[:, :2].mean(axis=0)
        edge = min(holes, key=lambda hole: np.linalg.norm(centre - hole.mean(axis=0)))
        radius = np.linalg.norm(edge - centre, axis=1)
        assert 0.0045 < radius.min() <= radius.max() < 0.0058 and np.ptp(ring[:, 0]) > 0.019
    cuff_motion(lib, "topStreetLace", top)
    x = top.points[:, 0]
    for side in (-1, 1):
        assert np.count_nonzero((motion[:, 1] > 45) & (side * x > 0.045) & (side * x < 0.14)) > 20


def vinyl(lib, skirt):
    """Keep the tucked shirt under the full circle of the leather waistband on every build."""
    hip = -lib.bind[lib.joints.index("pelvis"), 12:15]
    top = lib.garment("topStreetVinyl")
    belt = fitted(skirt, "skirt50", "backEase")
    for build, fitness in SHAPES:
        knit, leather = (morph(g, hip, build, fitness)[g[1]] for g in (top, belt))
        for height in (0.034, 0.052):
            gap = outside(section(leather, height)) - outside(section(knit, height))
            assert gap.min() > 0.005, (build, fitness, height, gap.min())


def roll(lib, base, shoulder):
    """Keep the turned collar on the bare neck on every build. Only its hem reaches out over the shoulders."""
    top, skin = lib.garment("topStreetVinyl"), base.garment("skin")
    attrs = lib.meshes["topStreetVinyl"]["primitives"][0]["attributes"]
    trim = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2)[:, 0] == 1
    collar = trim & (top[0][:, 1] > shoulder + 0.095) & (abs(top[0][:, 0]) < 0.12)
    for build, fitness in SHAPES:
        knit, neck = (morph(g, [0, shoulder, 0], build, fitness) for g in (top, skin))
        gap = np.percentile(cKDTree(neck).query(knit[collar])[0], 90)
        assert gap < 0.014, (build, fitness, gap)


def details(lib, cut, part, shoulder, hip):
    """Check independent sleeves, lining, folded edges, the cap opening and the raised sweater vest."""
    name = "topStreet" + cut
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    role = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2)[:, 0]
    assert set(role) == ROLES[cut] and not np.ptp(role[part.faces], axis=1).any(), cut
    assert np.ptp(part.uv, axis=0).min() > 0.25
    rims = list(rings(part, {a for a, _ in border(part)}))
    if cut == "Vinyl":
        assert len(rims) == 4 and "_DRAPE" not in attrs
        assert part.points[role == 1, 1].max() > shoulder + 0.095
        for side in ("r", "l"):
            wrist = -lib.bind[lib.joints.index("hand_" + side), 12:15]
            assert min(np.linalg.norm(r[:, :3].mean(axis=0) - wrist) for r in rims) < 0.022
        return
    if cut == "Race":
        assert len(rims) == 6 and len(islands(part, part.faces)) == 3
        stripes = islands(part, part.faces[role[part.faces[:, 0]] == 1])
        for sign in (-1, 1):
            assert sum(sign * line[:, 0].mean() > 0.16 for line in stripes) == 8
        return
    motion = lib.read(attrs["_DRAPE"]).reshape(-1, 3)
    y = part.points[:, 1]
    assert not motion[y > shoulder - 0.06].any()
    if cut == "Lace":
        lace(lib, part, rims, motion)
    elif cut == "Hood":
        assert (y[role == 5] > shoulder + 0.21).any() and y.max() > shoulder + 0.38
        assert front(part.points[part.faces], [0.006, shoulder + 0.190]) > -0.08
        assert y.min() > hip + 0.047 and motion[:, 1].max() > 18
    else:
        facings(part.keys, motion)
        assert motion[y < y.min() + 0.02, 1].max() > 8
        torso = [ring for ring in rims if abs(ring[:, 0].mean()) < 0.1]
        turned_hem(part, min(torso, key=lambda row: row[:, 1].mean()), minimum=0.001)
        if cut == "Biker":
            biker(lib, shoulder)
        if cut == "Frill":
            assert not motion[y > shoulder - 0.24].any()
        if cut == "College":
            assert 0.121 < y.min() - hip < 0.141
            assert y[role == 0].min() > y.min() + 0.045
            assert y[role == 3].max() > shoulder + 0.06


def outfit(lib, lower, name, cut, top, trim):
    """Check standing and seated coverage with the same recessed waistband as the wardrobe."""
    parts = [top, trim]
    ease = 0.72 if cut == "Biker" else 1
    for suffix in ("", "Boxers", "Legs"):
        if name + suffix not in lower.meshes:
            continue
        bottom = Part(lower, name + suffix)
        targets = lower.garment(name + suffix)[2]
        if "backEase" in targets:
            bottom.keys[:, :3] += ease * targets["backEase"] + (1 - ease) * targets["underShirt"]
        parts.append(bottom)
    if cut == "College":
        assert 0.006 < top.points[:, 1].min() - parts[2].points[:, 1].max() < 0.025
    joined = combine(parts)
    poses(lib, joined.keys.astype(float), joined.faces)


def check(body, motion=None):
    base = Library(body)
    skin = Part(base, "skin")
    denim = Library("street-bottoms-" + body)
    shoulder = -base.bind[base.joints.index("upperarm_r"), 13]
    hip = -base.bind[base.joints.index("pelvis"), 13]
    skirts = Library("skirts-street-" + body)
    for pack, cuts in (("tops", PAIRS), ("college", ("College", "Vinyl"))):
        lib = Library("street-" + pack + "-" + body)
        layouts(lib)
        assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
        for cut in cuts:
            name, inner = "topStreet" + cut, "topTrimStreet" + cut
            top, trim = Part(lib, name), Part(lib, inner)
            for key, part in ((name, top), (inner, trim)):
                shapes(lib, key, part)
                assert np.isfinite(part.keys).all() and np.isfinite(part.uv).all()
            assert joined(trim, skin) == 85 and trim.texture == f"layers-{body}11.jpg"
            trim.check_atlas()
            details(lib, cut, top, shoulder, hip)
            if cut == "Vinyl":
                vinyl(lib, skirts)
                roll(lib, base, shoulder)
                outfit(lib, skirts, "skirt50", cut, top, trim)
            elif cut == "College":
                outfit(lib, skirts, "skirt49", cut, top, trim)
            else:
                outfit(lib, denim, "street" + PAIRS[cut], cut, top, trim)
        if motion:
            for name in lib.meshes:
                flex(lib, name, *motion, None)
    print(f"PASS {body} | 7 tops, 8 eyelets, 16 sleeve stripes, 63 body shapes and seated coverage")


if __name__ == "__main__":
    if len(sys.argv) > 1:
        stream = BytesIO(subprocess.check_output([Path(sys.argv[1]).resolve(), "test", "herrenkontor", "poses"]))
        bones = stream.readline().decode().split()
        data = np.loadtxt(stream, comments="PASS")
        for i, body in enumerate(("male", "female"), 1):
            check(body, (bones, data[data[:, 0] == i, 1:].reshape(80, -1, 3)))
    else:
        for body in ("male", "female"):
            check(body)

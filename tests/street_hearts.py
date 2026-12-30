"""Check the ribbed strap top and the heart jeans of the Glutherz look on both adult rigs."""

from io import BytesIO
from pathlib import Path
import subprocess
import sys

import numpy as np

from bottoms_fit import seated
from bottoms_legs import lining
from costumes_fit import layouts
from kaje_motion import flex
from street_jeans import waistband
from street_shirts import outfit
from tattoo_layers import Part, joined
from top_openings import rings
from underwear_assets import SHAPES, border, shapes
from wardrobe_assets import Library, morph


TOP, SKIN, JEANS = "topStreetRib", "topTrimStreetRib", "streetHearts"


def measured(lib, part, hip, scale):
    """The hearts need metres: the arc grows from the side seam, the depth from the hip to the floor."""
    arc, depth = part.uv.T
    points = part.points
    assert np.allclose(depth, 0.44 * (hip[1] - points[:, 1]) / (440 * scale), atol=2e-4)
    leg = part.faces[(depth[part.faces] > 0).all(axis=1)]
    assert np.ptp(arc[leg], axis=1).max() < 0.15
    side = (np.abs(arc) < 0.004) & (depth > 0.05) & (depth < 0.8)
    for sign in (-1, 1):
        seam = points[side & (sign * points[:, 0] > 0)]
        assert len(seam) > 10 and (np.abs(seam[:, 0]) > 0.12).all()
    assert (points[(arc < -0.06) & (arc > -0.12), 2] < points[(arc > 0.06) & (arc < 0.12), 2].mean()).all()


def check(body, motion=None):
    base, lib = Library(body), Library("street-hearts-" + body)
    layouts(lib)
    assert set(lib.meshes) == {TOP, SKIN, JEANS}
    assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
    shoulder = -base.bind[base.joints.index("upperarm_r"), 13]
    hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
    scale = (hip[1] + base.bind[base.joints.index("calf_r"), 13]) / 440
    top, trim, jeans = (Part(lib, name) for name in (TOP, SKIN, JEANS))
    for name, part in ((TOP, top), (SKIN, trim), (JEANS, jeans)):
        shapes(lib, name, part)
        assert np.isfinite(part.keys).all() and np.isfinite(part.uv).all()

    # Four openings: neck, both arms and the hem. The straps leave the shoulders bare.
    assert joined(trim, Part(base, "skin")) == 85 and trim.texture == f"layers-{body}11.jpg"
    trim.check_atlas()
    assert len(list(rings(top, {a for a, _ in border(top)}))) == 4
    # The cloth spans the breastbone, so its free front edge starts just off the skin instead of being sewn to it.
    x, y, z = top.points.T
    middle = (abs(x) < 0.03) & (z < -0.05) & (y > shoulder - 0.09)
    edge = top.points[middle][np.argsort(-y[middle])[:4]]
    assert not {tuple(p) for p in edge} & {tuple(p) for p in trim.points}
    assert 0.09 < top.points[:, 1].min() - hip[1] < 0.13

    attrs = lib.meshes[JEANS]["primitives"][0]["attributes"]
    roles = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2)[:, 0]
    assert jeans.texture == "fabrics.png" and set(roles) == {0, 1, 2, 4, 6}
    assert not np.ptp(roles[jeans.faces], axis=1).any()
    travel = lib.read(attrs["_DRAPE"]).reshape(-1, 3)
    assert not travel[jeans.points[:, 1] > hip[1]].any()
    for sign in (-1, 1):
        assert (travel[sign * jeans.points[:, 0] > 0, 1] > 0).sum() > 50
    measured(lib, jeans, hip, scale)
    lining(lib, JEANS, jeans, None)
    jacket = seated(base, "upper3", base.garment("upper3"))
    waistband(lib, JEANS, hip, Library("tops-" + body).garment("topTrim5"), jacket)
    outfit(lib, lib, JEANS, "Rib", top, trim)

    # A band of skin stays free between the hem and the waistband on every build.
    for build, fitness in SHAPES:
        hem = morph(lib.garment(TOP), hip, build, fitness)[:, 1].min()
        band = morph(lib.garment(JEANS), hip, build, fitness)[:, 1].max()
        assert hem - band > 0.010, (build, fitness, hem - band)
    if motion:
        for name in lib.meshes:
            flex(lib, name, *motion, None)
    print(f"PASS {body} | ribbed top, heart jeans, {len(SHAPES)} body shapes, measured cloth and seated coverage")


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

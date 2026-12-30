"""Verify the shipped nightlife meshes and the boundary with the shared underlayer."""

import numpy as np

from cloth_edges import cuff_motion, dress_hem, one_loop
from costumes_fit import SHAPES, envelope, layouts, poses
from tattoo_layers import Part, joined
from torso_fit import Mesh, closing, openings
from underwear_assets import border
from wardrobe_assets import Library


CUTS = (25, *range(38, 48))


def fabric(library, cut, dress, hip, knee):
    """Keep the two negated pivots exact, and reserve the hem role for the narrow return."""
    mesh = library.meshes[f"dress{cut}"]
    attrs = mesh["primitives"][0]["attributes"]
    assert set(mesh["extras"]["targetNames"]) == set(SHAPES)
    assert dress.texture == "fabrics.png" and np.all(dress.uv == [-hip, -knee])
    normal = library.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.allclose(np.linalg.norm(normal, axis=1), 1)
    role, shade = library.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    assert {0, 7} <= set(role) <= {0, 1, 2, 4, 5, 6, 7}
    assert (6 in role) == (cut == 25)
    assert not np.ptp(role[dress.faces], axis=1).any()
    assert (5 in role) == (cut in (38, 47))
    assert not shade[role != 5].any() and np.all((0 <= shade) & (shade <= 1))
    if 5 in role:
        assert np.ptp(shade[role == 5]) > 0.06
    turn = dress.points[dress.faces[role[dress.faces[:, 0]] == 7]]
    assert np.ptp(turn[:, :, 0], axis=1).max() < 0.11, "Hem spans the legs"


def hem(edges, hip, cut):
    """One uninterrupted loop runs down and up the two sides of the walking slit."""
    one_loop(edges)
    rim = np.array([a for a, _ in edges])
    assert len(rim) >= 48 and rim[:, 1].max() < hip
    assert np.ptp(rim[:, 0]) > 0.35 and np.ptp(rim[:, 2]) > 0.22
    if cut == 46:
        assert np.ptp(rim[:, 1]) > 0.45 and len(rim) > 70


def pattern(library, cut, shoulder, trim, dress, opening):
    """Measure the real front opening and check the cutouts and the concert sleeves."""
    neutral = Mesh(library, f"dress{cut}", shapes=np.zeros((1, 2)))
    depth = closing(neutral, shoulder)
    assert (depth > 0.06) == (opening > 0)
    assert not opening or abs(depth - opening) < 0.005
    x, y, z = trim.points.T
    side = (x > -0.12) & (x < -0.045) & (z < -0.045)
    assert np.any(side & (shoulder - y > 0.2) & (shoulder - y < 0.26)) == (cut == 40)
    if cut == 39:
        assert np.count_nonzero((abs(x) < 0.07) & (z > 0) & (shoulder - y > 0.2)) > 40
    if cut == 25:
        cuff_motion(library, "dress25", dress)
        collar = {tuple(p[3:]): p[:3] for p in trim.keys if abs(p[0]) < 0.13}
        gaps = [np.linalg.norm(p[:3] - collar[tuple(p[3:])]) for p in dress.keys if tuple(p[3:]) in collar]
        assert 0.003 < max(gaps) < 0.006
        assert np.ptp(dress.points[:, 0]) > 0.67
        assert np.ptp(dress.points[abs(dress.points[:, 1] - shoulder + 0.30) < 0.035, 0]) > 0.36


def check(body):
    base, layers = Library(body), Library("layers-" + body)
    shared, library = Library("dresses-" + body), Library("nightlife-" + body)
    assert base.joints == library.joints and np.array_equal(base.bind, library.bind)
    assert set(library.meshes) == {name + str(n) for n in CUTS for name in ("dress", "dressTrim")}
    layouts(library)
    shoulder, hip, knee = [-base.bind[base.joints.index(j), 13] for j in ("upperarm_r", "thigh_r", "calf_r")]
    start, end = (-base.bind[base.joints.index(j), 12:15] for j in ("upperarm_r", "lowerarm_r"))
    expected = border(Part(layers, "sportSkin"), Part(layers, "sport"))
    shorts, legs = Part(shared, "danceShorts"), Part(shared, "dressLegs")
    lower = border(shorts, legs)
    head, depths = Part(base, "skin"), openings("nightlife")
    assert set(depths) == set(CUTS)
    for cut in CUTS:
        dress, trim = [Part(library, name + str(cut)) for name in ("dress", "dressTrim")]
        outer = border(dress, trim)
        assert expected <= outer | lower and not outer & lower
        assert joined(trim, head) == 85 and trim.texture == legs.texture
        trim.check_atlas()
        fabric(library, cut, dress, hip, knee)
        vertices, faces, holes = envelope((dress, trim))
        edges = dress_hem(outer, expected, holes, hip, (end - start, (-1, 1), 0.008) if cut == 25 else None)
        hem(edges, hip, cut)
        pattern(library, cut, shoulder, trim, dress, depths[cut])
        for part in (dress, trim):
            assert np.isfinite(part.keys).all() and (part.keys[:, 7:11] >= 0).all()
            part.check_shapes()
        poses(library, np.vstack((vertices, shorts.keys)), np.vstack((faces, shorts.faces + len(vertices))))
    print(f"PASS {body} | 11 cuts, open hems, shared shorts, 63 shapes standing and seated")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig)

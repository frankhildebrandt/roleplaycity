"""Check the shipped bridal collection and its interfaces with the shared legs and opaque shorts."""

from dataclasses import replace

import numpy as np

from cloth_edges import dress_hem
from costumes_fit import SHAPES, envelope, layouts, poses
from dress_sleeves import sleeve, tucked
from tattoo_layers import Part, joined
from underwear_assets import border
from wardrobe_assets import ASSETS, Library

from bridal.build import BODICES, CUTS

ORNAMENTS = {35, 48, 49, 50, 51, 52, 55}



def material(library, name, gown, hip, knee):
    """Check the drape pivots, lace coordinate, dyeable ground and narrow turned hem."""
    mesh = library.meshes[name]
    assert set(mesh["extras"]["targetNames"]) == set(SHAPES)
    attrs = mesh["primitives"][0]["attributes"]
    normals = library.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.isfinite(gown.keys).all() and np.allclose(np.linalg.norm(normals, axis=1), 1)
    assert np.allclose(gown.uv, [-hip, -knee]) and gown.texture == "fabrics.png"
    role, across = library.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    assert {0, 7} <= set(role) <= {0, 1, 2, 3, 4, 7}
    assert not np.ptp(role[gown.faces], axis=1).any()
    assert set(across) <= {0, 1} and not across[role != 3].any()
    if 3 in role:
        assert set(across[role == 3]) == {0, 1}
    lip = gown.points[gown.faces[role[gown.faces[:, 0]] == 7]]
    assert np.ptp(lip[:, :, 0], axis=1).max() < 0.11, name
    edges = np.linalg.norm(lip - np.roll(lip, 1, axis=1), axis=2)
    assert edges.min(axis=1).max() < 0.016, "Panel spans the opening"


def ornament(cut, gown, piece, shoulder):
    """The sculpted piece stands clear of the body. The gown left under a jacket stays close to it."""
    piece.check_shapes()
    assert gown.points[:, 1].max() < shoulder + 0.16
    torso = gown.points[gown.points[:, 1] > shoulder - 0.23]
    assert torso[:, 2].max() < 0.13 and torso[:, 2].min() > -0.22
    if cut in (35, 48, 49, 50, 51):
        assert piece.points[:, 1].max() > shoulder + 0.29
    if cut == 55:
        assert np.ptp(piece.points[piece.points[:, 1] > shoulder - 0.034, 0]) > 0.90


def silhouette(cut, gown, skin, shoulder, hip, rim):
    """Measure the actual skin seams independently from the raised ornaments."""
    shared = set(map(tuple, gown.keys)) & set(map(tuple, skin.keys))
    x, y, z = np.array(list(shared))[:, :3].T
    if cut in (30, 48, 50, 53):
        assert y.max() < shoulder - 0.04, "A strap covers the shoulder"
    if cut == 27:
        centre = y[(abs(x) < 0.030) & (z < -0.065)]
        assert centre.min() > shoulder - 0.024 and np.ptp(centre) < 0.01
    if cut == 31:
        assert y[(abs(x) < 0.025) & (z > 0.01)].min() < shoulder - 0.26
    if cut == 54:
        crossing = y[(abs(x) < 0.030) & (z > 0.01)]
        assert np.ptp(crossing) > 0.15
    if cut in (32, 34):
        cap = gown.points[gown.points[:, 1] > shoulder - 0.034]
        assert np.ptp(cap[:, 0]) > 0.59
    if cut in (36, 37):
        assert rim[:, 1].min() > hip * 0.69
    if cut in (31, 35, 48, 50, 54):
        assert np.ptp(rim[:, 1]) > 0.33


def check(body):
    base, layers = Library(body), Library("layers-" + body)
    main, bridal = Library("dresses-" + body), Library("bridal-" + body)
    layouts(bridal)
    assert bridal.joints == base.joints and np.array_equal(bridal.bind, base.bind)
    names = {f"{prefix}{n}" for prefix in ("dress", "dressTrim") for n in CUTS}
    assert set(bridal.meshes) == names | {f"dressOrnament{n}" for n in ORNAMENTS}
    head = Part(base, "skin")
    hip, knee, shoulder = (-base.bind[base.joints.index(joint), 13]
                           for joint in ("thigh_r", "calf_r", "upperarm_r"))
    expected = border(Part(layers, "sportSkin"), Part(layers, "sport"))
    shorts, legs = Part(main, "danceShorts"), Part(main, "dressLegs")
    inner = border(shorts, legs)
    patterns = set()
    for cut in CUTS:
        name = f"dress{cut}"
        gown, skin = Part(bridal, name), Part(bridal, f"dressTrim{cut}")
        material(bridal, name, gown, hip, knee)
        outer = border(gown, skin)
        assert expected <= outer | inner and not outer & inner
        vertices, faces, openings = envelope((gown, skin))
        style = BODICES.get(CUTS[cut].style, CUTS[cut].style)
        arm = sleeve(bridal, name, gown, replace(CUTS[cut], style=style))
        rim = np.array([a for a, _ in dress_hem(outer, expected, openings, hip, arm)])
        assert len(rim) >= 48 and rim[:, 1].max() < hip
        assert np.ptp(rim[:, 0]) > 0.35 and np.ptp(rim[:, 2]) > 0.22
        patterns.add(tuple(sorted(map(tuple, rim[:, :3]))))
        if cut in ORNAMENTS:
            ornament(cut, gown, Part(bridal, f"dressOrnament{cut}"), shoulder)
        silhouette(cut, gown, skin, shoulder, hip, rim)
        assert joined(skin, head) == 85
        if cut in (27, 49):
            tucked(bridal, skin, CUTS[cut])
        skin.check_atlas()
        skin.check_shapes()
        gown.check_shapes()
        poses(bridal, np.vstack((vertices, shorts.keys)), np.vstack((faces, shorts.faces + len(vertices))))
    assert len(patterns) == len(CUTS), "Two dresses have the same hem"


if __name__ == "__main__":
    bodies = ("female", "male")
    assert sum((ASSETS / f"bridal-{body}.glb").stat().st_size for body in bodies) <= 26 * 2**20
    for body in bodies:
        check(body)
    print("PASS bridal | 20 open hems on both rigs, skin seams, atlas, 63 shapes and seated coverage")

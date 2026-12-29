"""Validate the shipped sleeves, cuffs and articulated hands without the source character files."""

from itertools import product

import numpy as np

from tattoo_layers import Part
from wardrobe_assets import ASSETS, Library
from dresses.shell import loops

FINGERS = ("thumb", "index", "middle", "ring", "pinky")


def full_glove(library, original, side, sign):
    """The remaining classic hand must still have its exact corners, UVs and morphs."""
    glove = Part(library, "armGlove" + side)
    source = Part(original, "gloves")
    faces = source.faces[(source.points[source.faces, 0] * sign > 0).all(axis=1)]
    ids, index = np.unique(faces, return_inverse=True)
    np.testing.assert_array_equal(index.reshape(-1, 3), glove.faces)
    np.testing.assert_array_equal(source.uv[ids], glove.uv)
    np.testing.assert_allclose(source.keys[ids], glove.keys, atol=1e-7, rtol=0)
    base, = original.meshes["gloves"]["primitives"]
    part, = library.meshes["armGlove" + side]["primitives"]
    for a, b in zip([base["attributes"], *base["targets"]], [part["attributes"], *part["targets"]], strict=True):
        expected = original.read(a["NORMAL"]).reshape(-1, 3)[ids]
        np.testing.assert_array_equal(expected, library.read(b["NORMAL"]).reshape(-1, 3))


def fingers(library, glove, side):
    """Flex each phalanx independently around its own pivot, including the end of the thumb."""
    for finger, link in product(FINGERS, range(1, 4)):
        name = f"{finger}_0{link}_{side}"
        joint = library.joints.index(name)
        weight = (glove.keys[:, 7:11] * (glove.keys[:, 3:7] == joint)).sum(axis=1)
        radius = glove.points + library.bind[joint, 12:15]
        rotated = np.column_stack((radius[:, 1], -radius[:, 0], radius[:, 2]))
        travel = np.linalg.norm(rotated - radius, axis=1) * weight
        assert np.count_nonzero(travel > 0.003) >= 5, name


def check(library, name, sign, side):
    piece = Part(library, name)
    assert np.isfinite(piece.keys).all() and np.isfinite(piece.uv).all()
    assert (piece.points[:, 0] * sign > 0).all()
    assert np.all(piece.keys[:, 7:11] >= 0)
    piece.check_shapes()
    keys, weld = np.unique(piece.keys, axis=0, return_inverse=True)
    rims = list(loops(weld.ravel()[piece.faces]))
    if name.startswith("armOpen"):
        expected = {"lowerarm", *FINGERS}
        at = {library.joints[int(keys[ring[0], 3])].split("_")[0] for ring in rims}
        assert len(rims) == 6 and at == expected
    elif name.startswith("armGlove"):
        assert len(rims) == 1
        fingers(library, piece, side)
    else:
        assert len(rims) >= 2
        assert piece.texture == "fabrics.png"
        attrs = library.meshes[name]["primitives"][0]["attributes"]
        role, lace = library.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
        assert np.isin(role, range(5)).all() and np.all((0 <= lace) & (lace <= 1))
        assert np.all(np.ptp(role[piece.faces], axis=1) == 0)
    return piece


def rig(body):
    library, original = Library("armwear-" + body), Library("layers-" + body)
    quarter = Library("armwear-quarter-" + body)
    for parts in (library, quarter):
        assert parts.joints == original.joints and np.array_equal(parts.bind, original.bind)
    assert len(library.meshes) == 36 and len(quarter.meshes) == 10
    for side, sign in (("L", -1), ("R", 1)):
        full_glove(library, original, side, sign)
        check(library, "armGlove" + side, sign, side.lower())
        check(library, "armOpen" + side, sign, side.lower())
        cuts = [check(library, f"armwear{i}{side}", sign, side.lower()) for i in range(2, 18)]
        cuts.extend(check(quarter, f"armwear{i}{side}", sign, side.lower()) for i in range(18, 23))
        spans = [np.ptp(piece.points[:, 1]) for piece in cuts]
        assert min(spans) < 0.11 and max(spans) > 0.30
        assert len({piece.points.tobytes() for piece in cuts}) == 21


if __name__ == "__main__":
    size = extra = 0
    for body in ("male", "female"):
        rig(body)
        size += (ASSETS / f"armwear-{body}.glb").stat().st_size
        extra += (ASSETS / f"armwear-quarter-{body}.glb").stat().st_size
    assert size < 10 * 2**20 and extra < 4 * 2**20
    print(f"PASS armwear | 92 parts x 63 shapes, 60 phalanges, 4 open hands, {(size + extra) / 2**20:.2f} MiB")

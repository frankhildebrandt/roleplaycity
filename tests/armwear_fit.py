"""Validate the shipped sleeves, cuffs and articulated hands without the source character files."""

from itertools import product

import numpy as np

from tattoo_layers import Part
from wardrobe_assets import ASSETS, Library
from dresses.shell import loops

TIERS = {44: 6, 47: 6, 57: 17, 62: 4}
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


def tiers(keys, distance, rims, count):
    """Let overlapping tiers move apart while each turned edge follows its own cloth."""
    assert len(rims) == count and distance.min() == 0
    assert any(not distance[rim].any() for rim in rims) and max(distance[rim].max() for rim in rims) > 1.5
    for ring in rims:
        for i in ring[distance[ring] > 0]:
            gap = np.linalg.norm(keys[:, :3] - keys[i, :3], axis=1)
            ply = (keys[:, 3:] == keys[i, 3:]).all(axis=1) & (gap > 0) & (gap < 0.0032)
            assert ply.any() and (distance[ply] == distance[i]).any()


def folds(library, name, piece, rims):
    """Keep wristbands pinned. Both plies of every loose tier follow the same forearm."""
    attrs = library.meshes[name]["primitives"][0]["attributes"]
    cut, side = int(name[7:-1]), name[-1].lower()
    if cut not in (9, 12, 13, 14, 17, *TIERS):
        assert "_DRAPE" not in attrs
        return
    axis = library.bind[library.joints.index("lowerarm_" + side), 12:15]
    axis = axis - library.bind[library.joints.index("hand_" + side), 12:15]
    axis /= np.linalg.norm(axis)
    travel = library.read(attrs["_DRAPE"]).reshape(-1, 3).astype(float)
    moving = travel[:, 1] > 0
    travel[moving] = (travel[moving] - [128, 0, 128]) * [0.25, -0.25, 0.25]
    assert 0 < moving.sum() < len(travel) and np.linalg.norm(np.cross(travel, axis), axis=1).max() < 0.23
    keys, first = np.unique(piece.keys, axis=0, return_index=True)
    distance = travel[first] @ axis
    if cut in TIERS:
        tiers(keys, distance, rims, TIERS[cut])
        return
    _, first, groups = np.unique(piece.keys[:, 3:], axis=0, return_index=True, return_inverse=True)
    assert np.array_equal(travel[first][groups], travel)
    assert distance.min() == 0 and 1.5 < distance.max() < 16
    free = []
    for rim in rims:
        p = keys[rim, :3]
        area = np.cross(p, np.roll(p, -1, axis=0)).sum(axis=0) @ axis
        if area > 0 or cut in (12, 14):
            assert not distance[rim].any()
        else:
            assert distance[rim].min() > 2
            free.append(distance[rim].mean())
    assert len(rims) == (6 if cut == 17 else 2)
    if cut == 17:
        assert np.allclose(sorted(free), [5, 7, 9], atol=0.25)
    elif cut in (9, 13):
        assert len(free) == 1


def check(library, name, sign, side):
    piece = Part(library, name)
    assert np.isfinite(piece.keys).all() and np.isfinite(piece.uv).all()
    assert (piece.points[:, 0] * sign > 0).all()
    assert np.all(piece.keys[:, 7:11] >= 0)
    piece.check_shapes()
    keys, weld = np.unique(piece.keys, axis=0, return_inverse=True)
    rims = list(loops(weld.ravel()[piece.faces]))
    if name.startswith(("armOpen", "galaOpen", "washOpen", "faustwerkOpen")):
        expected = {"lowerarm", *FINGERS}
        at = {library.joints[int(keys[ring[0], 3])].split("_")[0] for ring in rims}
        assert len(rims) == 6 and at == expected
    elif name.startswith(("armGlove", "galaGlove", "washGlove", "faustwerkGlove")):
        assert len(rims) == 1
        assert all(library.joints[int(keys[i, 3])] == "lowerarm_" + side for i in rims[0])
        fingers(library, piece, side)
    elif name.startswith("boxGlove"):
        assert not rims and piece.uv[:, 0].min() > -0.75
        bones = {library.joints[int(i)] for i in piece.keys[:, 3:7][piece.keys[:, 7:11] > 0]}
        assert bones == {"hand_" + side, "lowerarm_" + side}
    else:
        assert len(rims) >= 2
        folds(library, name, piece, rims)
    if not name.startswith("armGlove"):
        assert piece.texture == "fabrics.png"
        attrs = library.meshes[name]["primitives"][0]["attributes"]
        role, lace = library.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
        expected = set(range(5))
        if name.startswith(("washGlove", "faustwerkGlove")):
            expected.add(13)
            tips = {library.joints[int(i)] for i in piece.keys[role == 13, 3]}
            assert {f"{finger}_03_{side}" for finger in FINGERS} <= tips
        if name.startswith("armwear32"):
            assert {12, 13} <= set(role)
            expected.update((12, 13))
        if name.startswith("armwear33"):
            assert 13 in role
            expected.add(13)
        if name.startswith(("boxGlove", "armwear34")):
            assert {0, 4, 6} <= set(role)
            expected.add(6)
        assert set(role) <= expected and np.all((0 <= lace) & (lace <= 1))
        assert np.all(np.ptp(role[piece.faces], axis=1) == 0)
    return piece


def gloves(library, prefix, ids, side, sign):
    """Measure reach along the actual bones, including the overlap at the wrist."""
    def pivot(name):
        joint = library.joints.index(name + "_" + side.lower())
        return -library.bind[joint, 12:15]

    def reach(piece, start, end):
        return (piece.points - end) @ (end - start) / np.linalg.norm(end - start)

    shoulder, elbow, wrist = map(pivot, ("upperarm", "lowerarm", "hand"))
    hands = [check(library, prefix + name + side, sign, side.lower()) for name in ("Glove", "Open")]
    glove_start = max(reach(hand, elbow, wrist).min() for hand in hands)
    cuts = [check(library, f"armwear{i}{side}", sign, side.lower()) for i in ids]
    for i, cut in enumerate(cuts):
        forearm = reach(cut, elbow, wrist)
        assert glove_start + 0.010 < forearm.max() < -0.010
        if prefix == "wash":
            assert -0.190 < forearm.min() < -0.120
        elif prefix == "faustwerk":
            length = (0.565, 0.38)[i] * np.linalg.norm(wrist - elbow)
            assert abs(forearm.min() + length) < 0.002
        elif i % 3 == 0:
            assert -0.090 < forearm.min() < -0.060
        elif i % 3 == 1:
            assert 0.005 < forearm.min() + np.linalg.norm(wrist - elbow) < 0.045
        else:
            assert -0.170 < reach(cut, shoulder, elbow).min() < -0.135
    return cuts


def rig(body):
    library, original = Library("armwear-" + body), Library("layers-" + body)
    quarter = Library("armwear-quarter-" + body)
    gala = Library("armwear-gala-" + body)
    wash = Library("armwear-wash-" + body)
    deck = Library("armwear-faustwerk-" + body)
    klint = Library("armwear-klint-" + body)
    assert len(klint.meshes) == 48
    for parts in (library, quarter, gala, wash, deck, klint):
        assert parts.joints == original.joints and np.array_equal(parts.bind, original.bind)
    assert len(library.meshes) == 36 and len(quarter.meshes) == 10 and len(gala.meshes) == 22
    assert len(wash.meshes) == 6 and len(deck.meshes) == 10
    for side, sign in (("L", -1), ("R", 1)):
        full_glove(library, original, side, sign)
        check(library, "armGlove" + side, sign, side.lower())
        check(library, "armOpen" + side, sign, side.lower())
        cuts = [check(library, f"armwear{i}{side}", sign, side.lower()) for i in range(2, 18)]
        cuts.extend(check(quarter, f"armwear{i}{side}", sign, side.lower()) for i in range(18, 23))
        cuts.extend(gloves(gala, "gala", range(23, 32), side, sign))
        cuts.extend(gloves(wash, "wash", (32,), side, sign))
        cuts.extend(gloves(deck, "faustwerk", (33, 34), side, sign))
        check(deck, "boxGlove" + side, sign, side.lower())
        cuts.extend(check(klint, f"armwear{i}{side}", sign, side.lower()) for i in range(41, 65))
        spans = [np.ptp(piece.points[:, 1]) for piece in cuts]
        assert min(spans) < 0.11 and max(spans) > 0.30
        assert len({piece.points.tobytes() for piece in cuts}) == 57


if __name__ == "__main__":
    size = extra = gala_size = wash_size = deck_size = 0
    for body in ("male", "female"):
        rig(body)
        size += (ASSETS / f"armwear-{body}.glb").stat().st_size
        extra += (ASSETS / f"armwear-quarter-{body}.glb").stat().st_size
        gala_size += (ASSETS / f"armwear-gala-{body}.glb").stat().st_size
        wash_size += (ASSETS / f"armwear-wash-{body}.glb").stat().st_size
        deck_size += (ASSETS / f"armwear-faustwerk-{body}.glb").stat().st_size
    assert size < 10 * 2**20 and extra < 4 * 2**20 and gala_size < 6 * 2**20
    assert wash_size < 2 * 2**20 and deck_size < 3 * 2**20
    klint = sum((ASSETS / f"armwear-klint-{body}.glb").stat().st_size for body in ("male", "female"))
    total = size + extra + gala_size + wash_size + deck_size + klint
    print(f"PASS armwear | 264 parts x 63 shapes, 240 phalanges, 16 open hands, {total / 2**20:.2f} MiB")

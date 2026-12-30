"""Check the openings and independent skin of the shipped garments."""

import numpy as np


def one_loop(edges, minimum=16):
    """Follow a single unbranched opening and reject fragmented or extra rims."""
    loop = dict(edges)
    assert len(loop) == len(edges) and len(loop) >= minimum
    start = current = next(iter(loop))
    while current in loop:
        current = loop.pop(current)
    assert current == start and not loop


def open_cuffs(edges, lining, axis, *, sides=(-1, 1), clearance=0.008):
    """Keep the limb inside each free cuff for at least 3 cm along its axis."""
    for sign in sides:
        side = {(a, b) for a, b in edges if sign * a[0] > 0}
        cuff = {(a, b) for a, b in side if a in lining}
        limb = side - cuff
        one_loop(cuff, minimum=12)
        one_loop(limb)
        cloth = np.array([a[:3] for a, _ in cuff])
        skin = np.array([a[:3] for a, _ in limb])
        overlap = cloth.mean(axis=0) - skin.mean(axis=0)
        assert 0.030 < overlap @ (axis * [sign, 1, 1]) / np.linalg.norm(axis) < 0.120
        assert np.ptp(cloth[:, 2]) > np.ptp(skin[:, 2]) + clearance


def facings(keys, travel):
    """Match the rim, fold and lining by their identical skin and morph weights."""
    groups = {}
    for row, vector in zip(keys, travel, strict=True):
        by_position = groups.setdefault(tuple(row[3:]), {})
        assert by_position.setdefault(tuple(row[:3]), tuple(vector)) == tuple(vector)
    moving = [rows.values() for rows in groups.values() if len(rows) >= 3 and any(y for _, y, _ in rows.values())]
    assert len(moving) >= 12 and all(len(set(group)) == 1 for group in moving)


def cuff_motion(library, name, cloth, *, legs=False, sides=(-1, 1), start=0.26):
    """Keep the collar pinned and both loose ends free along the corresponding limb."""
    attrs = library.meshes[name]["primitives"][0]["attributes"]
    x, y, _ = cloth.points.T
    travel = library.read(attrs["_DRAPE"]).reshape(-1, 3).astype(int)
    shoulder = -library.bind[library.joints.index("upperarm_r"), 13]
    assert not travel[(abs(x) < 0.09) & (y > shoulder - 0.08)].any()
    for sign in sides:
        zone = (sign * x > 0) & (y < 0.5) if legs else sign * x > start
        facings(cloth.keys[zone], travel[zone])
        moving = travel[zone & (travel[:, 1] > 0)]
        assert len(moving) >= 12, name
        if legs:
            assert (abs(moving[:, [0, 2]] - 128) < 3).all()
        else:
            assert (sign * (moving[:, 0] - 128) > 0).all()


def open_legs(points, faces, upper=0):
    """Require one turned opening per leg and keep the rest of the garment continuous."""
    edges = np.column_stack((faces.ravel(), np.roll(faces, -1, axis=1).ravel()))
    _, first, counts = np.unique(np.sort(edges, axis=1), axis=0, return_index=True, return_counts=True)
    assert counts.max() == 2
    boundary = edges[first[counts == 1]]
    bottom = points[faces, 1].min()
    low = points[boundary[:, 0], 1] < bottom + 0.025
    assert (~low).sum() == upper and (points[boundary[~low], 1] > 1).all()
    for sign in (-1, 1):
        side = sign * points[:, 0] > 0
        loop = boundary[low & side[boundary[:, 0]]]
        one_loop(loop)
        edge = points[loop[:, 0]]
        lip = points[side & (points[:, 1] < bottom + 0.003)]
        assert edge[:, 1].mean() > bottom + 0.005
        assert (np.ptp(edge[:, [0, 2]], axis=0) > 0.80 * np.ptp(lip[:, [0, 2]], axis=0)).all()


def dress_hem(outer, expected, rim, hip, arm=None):
    """Account for the skirt, the neck and separate arm and sleeve openings on every cut with sleeves."""
    edges = outer - expected
    if arm is None:
        assert len(rim) == len(outer)
        return edges
    axis, sides, clearance = arm
    sleeves = {(a, b) for a, b in edges if a[1] > hip}
    hem = edges - sleeves
    cloth = set(map(tuple, rim))
    open_cuffs(sleeves, cloth, axis, sides=sides, clearance=clearance)
    fixed = {a for a, _ in outer & expected if a[1] > hip}
    neck = {a for a in fixed if abs(a[0]) < 0.1}
    bare = {a for a in fixed - neck if all(side * a[0] < 0 for side in sides)}
    assert len(neck) == 42 and cloth == neck | bare | {a for a, _ in hem} | {a for a, _ in sleeves if a in cloth}
    return hem

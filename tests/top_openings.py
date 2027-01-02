"""Verify the shell, rolled edges and visible underlayer of the shipped shirts."""

from collections import defaultdict

import numpy as np

from tattoo_layers import at_origin, joined
from underwear_assets import border
from dresses.shell import loops, unit


BOUND_WAIST = {5, 6, 7, 8, 30, 37, 42, *range(113, 118), *range(250, 254), *range(255, 263), *range(264, 270)}
OPEN_SLEEVES = {5, 16, 17, 20, 21, 22, 26, 33, 35, 38, 39, 42, 44, 48, 53, 56, 60, 63, 66,
                68, 70, 72, 81, 82, 88, 91, 94, 95, 96, 119, 126, 128, 131, 135, 137, 140, 146, 150, 156,
                157, 161, 164, 165, 166, 172, 175, 176, 178, 181, 183, 186, 188, 189, 193, 195, 198, 199,
                203, 209, 210, 211, 212, 214, 217, 219, 222, 254, 256}


def rings(part, free):
    """Keep only whole independent loops after welding across UV and material boundaries."""
    keys, weld = np.unique(part.keys, axis=0, return_inverse=True)
    for rim in loops(weld[part.faces]):
        edge = keys[rim]
        if tuple(edge[0]) in free:
            assert all(tuple(p) in free for p in edge)
            yield edge


def turn(rim, groups):
    """Keep the thin lip and its facing on the same bones, body morphs and drape trajectory."""
    roll = np.asarray([groups[tuple(row[3:])] for row in rim])
    assert roll.shape[1] == 3 and not np.ptp(roll[:, :, -3:], axis=1).any()
    points = roll[:, :, :3]
    distinct = np.any(points != rim[:, None, :3], axis=2)
    first, second = points[distinct].reshape(-1, 2, 3).transpose(1, 0, 2)
    gauge = np.linalg.norm(first - second, axis=1)
    length = np.linalg.norm(rim[:, :3] - (first + second) / 2, axis=1)
    assert 0.0009 < gauge.min() <= gauge.max() < 0.0021
    assert 0.004 < length.min() <= length.max() < 0.012


def turned_hem(part, rim, *, minimum=0):
    """Cast a short ray from each point of the facing to the outer fabric, excluding the fold itself."""
    edge = set(map(tuple, rim))
    inner = np.array([tuple(row) in edge for row in part.keys])
    cover = part.points[part.faces[~inner[part.faces].any(axis=1)]]
    low, high = cover[:, :, 1].min(axis=1), cover[:, :, 1].max(axis=1)
    for x, y, z in rim[:, :3]:
        radius = unit(np.array([x, 0, z + 0.032]))
        delta = cover[(low <= y) & (high >= y)] - [x, y, z]
        across = delta @ [radius[2], 0, -radius[0]]
        hit, bary = at_origin(np.stack((across, delta[:, :, 1]), axis=2))
        gap = (delta[hit] @ radius * bary).sum(axis=1)
        assert ((gap > minimum) & (gap < 0.035)).any(), (x, y, z, gap)


def check_join(lib, cloth, trim, head, top=None):
    """Account for every free boundary, including the independent skin well behind each opening."""
    ends = {a for a, _ in border(cloth, trim)}
    skin = set(map(tuple, head.keys))
    assert joined(head, trim) == 85 and len(ends & skin) == 82, top
    if top is None:
        return
    hip = -lib.bind[lib.joints.index("pelvis"), 13]
    waist = {a for a in ends if abs(a[1] - hip + 0.008) < 1e-6}
    assert len(waist) >= 30, top
    free = ends - skin - waist
    outer, inner = (list(rings(part, free)) for part in (cloth, trim))
    sleeves = 1 if top == 54 else 2 * (top in OPEN_SLEEVES)
    bound = top in BOUND_WAIST or (top in (254, 263) and lib.name.endswith("-female"))
    assert len(outer) == len(inner) == sleeves + (not bound), top
    assert sum(abs(edge[:, 0].mean()) > 0.14 for edge in outer) == sleeves, top
    assert sum(map(len, outer + inner)) == len(free), top
    if not outer:
        return
    attrs = lib.meshes[f"top{top}"]["primitives"][0]["attributes"]
    drape = lib.read(attrs["_DRAPE"]).reshape(-1, 3) if "_DRAPE" in attrs else np.zeros_like(cloth.points)
    groups = defaultdict(list)
    for row in np.unique(np.column_stack((cloth.keys, drape)), axis=0):
        groups[tuple(row[3:-3])].append(row)
    centres = [ring[:, :3].mean(axis=0) for ring in inner]
    for rim in outer:
        turn(rim, groups)
        edge = rim[:, :3]
        centre = edge.mean(axis=0)
        if abs(centre[0]) < 0.14:
            turned_hem(cloth, rim)
        toward = unit(np.cross(edge - centre, np.roll(edge - centre, -1, axis=0)).sum(axis=0))
        under = centres.pop(np.linalg.norm(centres - centre, axis=1).argmin())
        depth = (under - centre) @ toward
        assert depth > 0.016, (top, depth)

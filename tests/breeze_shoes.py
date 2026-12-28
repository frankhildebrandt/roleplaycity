"""Check physical attachment and colour-independent cuts without any modelling data."""

from itertools import combinations
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts/characters"))
from footwear import ACCENT, MAIN, Shoe, breeze, extra, summer
from underwear_waist import section


def touching(left, right):
    """Test overlapping triangle boxes for a separating axis, allowing 0.01 mm at seams."""
    low = left.min(axis=1)[:, None] - right.max(axis=1)
    high = right.min(axis=1) - left.max(axis=1)[:, None]
    i, j = np.where(np.maximum(low, high).max(axis=2) <= 0.01)
    if not len(i):
        return False
    a, b = left[i], right[j]
    first, second = (np.roll(t, 1, axis=1) - t for t in (a, b))
    normals = [np.cross(e[:, 0], e[:, 1])[:, None] for e in (first, second)]
    coplanar = [np.cross(n, e) for n, e in zip(normals, (first, second))]
    crosses = [np.cross(first[:, k:k + 1], second) for k in range(3)]
    axes = np.concatenate(normals + coplanar + crosses, axis=1)
    u, v = (axes @ t.transpose(0, 2, 1) for t in (a, b))
    gap = np.maximum(u.min(axis=2) - v.max(axis=2), v.min(axis=2) - u.max(axis=2))
    return (gap <= 0.01 * np.linalg.norm(axes, axis=2) + 1e-8).all(axis=1).any()


def attached(parts, cut):
    """Every strap, accent and clasp must reach the outsole through touching patches."""
    low = np.array([t.min(axis=(0, 1)) for t in parts])
    high = np.array([t.max(axis=(0, 1)) for t in parts])
    near = (low[:, None] <= high + 0.01).all(axis=2)
    pending, loose = [0], set(range(1, len(parts)))
    while pending and loose:
        i = pending.pop()
        for j in np.flatnonzero(near[i] & near[:, i]):
            if j in loose and touching(parts[i], parts[j]):
                loose.remove(j)
                pending.append(j)
    assert not loose, (cut, "floating patches", loose)


def silhouette(s, parts):
    """Project the upper from above and from the side after removing the slope of the bed."""
    triangles = np.vstack(parts)[:, :, [0, 2, 1]]
    triangles[:, :, 2] -= s.bed(triangles[:, :, 1])
    upper = triangles[triangles[:, :, 2].max(axis=1) > 5]
    rows = []
    for z in np.arange(8, 270, 4):
        edges = section(upper, z).reshape(-1, 2, 3)
        for axis, pixels in ((0, np.arange(-60, 68, 3)), (2, np.arange(6, 175, 3))):
            low, high = np.sort(edges[:, :, axis], axis=1).T
            rows.append(((low <= pixels[:, None]) & (pixels[:, None] <= high)).any(axis=1))
    return np.concatenate(rows)


def check():
    assert list(breeze.CUTS) == list(range(132, 148))
    seen = {}
    for catalogue, cuts in ((summer, summer.CUTS), (extra, (34, 47)), (breeze, breeze.CUTS)):
        for cut in cuts:
            shoe = Shoe()
            catalogue.build(shoe, cut)
            parts = [points[faces] for _, points, faces in shoe.patches]
            seen[cut] = silhouette(shoe, parts)
            if catalogue is breeze:
                assert shoe.open and shoe.shaft == (cut in (143, 147))
                assert 0 <= shoe.heel <= 25 and shoe.style != "stiletto"
                assert {MAIN, ACCENT} <= {role for role, _, _ in shoe.patches}
                attached(parts, cut)
    for a, b in combinations(seen, 2):
        if b in breeze.CUTS:
            difference = np.sum(seen[a] ^ seen[b]) / np.sum(seen[a] | seen[b])
            assert difference > 0.18, (a, b, difference)
    print("PASS Prielklee | 16 distinct open cuts, attached trims and low heels")


if __name__ == "__main__":
    check()

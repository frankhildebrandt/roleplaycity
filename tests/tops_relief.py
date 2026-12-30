"""Measure the shipped fabric in metres, independent of vertex order and material seams."""

import numpy as np

from tattoo_layers import at_origin


def hanging_trim(lib, cut, part, shoulder):
    """Keep the hanging fringe and peplum clear of the wrist. Each ply follows its neighbour."""
    attrs = lib.meshes[f"top{cut}"]["primitives"][0]["attributes"]
    drape = lib.read(attrs["_DRAPE"]).reshape(-1, 3)
    x, y, _ = part.points.T
    low = y < y.min() + 0.024
    assert np.ptp(x[low]) < 0.40 and not drape[y > shoulder - 0.20].any()
    assert drape[low, 1].min() >= 20
    anchors = part.keys[low, 3:]
    paired = np.column_stack((anchors, drape[low]))
    assert len(np.unique(anchors, axis=0)) == len(np.unique(paired, axis=0))


def paired_edges(part, shoulder):
    """Only pair faces with identical joint weights and body offsets through every fit."""
    keys = np.unique(part.keys, axis=0)
    _, groups, count = np.unique(keys[:, 3:], axis=0, return_inverse=True, return_counts=True)
    order = np.argsort(groups)
    pairs = order[count[groups[order]] == 2].reshape(-1, 2)
    first, last = keys[pairs, :3].transpose(1, 0, 2)
    x, y, z = ((first + last) / 2).T
    return x, y - shoulder, z, np.linalg.norm(first - last, axis=1)


def depths(part, point, axis=2):
    """Intersect the actual triangles along the front-back or vertical axis."""
    faces = part.points[part.faces]
    keep, weights = at_origin(np.delete(faces, axis, axis=2) - point)
    return (faces[keep, :, axis] * weights).sum(axis=1)


def ties(part, shoulder):
    """Require two distinct, free ends below the crossed turns and above the open back."""
    x, y, z, gauge = paired_edges(part, shoulder)
    tails = (abs(x) < 0.045) & (z > 0.01) & (y < -0.01) & (y > -0.090)
    assert np.allclose(gauge[tails], 0.0009, atol=1e-6)
    ends = [y[tails & (side * x > 0)].min() for side in (-1, 1)]
    assert max(ends) < -0.04 and abs(ends[1] - ends[0]) > 0.015
    centres = depths(part, [0, shoulder + 0.048])
    turns = centres[centres > 0]
    assert len(turns) >= 5 and 0.005 < np.ptp(turns) < 0.015


def cuffs(part, shoulder):
    """The puff belongs above the narrow cuff on the knotted blouse."""
    x, _, _, gauge = paired_edges(part, shoulder)
    ends = gauge[abs(x) > 0.30]
    assert len(ends) >= 64 and np.allclose(ends, 0.001, atol=1e-6)


def harness(part, shoulder):
    """Check the reinforced shoulder straps on both sides of the harness."""
    x, y, z, gauge = paired_edges(part, shoulder)
    for side in (-1, 1):
        high = (side * x > 0.063) & (y > 0.014) & (abs(z + 0.024) < 0.072)
        assert np.isclose(gauge[high], 0.0017, atol=1e-6).sum() >= 16


def straps(part, skin, shoulder):
    """Measure both shoulder bands and each complete tear including its recessed return."""
    x, y, z, gauge = paired_edges(part, shoulder)
    high = (x > 0.063) & (y > 0.014) & (abs(z + 0.024) < 0.072)
    assert high.sum() >= 32 and np.allclose(gauge[high], 0.001, atol=1e-6)
    span = np.sort(x[high])
    for band in np.split(span, [np.diff(span).argmax() + 1]):
        assert len(band) >= 16
        for depth in (-0.035, -0.025, -0.015):
            point = [band.mean(), depth]
            gap = depths(part, point, 1).max() - depths(skin, point, 1).max()
            assert 0.003 < gap < 0.006
    for level in (0.203, 0.246, 0.289):
        hits = depths(part, [0, shoulder - level])
        assert 0.001 < np.ptp(hits[hits < -0.07]) < 0.003

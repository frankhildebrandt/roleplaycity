"""Measure the shipped fabric in metres, independent of vertex order and material seams."""

import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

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
    """Require a bow at the nape: a pair of loops, a knot and two free ends of different length, each sewn shut."""
    _, welded = np.unique(np.round(part.points, 6), axis=0, return_inverse=True)
    faces = welded.reshape(-1)[part.faces]
    a, b = faces.ravel(), np.roll(faces, -1, axis=1).ravel()
    count, label = connected_components(coo_matrix((np.ones(len(a)), (a, b)), shape=(a.max() + 1,) * 2))
    x, y, z = part.points.T
    y = y - shoulder
    spans = []
    for piece in range(count):
        on = label[welded.reshape(-1)] == piece
        if on.any() and abs(x[on]).max() < 0.055 and z[on].min() > 0 and y[on].max() < 0.085:
            edges = np.sort(np.column_stack((a, b))[label[a] == piece], axis=1)
            assert (np.unique(edges, axis=0, return_counts=True)[1] == 2).all()
            spans.append((x[on].min(), x[on].max(), y[on].min(), y[on].max()))
    assert len(spans) == 4
    low = sorted(bottom for *_, bottom, _ in spans)
    assert max(low[:2]) < -0.02 and low[1] - low[0] > 0.008 and low[2] > 0.035
    assert min(left for left, *_ in spans) < -0.030 and max(right for _, right, *_ in spans) > 0.030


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

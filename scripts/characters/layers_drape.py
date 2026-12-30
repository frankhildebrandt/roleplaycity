"""Bake the free length and hanging direction of each opening in the bind pose."""

import numpy as np
from scipy.spatial import cKDTree
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import dijkstra

from complexion import fade


def inward_axis(points):
    """Use the oriented area of the complete opening, even for an uneven or scalloped rim."""
    axis = np.cross(points, np.roll(points, -1, axis=0)).sum(axis=0)
    return axis / np.linalg.norm(axis)


def release(shell, piece, rim, inward=(0, 1, 0), *, stiffness=1, lining=0.008):
    """Spend only the ease left after a lining. Measure distance over the panel, never across an armpit."""
    points = shell.rows[0][:, :3]
    gap = np.linalg.norm(points - piece.values.get("untucked", piece.points), axis=1)
    ease = np.median(gap[rim]) - lining
    if ease < 0.004:
        return
    faces = shell.faces[0]
    a, b = faces.ravel(), np.roll(faces, -1, axis=1).ravel()
    length = np.linalg.norm(points[a] - points[b], axis=1)
    graph = csr_matrix((length, (a, b)), shape=(len(points), len(points)))
    span = min(0.23, 0.104 + 2.4 * ease)
    distance = dijkstra(graph, directed=False, indices=rim, min_only=True, limit=span)
    travel = np.clip(np.minimum(ease, gap - (lining - 0.003)), 0, 0.056) * (0.54 / stiffness)
    travel *= fade(span, 0, distance)
    if shell.fall is None:
        shell.fall = np.zeros_like(points)
    shell.fall -= travel[:, None] * np.asarray(inward)


def motion(shell, points):
    """Carry trim and facings with the panel. Keep both plies of a flounce on the same trajectory."""
    if shell.fall is None and not shell.flounces:
        return None
    down = np.zeros_like(points)
    if shell.fall is not None:
        n = len(shell.fall)
        down[:n] = shell.fall
        cloth = np.unique(shell.faces[0])
        distance, idx = cKDTree(points[cloth]).query(points[n:], k=4)
        weight = 1 / (0.001**2 + distance**2)
        down[n:] = np.sum(weight[:, :, None] * down[cloth[idx]], axis=1) / weight.sum(axis=1)[:, None]
    for outside, inside in shell.flounces:
        length = points[outside[0], 1] - points[outside, 1]
        down[outside, 1] -= 0.015 * fade(0, 0.145, length)
        down[inside] = down[outside]
    for outside, inside in shell.bindings:
        down[inside] = down[outside]
    return encode(down)


def encode(down):
    """Pack metre vectors in quarter millimetres. Zero pins a vertex and white marks an unmarked mesh."""
    rgb = np.rint(down * [4000, -4000, 4000]) + [128, 0, 128]
    rgb[rgb[:, 1] < 2] = 0
    return np.clip(rgb, 0, 254).astype("u1")

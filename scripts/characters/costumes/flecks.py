"""Fit the giraffe markings to the posed surface of each sleeve and trouser leg."""

from itertools import product

import numpy as np

from dresses.shell import unit
from gltf import normals

from .fabric import ACCENT
from .plush import cap


def sites(shell, spacing, rng):
    """Sample by surface area and keep a small neighbourhood clear around each centre."""
    values, faces = shell.rows[0], shell.faces[0]
    points = values[:, :3]
    normal = normals(points, faces)
    a, b, c = points[faces].transpose(1, 0, 2)
    area = np.linalg.norm(np.cross(b - a, c - a), axis=1)
    count = int(5 * area.sum() / spacing**2)
    candidates = faces[rng.choice(len(faces), count, p=area / area.sum())]
    weights = rng.dirichlet(np.ones(3), size=count)
    samples = np.einsum("ni,nij->nj", weights, points[candidates])
    cells = {}
    around = list(product((-1, 0, 1), repeat=3))
    for sample, face, blend in zip(samples, candidates, weights, strict=True):
        if sample[1] < 0.17:
            continue
        x, y, z = np.floor(sample / spacing).astype(int).tolist()
        near = (cells.get((x + i, y + j, z + k), ()) for i, j, k in around)
        if any(np.dot(sample - p, sample - p) < spacing**2 for group in near for p in group):
            continue
        cells.setdefault((x, y, z), []).append(sample)
        yield blend @ values[face], unit(blend @ normal[face])


def patch(shell, faces, centres, anchor, normal, radius, rng):
    """Project the outline along the local normal. Skip folds with no continuous landing."""
    n = rng.integers(6, 9)
    angle = np.arange(n) * (2 * np.pi / n) + rng.uniform(0, 2 * np.pi)
    xy = np.column_stack((np.cos(angle), np.sin(angle))) * rng.uniform(0.85, 1.14, (n, 1))
    tangent = unit(np.cross(normal, np.eye(3)[np.argmin(abs(normal))]))
    nearby = faces[np.linalg.norm(centres - anchor[:3], axis=1) < 0.090]
    corners = shell.rows[0][nearby]
    uv = (corners[:, :, :3] - anchor[:3]) @ np.stack((tangent, np.cross(normal, tangent))).T
    edges = uv[:, 1:] - uv[:, :1]
    front = np.linalg.det(edges) > 1e-8
    inverse = np.linalg.inv(edges[front])
    for scale in (1, 0.78, 0.6):
        uvw = np.einsum("mni,nij->mnj", radius * scale * xy[:, None] - uv[front, 0], inverse)
        weights = np.concatenate((1 - uvw.sum(axis=2, keepdims=True), uvw), axis=2)
        best = np.argmax(weights.min(axis=2), axis=1)
        chosen = weights[np.arange(n), best]
        if chosen.min() < -1e-6:
            continue
        rim = np.einsum("ni,nij->nj", chosen, corners[front][best])
        if np.max(abs((rim[:, :3] - anchor[:3]) @ normal)) > 0.015:
            continue
        rim[:, :3] += normal * 0.0045
        anchor[:3] += normal * 0.0065
        cap(shell, shell.add(rim), anchor, ACCENT)
        return


def spots(shell):
    """Apply a repeatable pattern that bends with the body instead of rigid flat badges."""
    rng = np.random.default_rng(180)
    faces = shell.faces[0]
    centres = shell.rows[0][faces, :3].mean(axis=1)
    for anchor, normal in sites(shell, 0.077, rng):
        patch(shell, faces, centres, anchor, normal, rng.uniform(0.026, 0.045), rng)

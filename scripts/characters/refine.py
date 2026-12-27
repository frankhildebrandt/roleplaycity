"""Round the head and the hair at the crown without subdividing the rest of the model."""

from copy import copy

import numpy as np

from gltf import normals


def split(corners, start):
    """Share inserted vertices across adjacent triangles, including across UV islands."""
    edges = np.stack((corners, np.roll(corners, -1, axis=1)), axis=-1).reshape(-1, 2)
    pairs, indices, counts = np.unique(np.sort(edges, axis=1), axis=0, return_inverse=True, return_counts=True)
    a, b, c = corners.T
    ab, bc, ca = indices.reshape(-1, 3).T + start
    triangles = np.array([[a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]])
    return pairs, counts, triangles.transpose(0, 2, 1).reshape(-1, 3)


class Subdivision:
    """Keep texture seams independent while sharing edge midpoints for all shape and rig data."""

    def __init__(self, source, positions, height):
        chosen = (positions[source.triangles[:, :, 0], 1] > height).all(axis=1)
        patch = source.triangles[chosen]
        self.pairs, self.counts, self.faces = split(patch[:, :, 0], len(positions))
        seams, _, uv = split(patch[:, :, 1], len(source.uv))
        self.mesh = copy(source)
        self.mesh.triangles = np.concatenate((source.triangles[~chosen], np.stack((self.faces, uv), axis=-1)))
        self.mesh.uv = np.vstack((source.uv, source.uv[seams].mean(axis=1)))

    def extend(self, values):
        return np.vstack((values, values[self.pairs].mean(axis=1)))

    def shapes(self, targets):
        return {key: self.extend(values) for key, values in targets.items()}


def face(body, positions, weights, colors, targets, neck):
    """Use tangent planes at each edge to place its midpoint. Keep the collar boundary straight."""
    patch = Subdivision(body, positions, neck)
    below = (positions[body.smoothing, 1] <= neck).any(axis=1)
    patch.mesh.smoothing = np.vstack((body.smoothing[below], patch.faces))
    a, b = patch.pairs.T
    n = normals(positions, body.smoothing)
    d = positions[b] - positions[a]

    def project(i):
        return n[i] * (n[i] * d).sum(axis=1, keepdims=True)

    points = patch.extend(positions)
    points[len(positions):] += 0.125 * (project(b) - project(a)) * (patch.counts == 2)[:, None]
    patch.mesh.secondary = patch.extend(body.secondary)
    return dict(mesh=patch.mesh, positions=points, weights=patch.extend(weights),
                colors=patch.extend(colors), targets=patch.shapes(targets))


def crown(mesh, positions, weights, targets, center):
    """Blend the top of long01 into a rounded cap with a shallow central parting."""
    patch = Subdivision(mesh, positions, center[1] + 0.015)
    points = patch.extend(positions)
    x, y, z = (points - center).T
    dome = 1 - (x / 0.122)**2 - ((z - 0.004) / 0.144)**2
    height = 0.126 * np.sqrt(np.maximum(0.001, dome)) - 0.0038 * np.exp(-(x / 0.009)**2)
    influence = np.clip((y - 0.048) / 0.043, 0, 1)
    points[:, 1] += 0.84 * influence * np.clip(height - y, -0.008, 0.008)
    return patch.mesh, points, patch.extend(weights), patch.shapes(targets)

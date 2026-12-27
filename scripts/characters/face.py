"""Round the head silhouette without subdividing the rest of each character."""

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


def refine(body, positions, weights, colors, targets, neck):
    """Use tangent planes at each edge to place its midpoint. Keep the collar boundary straight."""
    mesh = copy(body)
    selected = (positions[body.triangles[:, :, 0], 1] > neck).all(axis=1)
    head = body.triangles[selected]
    pairs, counts, triangles = split(head[:, :, 0], len(positions))
    seams, _, uv = split(head[:, :, 1], len(body.uv))
    mesh.triangles = np.concatenate((body.triangles[~selected], np.stack((triangles, uv), axis=-1)))
    mesh.uv = np.vstack((body.uv, body.uv[seams].mean(axis=1)))
    mesh.smoothing = np.vstack((body.smoothing[(positions[body.smoothing, 1] <= neck).any(axis=1)], triangles))

    def extend(values):
        return np.vstack((values, values[pairs].mean(axis=1)))

    a, b = pairs.T
    n = normals(positions, body.smoothing)
    d = positions[b] - positions[a]

    def project(i):
        return n[i] * (n[i] * d).sum(axis=1, keepdims=True)

    points = extend(positions)
    points[len(positions):] += 0.125 * (project(b) - project(a)) * (counts == 2)[:, None]
    mesh.secondary = extend(body.secondary)
    return dict(mesh=mesh, positions=points, weights=extend(weights), colors=extend(colors),
                targets={key: extend(values) for key, values in targets.items()})

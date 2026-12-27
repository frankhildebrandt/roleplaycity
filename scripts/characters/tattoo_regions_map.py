"""Unfold a small piece of the original skin around each design, across UV seams."""

import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components, dijkstra
from scipy.sparse.linalg import spsolve

from gltf import normals
from layers_mesh import boundary
from tattoo_regions_anchors import unit


def graph(faces, points=None):
    a, b = faces.ravel(), np.roll(faces, -1, axis=1).ravel()
    length = np.ones(len(a)) if points is None else np.linalg.norm(points[a] - points[b], axis=1)
    return coo_matrix((length, (a, b)), shape=(faces.max() + 1,) * 2).tocsr()


def component(faces, seed):
    """Keep only faces reachable from the landmark without crossing the back of a limb."""
    _, labels = connected_components(graph(faces), directed=False)
    return labels[faces[:, 0]] == labels[seed]


def outer_skin(uv):
    """Keep the head, body, hands and feet. Ignore the smaller eye and mouth interiors."""
    _, labels = connected_components(graph(uv), directed=False)
    outer = np.argsort(np.bincount(labels))[-6:]
    return np.isin(labels[uv[:, 0]], outer)


def gutters(uv, faces):
    """Pad actual UV cuts by up to three skin texels without crossing into neighbouring islands."""
    i, j = boundary(faces).T
    assert np.array_equal(np.sort(i), np.sort(j)) and len(np.unique(i)) == len(i)
    next_uv = np.full(len(uv), -1)
    next_uv[i] = j
    delta = uv[j] - uv[i]
    perpendicular = unit(delta[:, ::-1] * [-1, 1])
    direction = np.zeros_like(uv)
    direction[i] = perpendicular
    direction[j] += perpendicular
    padded = uv.copy()
    for batch in np.array_split(i, 16):
        diff = uv[batch, None] - uv[i]
        t = np.sum(diff * delta, axis=2) / np.sum(delta**2, axis=1)
        distance = np.linalg.norm(diff - np.clip(t, 0, 1)[:, :, None] * delta, axis=2)
        distance[(batch[:, None] == i) | (batch[:, None] == j)] = np.inf
        width = np.minimum(3 / 2048, 0.44 * distance.min(axis=1))
        padded[batch] += unit(direction[batch]) * width[:, None]
    return next_uv, padded


def flatten(points, faces, normal, up, distance):
    """Rotate each triangle into the landmark's tangent plane and reconcile shared edges."""
    a, b, c = points[faces].transpose(1, 0, 2)
    face_normal = unit(np.cross(b - a, c - a))
    right = unit(np.cross(up, normal))
    axes = np.stack((right, np.cross(right, normal)), axis=1)
    i, j = faces.ravel(), np.roll(faces, -1, axis=1).ravel()
    delta = points[j] - points[i]
    n = np.repeat(face_normal, 3, axis=0)
    amount = np.sum(delta * normal, axis=1) / (1 + n @ normal)
    target = (delta - amount[:, None] * n) @ axes

    weight = 1 / (1 + ((distance[i] + distance[j]) * 0.5) ** 4)
    rows = np.arange(len(i))
    gradient = coo_matrix((np.r_[-weight, weight], (np.r_[rows, rows], np.r_[i, j]))).tocsr()[:, 1:]
    edges = gradient.sign()
    coords = spsolve(gradient.T @ edges, gradient.T @ target)
    return np.vstack(([0, 0], coords))


def unfolded_faces(coords, faces, chord, distance, size):
    """Reject folds returning from the far side of the limb or a neighbouring body part."""
    radial = np.linalg.norm(coords, axis=1)
    close = (radial > 0.70 * chord - 1) & (radial > 0.52 * distance - 0.12 * size)
    a, b, c = coords[faces].transpose(1, 0, 2)
    winding = (b[:, 0] - a[:, 0]) * (c[:, 1] - a[:, 1]) - (c[:, 0] - a[:, 0]) * (b[:, 1] - a[:, 1])
    return np.where(close[faces].all(axis=1) & (winding < 0))[0]


class Skin:
    def __init__(self, model):
        source = model.body
        vertices, uv = source.triangles.transpose(2, 0, 1)
        assert np.array_equal(vertices, model.faces)
        keep = outer_skin(uv)
        self.faces = vertices[keep]
        self.uv = source.uv
        self.corners = uv[keep]
        self.next_uv, self.padded = gutters(source.uv, uv)
        self.points = model.points * 1000
        self.normals = normals(self.points, self.faces)
        self.graph = graph(self.faces, self.points)

    def locate(self, region):
        """Find the nearest outward intersection, including hits exactly on a shared edge."""
        direction = unit(region.outward)
        a, b, c = (self.points[self.faces] - region.origin).transpose(1, 0, 2)
        cross = np.cross(b - a, c - a)
        weights = np.stack((np.cross(b, c), np.cross(c, a), np.cross(a, b)), axis=1) @ direction
        depth = np.sum(a * cross, axis=1)
        hit = np.where((weights.min(axis=1) >= -1e-8) & (depth > 0) & (cross @ direction > 0))[0]
        index = hit[np.argmin(depth[hit] / (cross[hit] @ direction))]
        return index, weights[index] / weights[index].sum()

    def patch(self, region):
        """Measure on the welded body, then restore each triangle's own UV corners."""
        seed, mix = self.locate(region)
        anchor = self.faces[seed]
        centre = mix @ self.points[anchor]
        normal = unit(mix @ self.normals[anchor])
        reach = 1.4 * (np.linalg.norm(region.travel) + 1.1 * region.size)
        steps = dijkstra(self.graph, directed=False, indices=anchor, limit=reach)
        distance = (steps + np.linalg.norm(self.points[anchor] - centre, axis=1)[:, None]).min(axis=0)
        candidates = np.where((distance[self.faces].max(axis=1) < reach) &
                              ((self.normals[self.faces] @ normal).min(axis=1) > -0.83))[0]
        ids = candidates[component(self.faces[candidates], anchor[0])]
        vertex, faces = np.unique(self.faces[ids], return_inverse=True)
        faces = faces.reshape(-1, 3)
        coords = flatten(self.points[vertex], faces, normal, region.up, distance[vertex] / region.size)
        coords -= mix @ coords[np.searchsorted(vertex, anchor)]
        chord = np.linalg.norm(self.points[vertex] - centre, axis=1)
        keep = unfolded_faces(coords, faces, chord, distance[vertex], region.size)
        keep = keep[component(self.faces[ids[keep]], anchor[0])]
        return ids[keep], coords[faces[keep]] / region.size

    def triangles(self, region):
        """Only export triangles a rotated 150% design can reach at the maximum offsets."""
        ids, xy = self.patch(region)
        nearest = np.maximum(0, np.maximum(xy.min(axis=1), -xy.max(axis=1)) - region.travel / region.size)
        hit = np.linalg.norm(nearest, axis=1) <= 0.75 * np.sqrt(2)
        corners = self.corners[ids[hit]]
        face = np.concatenate((self.uv[corners], xy[hit]), axis=2)
        row, side = np.where(self.next_uv[corners] == np.roll(corners, -1, axis=1))
        ends = (side + 1) % 3
        a, b = face[row, side], face[row, ends]
        c, d = a.copy(), b.copy()
        c[:, :2], d[:, :2] = self.padded[corners[row, side]], self.padded[corners[row, ends]]
        return np.concatenate((face, np.stack((b, a, c), 1), np.stack((b, c, d), 1)))

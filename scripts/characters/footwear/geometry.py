"""Small indexed patches of one material each, in local shoe coordinates."""

import numpy as np


def unit(vectors):
    return vectors / np.linalg.norm(vectors, axis=-1, keepdims=True)


def strips(rows, columns, closed):
    """Triangulate a rectangular patch, optionally wrapping the last column."""
    ids = np.arange(rows * columns).reshape(rows, columns)
    if closed:
        ids = np.column_stack((ids, ids[:, 0]))
    a, b = ids[:-1, :-1].ravel(), ids[:-1, 1:].ravel()
    return np.vstack((np.c_[a, b, b + columns], np.c_[a, b + columns, a + columns]))


class Geometry:
    def __init__(self):
        self.patches = []

    def mesh(self, role, points, triangles):
        """Append triangles with counterclockwise winding as seen from outside."""
        xyz = np.asarray(points, dtype=float).reshape(-1, 3)
        faces = np.asarray(triangles, dtype=int).reshape(-1, 3)
        if not 0 <= role <= 9 or not np.isfinite(xyz).all() or faces.min() < 0 or faces.max() >= len(xyz):
            raise ValueError(f"Invalid shoe mesh with role {role}")
        self.patches.append((role, xyz, faces))

    def grid(self, role, rows):
        """Orient the open panel away from the foot or shin."""
        patch = np.asarray(rows, dtype=float)
        faces = strips(*patch.shape[:2], False)
        xyz = patch.reshape(-1, 3)
        a, b, c = xyz[faces].transpose(1, 0, 2)
        center = xyz.mean(axis=0)
        axis = [0, max(40, center[1]), 64] if center[1] > 85 and center[2] < 130 else [0, 30, center[2]]
        if np.cross(b - a, c - a).sum(axis=0) @ (center - axis) < 0:
            faces = faces[:, ::-1]
        self.mesh(role, xyz, faces)

    def loft(self, role, rings, caps=True):
        """Join closed loops, choosing outward winding from the first end."""
        patch = np.asarray(rings, dtype=float)
        m, n = patch.shape[:2]
        xyz = patch.reshape(-1, 3)
        faces = strips(m, n, True)
        start, end = patch[[0, -1]].mean(axis=1)
        if caps:
            edge = np.arange(n)
            nxt = np.roll(edge, -1)
            back = edge + (m - 1) * n
            faces = np.vstack((faces, np.c_[nxt, edge, np.full(n, len(xyz))],
                               np.c_[back, np.roll(back, -1), np.full(n, len(xyz) + 1)]))
            xyz = np.vstack((xyz, start, end))
        ring = patch[0] - start
        travel = patch[1].mean(axis=0) - start
        if np.cross(ring, np.roll(ring, -1, axis=0)).sum(axis=0) @ travel < 0:
            faces = faces[:, ::-1]
        self.mesh(role, xyz, faces)

    def tube(self, role, points, radius, sides=6):
        """Sweep regular polygons along a lace or piping path without twisting it."""
        path = np.asarray(points, dtype=float)
        closed = len(path) > 3 and np.linalg.norm(path[0] - path[-1]) < 1e-6
        tangents = np.gradient(path, axis=0)
        if closed:
            tangents[0] = tangents[-1] = path[1] - path[-2]
        direction = unit(tangents)
        axis = np.eye(3)[np.argmin(abs(direction[0]))]
        angles = np.arange(sides) * (2 * np.pi / sides)
        circle = radius * np.c_[np.cos(angles), np.sin(angles)]
        rings = []
        for point, tangent in zip(path, direction):
            normal = unit(np.cross(tangent, axis))
            axis = np.cross(normal, tangent)
            rings.append(point + circle @ [axis, normal])
        if closed:
            faces = strips(len(rings), sides, True)
            seam = faces >= (len(rings) - 1) * sides
            shift = np.linalg.norm(rings[0] - rings[-1][0], axis=1).argmin()
            faces[seam] = (faces[seam] + shift) % sides
            self.mesh(role, rings[:-1], faces)
        else:
            self.loft(role, rings)

    def box(self, role, center, size):
        """Give small hard-edged buckles separate normals on each face."""
        cube = np.array([[-1, -1, -1], [1, -1, -1], [1, 1, -1], [-1, 1, -1],
                         [-1, -1, 1], [1, -1, 1], [1, 1, 1], [-1, 1, 1]])
        faces = [[0, 3, 2, 1], [4, 5, 6, 7], [0, 1, 5, 4], [2, 3, 7, 6], [1, 2, 6, 5], [3, 0, 4, 7]]
        points = center + cube[faces] * size * 0.5
        triangles = np.arange(6)[:, None, None] * 4 + [[0, 1, 2], [0, 2, 3]]
        self.mesh(role, points, triangles)

"""Merge the crowded corners that crossing cuts leave behind, without moving any seam or edge."""

from collections import defaultdict

import numpy as np

from layers_mesh import boundary
from underwear.panels import BUTTON

# Longest step in metres that may disappear from a seam or an edge.
BORDER = 0.0035


class Mesh:
    """Follow the triangles around every point while edges collapse."""

    def __init__(self, piece):
        self.points, self.material = piece.points, piece.material
        self.faces, self.uv = piece.faces.copy(), piece.uv.copy()
        self.around = defaultdict(set)
        for i, face in enumerate(self.faces):
            for corner in face:
                self.around[corner].add(i)
        self.fixed = set(boundary(piece.faces).ravel())

    def chart(self, point):
        """Return the skin coordinates of a point, or None on a seam of the texture."""
        rows = list(self.around[point])
        coords = self.uv[rows][self.faces[rows] == point]
        return coords[0] if np.ptp(coords, axis=0).max() < 1e-7 else None

    def turned(self, rows, gone, kept):
        """Tell whether a triangle would flip, tilt or become a sliver if one corner moved onto the other."""
        before = self.points[self.faces[rows]]
        after = np.where((self.faces[rows] == gone)[:, :, None], self.points[kept], before)
        old, new = (np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0]) for p in (before, after))
        area, fresh = np.linalg.norm(old, axis=1), np.linalg.norm(new, axis=1)
        longest = np.linalg.norm(after - np.roll(after, 1, axis=1), axis=2).max(axis=1)
        return (np.sum(old * new, axis=1) < 0.8 * area * fresh).any() or (fresh < 0.06 * longest**2).any()

    def merge(self, gone, kept, length):
        """Move a point onto its neighbour if every material border and the texture stay in place."""
        shared = self.around[gone] & self.around[kept]
        if gone in self.fixed or len(shared) != 2:
            return False
        rest = list(self.around[gone] - shared)
        roles = set(self.material[list(self.around[gone])])
        if BUTTON in roles or roles != set(self.material[list(shared)]) or len(roles) > 1 and length > BORDER:
            return False
        ring, other = (set(self.faces[list(self.around[point])].ravel()) for point in (gone, kept))
        coords = self.chart(gone), self.chart(kept)
        if len(ring & other) != 4 or any(c is None for c in coords) or self.turned(rest, gone, kept):
            return False
        for row in rest:
            corner = self.faces[row] == gone
            self.faces[row, corner], self.uv[row, corner] = kept, coords[1]
            self.around[kept].add(row)
        for row in shared:
            for corner in self.faces[row]:
                self.around[corner].discard(row)
        del self.around[gone]
        return True


def thin(piece, limit, rounds=3):
    """Collapse every edge below the limit in metres, shortest first."""
    for _ in range(rounds):
        mesh = Mesh(piece)
        edges = np.unique(np.sort(np.stack((piece.faces, np.roll(piece.faces, 1, axis=1)), axis=-1)
                                  .reshape(-1, 2), axis=1), axis=0)
        length = np.linalg.norm(np.subtract(*piece.points[edges].transpose(1, 0, 2)), axis=1)
        merged = 0
        for i in np.argsort(length)[:np.sum(length < limit)]:
            a, b = edges[i]
            if a in mesh.around and b in mesh.around:
                merged += mesh.merge(a, b, length[i]) or mesh.merge(b, a, length[i])
        keep = np.zeros(len(piece.faces), bool)
        keep[list(set().union(*mesh.around.values()))] = True
        piece.faces, piece.uv, piece.material = mesh.faces[keep], mesh.uv[keep], piece.material[keep]
        if not merged:
            return

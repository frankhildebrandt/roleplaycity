"""Cut straps, panels and metal fittings of one harness and export them as a single opaque part."""

import numpy as np

from footwear.geometry import strips
from gltf import normals
from harness.path import Path, lengths
from harness.surface import Surface, unit
from underwear import finish

# Roles of surface 18. The second dye colours every fitting.
MAIN, METAL, DARK, LIGHT, STEEL, SHADE = 0, 1, 2, 3, 4, 8
THICK = 0.0024


class Ring:
    """A round fitting whose straps end at its rim."""

    def __init__(self, spot, radius):
        self.spot, self.radius = spot, radius


class Kit:
    """All measurements are millimetres. X runs from the middle, y from the shoulder joint, negative towards the hip."""

    def __init__(self, surface):
        self.surface = surface
        surface.height[:] = 0
        self.patches, self.fittings = [], 0

    # Anchors

    def front(self, x, y):
        return self.surface.pin(x, y)

    def back(self, x, y):
        return self.surface.pin(x, y, back=True)

    def side(self, angle, y):
        return self.surface.side(angle, y)

    def top(self, x):
        return self.surface.top(x)

    def neck(self, angle, share):
        return self.surface.collar(angle, share)

    def path(self, *anchors, closed=False):
        spots = [anchor.spot if isinstance(anchor, Ring) else anchor for anchor in anchors]
        trim = [0.001 * anchor.radius if isinstance(anchor, Ring) else 0 for anchor in (anchors[0], anchors[-1])]
        return Path(self.surface, spots, closed=closed, trim=(0, 0) if closed else trim)

    # Leather

    def patch(self, role, points, faces, data, uv):
        """Collect one piece of a single role, or of one role per triangle."""
        self.patches.append((np.broadcast_to(role, len(faces)), points, faces, data, uv))

    def strap(self, *anchors, width=22, closed=False, role=MAIN, stitch=True, thick=2.4):
        """Lay a strap over the body and over everything below it. Return its path for further fittings."""
        path = anchors[0] if isinstance(anchors[0], Path) else self.path(*anchors, closed=closed)
        half, thick = 0.0005 * width, 0.001 * thick
        inner = max(3, int(np.ceil(width / 7)) + 1)
        across = np.linspace(-0.88, 0.88, inner)
        seams = stitch and width >= 14
        if seams:
            seam = 1 - 5 / width
            across = np.unique(np.round([*across[abs(across) < seam - 0.08], -0.96, 0.96, -seam, seam,
                                         -seam + 2.2 / width, seam - 2.2 / width], 4))
        columns = np.concatenate(([-1, -1], across, [1, 1]))
        rise = np.concatenate(([-0.25, 0.72], np.where(abs(across) > 0.87, 1, 1.06), [0.72, -0.25])) * thick
        sideways = np.cross(path.normals, path.tangents)
        flat = path.points[:, None] + half * columns[:, None] * sideways[:, None]
        ground, normal = self.surface.settle(flat.reshape(-1, 3))
        below = self.climb(path, half)
        height = (below[:, None] + rise).ravel()
        points = ground + height[:, None] * normal
        faces = strips(len(path.points), len(columns), False)
        roles = np.full(len(faces), role)
        if seams:
            cell = np.arange(len(faces)) % (len(columns) - 1)
            middle = 0.5 * (columns[:-1] + columns[1:])[cell]
            roles[abs(abs(middle) - seam + 1.1 / width) < 0.9 / width] = SHADE
        along = np.repeat(lengths(path.points), len(columns))
        uv = np.column_stack((np.tile(half * columns, len(path.points)), along))
        self.patch(roles, points, self.outward(points, faces, normal), self.surface.carry(ground), uv)
        self.surface.cover(path.points, half + 0.002, below + thick)
        path.width, path.height = width, below + thick
        return path

    def climb(self, path, half):
        """Rise gently over crossing straps."""
        below = self.surface.lifted(path.points, half + 0.001)
        for _ in range(3):
            padded = np.pad(below, 1, mode="wrap" if path.closed else "edge")
            below = np.maximum(below, 0.45 * (padded[:-2] + padded[2:]))
        return below

    @staticmethod
    def outward(points, faces, normal):
        """Wind the triangles so that they face away from the body."""
        a, b, c = points[faces].transpose(1, 0, 2)
        turned = np.sum(np.cross(b - a, c - a) * normal[faces[:, 0]]) < 0
        return faces[:, ::-1] if turned else faces

    def wrap(self, top, bottom, start=-180, stop=180, *, role=MAIN, thick=2.0):
        """Fit a panel around the body between two heights, each given as a function of the angle."""
        closed = stop - start >= 360
        angles = np.linspace(start, stop, round((stop - start) / 5) + 1)
        high, low = (np.array([curve(angle) for angle in angles]) for curve in (top, bottom))
        rows = max(3, int(np.ceil((high - low).max() / 11)) + 1)
        share = np.linspace(0, 1, rows)
        levels = high + share[:, None] * (low - high)
        spots = np.array([[self.side(angle, y) for angle, y in zip(angles, level)] for level in levels])
        for _ in range(2):
            spots = self.fair(spots, closed)
        ground, normal = self.surface.settle(spots.reshape(-1, 3))
        below = self.surface.lifted(ground, 0.004)
        points = ground + (below + 0.001 * thick)[:, None] * normal
        faces = self.outward(points, strips(rows, len(angles), False), normal)
        uv = np.column_stack((np.tile(np.radians(angles) * 0.13, rows), -levels.ravel() * 0.001))
        self.patch(role, points, faces, self.surface.carry(ground), uv)
        self.surface.cover(ground, 0.007, 0.001 * thick + below)
        self.hem(ground, normal, below, thick, rows, len(angles), role, closed)

    def fair(self, spots, closed):
        """Even out the rows and columns of a panel without moving its rim."""
        result = spots.copy()
        result[1:-1] = 0.5 * spots[1:-1] + 0.25 * (spots[:-2] + spots[2:])
        inner = result.copy()
        inner[:, 1:-1] = 0.5 * result[:, 1:-1] + 0.25 * (result[:, :-2] + result[:, 2:])
        if closed:
            inner[:, 0] = inner[:, -1] = 0.5 * result[:, 0] + 0.25 * (result[:, 1] + result[:, -2])
        return inner

    def hem(self, ground, normal, below, thick, rows, columns, role, closed):
        """Turn the rim of a panel back onto the body."""
        ids = np.arange(rows * columns).reshape(rows, columns)
        lines = [ids[0], ids[-1]] + ([] if closed else [ids[:, 0], ids[:, -1]])
        for line in lines:
            upper = ground[line] + (below[line] + 0.001 * thick)[:, None] * normal[line]
            lower = ground[line] - 0.0004 * normal[line]
            points = np.vstack((upper, lower))
            faces = strips(2, len(line), False)
            middle = ground.mean(axis=0) if not closed else ground[line].mean(axis=0) + [0, ground[:, 1].mean() - ground[line, 1].mean(), 0]
            a, b, c = points[faces].transpose(1, 0, 2)
            if np.sum(np.cross(b - a, c - a) * (points[faces[:, 0]] - middle)) < 0:
                faces = faces[:, ::-1]
            self.patch(role, points, faces, self.surface.carry(np.tile(ground[line], (2, 1))), 0.01 * points[:, :2])

    def export(self, name):
        count, parts = 0, []
        for role, points, faces, data, uv in self.patches:
            parts.append((role, points, faces + count, data, uv))
            count += len(points)
        roles, points, faces, data, uv = zip(*parts)
        points, faces = np.vstack(points), np.vstack(faces)
        carried = {key: np.vstack([rows[key] for rows in data]) for key in data[0]}
        weights = carried.pop("weights")
        deltas = {key: rows for key, rows in carried.items() if np.any(abs(rows) > 1e-7)}
        finish.export(self.surface.model, name, faces, np.concatenate(roles), points, weights, deltas,
                      unit(normals(points, faces)), np.zeros(count), fabric_uv=np.vstack(uv))
        return count

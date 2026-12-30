"""The figure as a dense cloud of surface samples, on which straps find their way."""

import numpy as np
from scipy.spatial import cKDTree

from gltf import normals
from underwear.block import Block

SPACING = 0.004
# Metres between the skin and the lowest layer of a strap, just above plain underwear.
REST = 0.0012


def unit(vectors):
    return vectors / np.maximum(1e-12, np.linalg.norm(vectors, axis=-1, keepdims=True))


def subdivide(points, faces):
    """Return vertex ids and barycentric shares of evenly spread samples in every triangle."""
    a, b, c = points[faces].transpose(1, 0, 2)
    longest = np.max([np.linalg.norm(b - a, axis=1), np.linalg.norm(c - b, axis=1), np.linalg.norm(a - c, axis=1)], axis=0)
    ids, shares = [], []
    steps = np.ceil(longest / SPACING).astype(int)
    for count in np.unique(steps):
        i, j = np.meshgrid(np.arange(count), np.arange(count), indexing="ij")
        inside = i + j < count
        u, v = (i[inside] + 1 / 3) / count, (j[inside] + 1 / 3) / count
        rows = faces[steps == count]
        ids.append(np.repeat(rows, len(u), axis=0))
        shares.append(np.tile(np.column_stack((1 - u - v, u, v)), (len(rows), 1)))
    return np.vstack(ids), np.vstack(shares)


class Surface:
    """Carry position, normal, skin weights and shape offsets of the trunk and the neck."""

    def __init__(self, model):
        self.model, block = model, Block(model)
        self.hip, self.shoulder = block.hip, block.shoulder
        self.scale = block.width / 0.175
        self.neck, self.head = model.joints["neck_01"][1], model.joints["head"][1]
        heights = block.values["points"][block.faces, 1].mean(axis=1)
        trunk = block.faces[(block.torso | block.legs) & (heights > self.hip - 0.09)]
        above = model.points[model.faces]
        collar = model.faces[(above[:, :, 1].mean(axis=1) > self.neck - 0.02) & (above[:, :, 1].max(axis=1) < self.head + 0.01)
                             & (abs(above[:, :, 0]).max(axis=1) < 0.10)]
        self.values = {}
        self.sample(trunk, block.values)
        self.sample(collar, dict(points=model.points, weights=model.weights, normal=normals(model.points, model.faces),
                                 **model.deltas))
        self.values = {key: np.vstack(rows) for key, rows in self.values.items()}
        self.values["normal"] = unit(self.values["normal"])
        self.points = self.values["points"] + REST * self.values["normal"]
        self.tree = cKDTree(self.points)
        self.height = np.zeros(len(self.points))
        x, y, z = self.points.T
        self.turn = np.degrees(np.arctan2(x, -(z + 0.035)))
        self.trunk = (abs(x) < block.width + 0.012 * (y > block.shoulder - 0.13)) | (y > self.neck)

    def sample(self, faces, values):
        ids, shares = subdivide(values["points"], faces)
        for key in ("points", "weights", "normal", *self.model.deltas):
            self.values.setdefault(key, []).append(np.einsum("ij,ijk->ik", shares, values[key][ids]))

    def blend(self, points):
        """Return the nearest samples of each point with shares that fall off within a centimetre."""
        distance, near = self.tree.query(points, k=12)
        share = np.exp(-(distance**2 - distance[:, :1]**2) / 0.005**2)
        return near, share / share.sum(axis=1, keepdims=True)

    def carry(self, points):
        """Return the skin weights and shape offsets below each point."""
        near, share = self.blend(points)
        keys = ("weights", *self.model.deltas)
        return {key: np.einsum("ij,ijk->ik", share, self.values[key][near]) for key in keys}

    def settle(self, points):
        """Drop points onto the surface. Return them with their normals."""
        near, share = self.blend(points)
        normal = unit(np.einsum("ij,ijk->ik", share, self.values["normal"][near]))
        ground = np.einsum("ij,ijk->ik", share, self.points[near])
        return points - np.sum((points - ground) * normal, axis=1)[:, None] * normal, normal

    def nearest(self, distance, choice):
        ids = np.flatnonzero(choice)
        return self.points[ids[distance[ids].argmin()]]

    def pin(self, x, y, back=False):
        """Find a spot on the front or the back, in pattern millimetres from the middle and from the shoulder joint."""
        across = self.points[:, 0] - 0.001 * x * self.scale
        up = self.points[:, 1] - self.shoulder - 0.001 * y
        facing = self.values["normal"][:, 2] * (1 if back else -1)
        spot = self.nearest(across**2 + up**2 + 1e-5 * (facing < 0.5), facing > 0.12)
        return self.settle(spot[None])[0][0] if x else self.settle(spot[None] * [0, 1, 1])[0][0]

    def side(self, angle, y):
        """Find a spot around the body. The angle runs from the front to ±180 at the back."""
        turn = np.radians(self.turn - angle)
        up = self.points[:, 1] - self.shoulder - 0.001 * y
        return self.nearest((0.15 * np.angle(np.exp(1j * turn)))**2 + up**2, self.trunk)

    def top(self, x):
        """Find the ridge of the shoulder beside the neck."""
        across = abs(self.points[:, 0] - 0.001 * x * self.scale)
        return self.nearest(-self.points[:, 1], (across < 0.004) & (self.values["normal"][:, 1] > 0.4)
                            & (self.points[:, 1] < self.neck + 0.02))

    def collar(self, angle, share):
        """Find a spot around the neck, from its root at 0 to the jaw at 1."""
        return self.side(angle, 1000 * (self.neck + share * (self.head - self.neck) - self.shoulder))

    def lifted(self, points, reach):
        """Return the greatest height of earlier parts around each point in metres."""
        return np.array([self.height[ids].max(initial=0) for ids in self.tree.query_ball_point(points, reach)])

    def cover(self, points, reach, height):
        """Record finished parts, so that the following ones lie on top of them."""
        for ids, value in zip(self.tree.query_ball_point(points, reach), np.broadcast_to(height, len(points))):
            self.height[ids] = np.maximum(self.height[ids], value)

"""Hang cloth around the widest part of the legs above it, like a sheet drawn around both."""

from functools import cache

import numpy as np

from .lining import undershorts


def section(edges, y):
    """Horizontal cut through a triangle mesh, as the points where its edges cross the plane."""
    start, end = edges.transpose(1, 0, 2)
    cross = (start[:, 1] < y) != (end[:, 1] < y)
    start, end = start[cross], end[cross]
    t = (y - start[:, 1]) / (end[:, 1] - start[:, 1])
    return (start + t[:, None] * (end - start))[:, [0, 2]]


class Contour:
    """Furthest reach of the hips and legs above each level, in 48 horizontal directions."""

    def __init__(self, model, step=0.01):
        legs = undershorts(model)
        angle = np.linspace(0, 2 * np.pi, 48, endpoint=False)
        self.normals = np.column_stack((np.sin(angle), np.cos(angle)))
        edges = legs.points[np.vstack((legs.faces[:, :2], legs.faces[:, 1:], legs.faces[:, ::2]))]
        low, high = legs.points[:, 1].min(), legs.points[:, 1].max()
        self.levels = np.arange(low + step, high - step, step)
        reach = np.array([(section(edges, y) @ self.normals.T).max(axis=0) for y in self.levels])
        self.reach = np.maximum.accumulate(reach[::-1])[::-1]

    def clear(self, points, room=0.009):
        """Move every point that lies within reach of a leg out along its nearest free direction."""
        x, y, z = points.T
        limit = np.column_stack([np.interp(y, self.levels, reach) for reach in self.reach.T]) + room
        depth = limit - np.column_stack((x, z)) @ self.normals.T
        nearest = depth.argmin(axis=1)
        push = np.maximum(0, depth.min(axis=1))[:, None] * self.normals[nearest]
        x += push[:, 0]
        z += push[:, 1]


@cache
def contour(model):
    """Both rigs bake dozens of skirts over the same pair of legs."""
    return Contour(model)

"""Measure how far everyday clothes reach over the back and the chest, so that long hair rests on them."""

import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates, maximum_filter

from garments import Library
from source import OUTPUT
from .geometry import farther, ramp

STEP = 10.
WIDE, LOW, HIGH = 180., -460., -40.


def samples(library, mesh, origin, parts=6):
    """Spread points over all triangles below the chin, in millimetres around the centre of the skull."""
    primitive = mesh["primitives"][0]
    points = (library.read(primitive["attributes"]["POSITION"]) - origin) * 1000
    corners = points[library.read(primitive["indices"]).reshape(-1, 3)]
    corners = corners[(corners[..., 1].max(axis=1) > LOW) & (corners[..., 1].min(axis=1) < HIGH)]
    u, v = (k.ravel() / parts for k in np.meshgrid(np.arange(parts + 1), np.arange(parts + 1)))
    share = np.stack((1 - u - v, u, v), axis=-1)[u + v <= 1.001]
    return np.einsum("sk,nkd->nsd", share, corners).reshape(-1, 3)


class Torso:
    """Outer depth of all everyday clothes by distance from the spine and height."""

    def __init__(self, body, origin):
        library = Library(OUTPUT / (body + ".glb"))
        points = np.concatenate([samples(library, mesh, origin) for mesh in library.document["meshes"]
                                 if mesh["name"] == "skin" or "suit" in mesh["name"] or mesh["name"].startswith("trim")])
        self.outer = [self.shell(points, side) for side in (1, -1)]

    def shell(self, points, side):
        shape = int(WIDE / STEP) + 1, int((HIGH - LOW) / STEP) + 1
        i = (abs(points[:, 0]) / STEP).round().astype(int)
        k = ((points[:, 1] - LOW) / STEP).round().astype(int)
        inside = (i < shape[0]) & (k >= 0) & (k < shape[1])
        depth = np.zeros(shape)
        np.maximum.at(depth, (i[inside], k[inside]), points[inside, 2] * side)
        mirrored = np.concatenate((depth[:0:-1], depth))
        return gaussian_filter(maximum_filter(mirrored, 3), 1.)[shape[0] - 1:]

    def depth(self, points, side):
        """Return how far the clothes reach backwards, or forwards with side -1, at the place of each point."""
        where = abs(points[..., 0]) / STEP, (points[..., 1] - LOW) / STEP
        return map_coordinates(self.outer[side < 0], where, order=1, mode="nearest")

    def clear(self, path, space, side):
        """Move the part of a path that lies on the shoulders and below out of the clothes."""
        out = path.copy()
        near = side * farther(side * path[:, 2], self.depth(path, side) + space, 10.)
        out[:, 2] += (near - path[:, 2]) * ramp(-90, -150, path[:, 1])
        return out

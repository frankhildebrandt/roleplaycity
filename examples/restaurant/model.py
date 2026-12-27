"""Centred Greenware shapes. +Z up, -Y towards the guest, dimensions in metres."""

from dataclasses import replace
from math import cos, sin, tau

import greenware as gw
import numpy as np
from greenware.geom import profile_circle, rounded_path

from examples.cladding import open_box


def take_face(part, axis, sign):
    """Detach the triangles of an axis-aligned cap, leaving the bevel in place."""
    coord = sign * part.positions[:, axis]
    mask = (coord[part.indices] == coord.max()).all(axis=1)
    indices = part.indices[mask]
    part.indices = part.indices[~mask]
    return indices


class Model:
    def __init__(self, lod):
        self.lod = lod
        self.fine = lod == 0
        self.near = lod < 2
        self.parts = []
        self.boxes = {}

    def sides(self, count):
        return max(5, round(count / (1, 2, 4)[self.lod]))

    def put(self, colour, shape):
        part = gw.draw(shape, self.lod)
        self.parts.append((colour, part))
        return part

    def box(self, colour, at, size, bevel=0, turn=None):
        if bevel and self.fine:
            shape = gw.bevel(gw.box(*size), bevel, segments=1, at=at, turn=turn)
        else:
            shape = gw.box(*size, at=at, turn=turn)
        return self.put(colour, shape)

    def disc(self, colour, at, radius, length, axis="+z", sides=20):
        base = list(at)
        base["xyz".index(axis[1])] -= length / 2
        return self.put(colour, gw.cylinder(radius, length, at=base, axis=axis, sides=self.sides(sides)))

    def top(self, part, image):
        """Texture the existing cap, including round tops, without covering the bevel."""
        indices = take_face(part, 2, 1)
        xy = part.positions[:, :2]
        edge = xy[indices].reshape(-1, 2)
        uv = (xy - edge.min(axis=0)) / np.ptp(edge, axis=0)
        uv[:, 1] = 1 - uv[:, 1]
        self.parts.append((image, replace(part, indices=indices, uv0=uv)))

    def framed(self, colour, at, size, image, window, bevel=0, *, both=False, tiles=(1, 1)):
        """Fit a print and a narrow border into the flat face of a bevelled board."""
        board = self.box(colour, at, size, bevel)
        x, y, z = at
        depth = size[1]
        for side in (-1, 1) if both else (-1,):
            face = take_face(board, 1, side)
            width, _, height = np.ptp(board.positions[face].reshape(-1, 3), axis=0)
            turn = (0, 0, 180 if side > 0 else 0)
            rim = open_box((width, depth, height), "+y", "+x", "-x", "+z", "-z",
                           at=at, turn=turn, window=window)
            self.put(colour, rim)
            self.panel(image, (x, y + side * depth / 2, z), *window, turn, tiles)

    def lathe(self, colour, at, profile, sides=24, turn=None):
        return self.put(colour, gw.revolve(profile, sides=self.sides(sides), crease_deg=38, at=at, turn=turn))

    def oval(self, colour, at, radii, turn=None, sides=12):
        rings = 3 if sides <= 6 else (5, 4, 3)[self.lod]
        self.put(colour, gw.ellipsoid(*radii, at=at, turn=turn, segments=self.sides(sides), rings=rings))

    def rail(self, colour, path, radius, bend=0, sides=8):
        if bend:
            path = rounded_path(path, bend, steps=3 if self.fine else 2)
        profile = profile_circle(radius, sides=self.sides(sides))
        self.put(colour, gw.sweep(profile, path, crease_deg=80))

    def panel(self, image, at, w, h, turn=None, tiles=(1, 1), circle=False):
        """Map one full print onto the front. Rotate -90° about X for the top."""
        if circle:
            n = self.sides(48)
            points = [(cos(tau * i / n), sin(tau * i / n)) for i in range(n)]
        else:
            points = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        vertices = [(x * w / 2, 0, z * h / 2) for x, z in points]
        uv = [((1 + x) * tiles[0] / 2, (1 - z) * tiles[1] / 2) for x, z in points]
        indices = [(0, i, i + 1) for i in range(1, len(points) - 1)]
        self.put(image, gw.mesh(vertices, indices, uv0=uv, at=at, turn=turn))

    def solid(self, name, at, size):
        if self.fine:
            self.boxes[name] = gw.draw(gw.box(*size, at=at))

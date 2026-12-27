"""Centred Greenware shapes. +Z up, -Y towards the guest, dimensions in metres."""

from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_circle, rounded_path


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
        self.put(colour, shape)

    def disc(self, colour, at, radius, length, axis="+z", sides=20):
        base = list(at)
        base["xyz".index(axis[1])] -= length / 2
        self.put(colour, gw.cylinder(radius, length, at=base, axis=axis, sides=self.sides(sides)))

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

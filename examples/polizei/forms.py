"""Greenware models in metres. X east, Y north, Z up. The front faces south (-Y)."""

from contextlib import contextmanager
from math import cos, radians, sin, tau

import greenware as gw
import numpy as np
from greenware.geom import profile_circle, rounded_path


class Model:
    def __init__(self, lod):
        self.lod = lod
        self.parts = []
        self.finishes = {}
        self.solids = {}
        self.origin = np.zeros(3)
        self.axes = np.eye(3)

    @contextmanager
    def frame(self, at, yaw=0):
        """Design each wall or piece of joinery from its own front."""
        a = radians(yaw)
        old = self.origin, self.axes
        self.origin = self.origin + self.axes @ at
        self.axes = self.axes @ ((cos(a), -sin(a), 0), (sin(a), cos(a), 0), (0, 0, 1))
        try:
            yield
        finally:
            self.origin, self.axes = old

    def draw(self, shape):
        mesh = gw.draw(shape)
        positions = mesh.positions @ self.axes.T + self.origin
        normals = mesh.normals @ self.axes.T
        return positions, normals, mesh.uv0, mesh.indices

    def part(self, finish, shape):
        self.parts.append((finish, self.draw(shape)))

    def solid(self, name, at, size):
        if self.lod == 0:
            assert name not in self.solids, name
            self.solids[name] = self.draw(gw.box(*size, at=at))

    def box(self, finish, at, size, edge=0, turn=None, segments=1):
        if edge and self.lod == 0:
            shape = gw.bevel(gw.box(*size), edge, segments=segments, at=at, turn=turn)
        else:
            shape = gw.box(*size, at=at, turn=turn)
        self.part(finish, shape)

    def disc(self, finish, at, radius, length, axis="+z", sides=16):
        foot = list(at)
        foot["xyz".index(axis[1])] -= length / 2
        n = max(6, sides >> self.lod)
        self.part(finish, gw.cylinder(radius, length, sides=n, at=foot, axis=axis))

    def lathe(self, finish, at, profile, sides=24):
        self.part(finish, gw.revolve(profile, sides=max(6, sides >> self.lod), at=at, crease_deg=38))

    def pipe(self, finish, points, radius, bend=0, sides=8):
        if bend:
            points = rounded_path(points, radius=bend, steps=3 if not self.lod else 2)
        self.part(finish, gw.sweep(profile_circle(radius, sides=sides), points))

    def oval(self, finish, at, radii, turn=None, sides=10):
        self.part(finish, gw.ellipsoid(*radii, at=at, turn=turn, rings=5-self.lod,
                                       segments=max(6, sides >> self.lod)))

    def panel(self, image, at, width, height, turn=None, tiles=(1, 1), sides=0):
        """Map one opaque print onto a rectangle or a round face."""
        outline = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        if sides:
            n = max(8, sides >> self.lod)
            outline = [(cos(i*tau/n), sin(i*tau/n)) for i in range(n)]
        points = [(x*width/2, 0, z*height/2) for x, z in outline]
        uv = [((1+x)*tiles[0]/2, (1-z)*tiles[1]/2) for x, z in outline]
        faces = [(0, i, i+1) for i in range(1, len(points)-1)]
        self.part(image, gw.mesh(points, faces, uv0=uv, at=at, turn=turn))

"""Small game-space primitives. Y is up, +Z faces the customer, dimensions are metres."""

from contextlib import contextmanager
from math import atan2, cos, degrees, hypot, radians, sin, tau

import numpy as np


def rotation(yaw, pitch, roll):
    a, b, c = map(radians, (yaw, pitch, roll))
    y = np.array(((cos(a), 0, sin(a)), (0, 1, 0), (-sin(a), 0, cos(a))))
    x = np.array(((1, 0, 0), (0, cos(b), -sin(b)), (0, sin(b), cos(b))))
    z = np.array(((cos(c), -sin(c), 0), (sin(c), cos(c), 0), (0, 0, 1)))
    return y @ x @ z


def unit(v):
    return v / np.linalg.norm(v)


class Model:
    def __init__(self, lod):
        self.lod = lod
        self.faces = []
        self.colliders = {}
        self.origin, self.axes = np.zeros(3), np.eye(3)

    @contextmanager
    def frame(self, at=(0, 0, 0), *, yaw=0, pitch=0, roll=0):
        """Use one local frame for a whole product, including labels and fittings."""
        origin, axes = self.origin, self.axes
        self.origin = origin + axes @ at
        self.axes = axes @ rotation(yaw, pitch, roll)
        try:
            yield
        finally:
            self.origin, self.axes = origin, axes

    def solid(self, name, at, size):
        if self.lod == 0:
            assert name not in self.colliders
            hull = Model(0)
            hull.origin, hull.axes = self.origin, self.axes
            hull.box(None, at, size)
            self.colliders[name] = hull.faces

    def face(self, paint, points, uv=None, normals=None):
        p = np.asarray(points) @ self.axes.T + self.origin
        if normals is None:
            n = unit(np.cross(p[1] - p[0], p[2] - p[0]))
            normals = [n] * len(p)
        else:
            normals = np.asarray(normals) @ self.axes.T
        if uv is None:
            uv = ((0, 1), (1, 1), (1, 0), (0, 0)) if len(p) == 4 else [(0.5, 0.5)] * len(p)
        self.faces.append((paint, p, normals, uv))

    def panel(self, paint, at, width, height):
        x, y, z = at
        self.face(paint, [(x + u * width / 2, y + v * height / 2, z)
                          for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))])

    def box(self, paint, at, size, *, front=None, back=None, top=None, sides=None):
        x, y, z = at
        w, h, d = (s / 2 for s in size)
        a, b, l, u, f, r = x - w, x + w, y - h, y + h, z + d, z - d
        self.face(front or paint, ((a, l, f), (b, l, f), (b, u, f), (a, u, f)))
        self.face(back or paint, ((b, l, r), (a, l, r), (a, u, r), (b, u, r)))
        self.face(sides or paint, ((b, l, f), (b, l, r), (b, u, r), (b, u, f)))
        self.face(sides or paint, ((a, l, r), (a, l, f), (a, u, f), (a, u, r)))
        self.face(top or paint, ((a, u, f), (b, u, f), (b, u, r), (a, u, r)))
        self.face(paint, ((a, l, r), (b, l, r), (b, l, f), (a, l, f)))

    def profile(self, paint, at, rings, sides=16, top=None, stretch=(1, 1), wrap=None):
        """Revolve (height, radius) rings with smooth sides and separate flat caps."""
        n = (sides, max(6, sides // 2), max(4, sides // 3))[self.lod]
        x, y, z = at
        w, d = stretch
        circle = [(sin(tau * (i / n - .5)), cos(tau * (i / n - .5))) for i in range(n)]
        rows = [[(x + w * r * u, y + h, z + d * r * v) for u, v in circle] for h, r in rings]
        uv = [(.5 + .5 * u, .5 + .5 * v) for u, v in circle]
        self.face(paint, rows[0][::-1], uv[::-1])
        self.face(top or paint, rows[-1], uv)
        span = rings[-1][0] - rings[0][0]
        for k, (low, high) in enumerate(zip(rows, rows[1:])):
            a, b = rings[k], rings[k + 1]
            slope = (a[1] - b[1]) / (b[0] - a[0])
            bottom, upper = ((rings[-1][0] - row[0]) / span for row in (a, b))
            norms = [unit(np.array((u / w, slope, v / d))) for u, v in circle]
            for i in range(n):
                j = (i + 1) % n
                u, v = i / n, (i + 1) / n
                self.face(wrap or paint, (low[i], low[j], high[j], high[i]),
                          ((u, bottom), (v, bottom), (v, upper), (u, upper)),
                          (norms[i], norms[j], norms[j], norms[i]))

    def disc(self, paint, at, radius, height, sides=16, **kwargs):
        self.profile(paint, at, ((-height / 2, radius), (height / 2, radius)), sides, **kwargs)

    def bar(self, paint, start, end, radius, sides=8):
        """Run a round rail between two points, with closed ends."""
        dx, dy, dz = (b - a for a, b in zip(start, end))
        middle = tuple((a + b) / 2 for a, b in zip(start, end))
        with self.frame(middle, yaw=degrees(atan2(dx, dz)), pitch=degrees(atan2(hypot(dx, dz), dy))):
            self.disc(paint, (0, 0, 0), radius, hypot(dx, dy, dz), sides)

    def rail(self, paint, path, radius, sides=8):
        for start, end in zip(path, path[1:]):
            self.bar(paint, start, end, radius, sides)

"""Small modelling vocabulary. Game coordinates in metres, +Y up, +Z towards the guest."""

from contextlib import contextmanager
from math import cos, radians, sin, tau

import numpy as np


class Model:
    def __init__(self, lod):
        self.lod = lod
        self.close, self.near = lod == 0, lod < 2
        self.points = {}
        self.faces = []
        self.paint = []
        self.smooth = []
        self.boxes = {}
        self.basis = np.eye(3)
        self.origin = np.zeros(3)

    def detail(self, close, middle, far):
        return (close, middle, far)[self.lod]

    @contextmanager
    def at(self, point, yaw=0, pitch=0, roll=0):
        """Mount parts in the local frame of a wall, sloping roof or handle."""
        old = self.basis, self.origin
        self.origin = self.origin + self.basis @ point
        for axis, angle in ((1, yaw), (0, pitch), (2, roll)):
            if angle:
                c, s = cos(radians(angle)), sin(radians(angle))
                a, b = (axis + 1) % 3, (axis + 2) % 3
                r = np.eye(3)
                r[a, a], r[b, b], r[a, b], r[b, a] = c, c, -s, s
                self.basis = self.basis @ r
        try:
            yield
        finally:
            self.basis, self.origin = old

    def face(self, color, points, uv=((0, 1), (1, 1), (1, 0), (0, 0)), *, smooth=False):
        self.smooth.append(smooth)
        vertices = np.asarray(points) @ self.basis.T + self.origin
        self.faces.append([self.points.setdefault(tuple(p), len(self.points)) for p in vertices])
        self.paint.append((color, uv[:len(points)]))

    def solid(self, name, center, size):
        """Collision boxes are always given in model space, independent of visual LOD."""
        if self.close:
            assert name not in self.boxes
            self.boxes[name] = center, size

    def panel(self, color, at, w, h):
        x, y, z = at
        self.face(color, [(x + a * w / 2, y + b * h / 2, z) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))])

    def box(self, color, at, size, *, omit=()):
        """Leave out faces replaced by tiled finishes to avoid depth conflicts far from the origin."""
        x, y, z = at
        w, h, d = (v / 2 for v in size)
        pts = [(x + i * w, y + j * h, z + k * d) for k in (-1, 1) for j in (-1, 1) for i in (-1, 1)]
        faces = ((4, 5, 7, 6), (1, 0, 2, 3), (0, 4, 6, 2), (5, 1, 3, 7), (6, 7, 3, 2), (0, 1, 5, 4))
        for side, indices in zip(("front", "back", "left", "right", "top", "bottom"), faces):
            if side not in omit:
                self.face(color, [pts[i] for i in indices])

    def slab(self, color, at, size, corner=.04, *, top=None, steps=1):
        """Round the plan-view corners in close-up, keeping a single chamfer at distance."""
        x, y, z = at
        w, h, d = (v / 2 for v in size)
        c = min(corner, w * .95, d * .95)
        steps = steps if self.close else 1
        path = []
        for i, (sx, sz) in enumerate(((1, 1), (1, -1), (-1, -1), (-1, 1))):
            for j in range(steps + 1):
                angle = (i + j / steps) * tau / 4
                path.append((sx * (w - c) + c * sin(angle), sz * (d - c) + c * cos(angle)))
        low, high = [[(x + a, y + dy, z + b) for a, b in path] for dy in (-h, h)]
        for i in range(len(path)):
            self.face(color, [low[i - 1], low[i], high[i], high[i - 1]], smooth=steps > 1)
        uv = [(.5 + a / (2 * w), .5 + b / (2 * d)) for a, b in path]
        self.face(top or color, high, uv)
        self.face(color, low[::-1], uv[::-1])

    def turn(self, color, at, profile, n=None, caps=True, *, top=None, bottom=None, wrap=False):
        """Turn (height, radius) rings. Wrap continuous artwork from the back seam by height."""
        n = n or self.detail(20, 10, 6)
        x, y, z = at
        path = [(sin(tau * i / n), cos(tau * i / n)) for i in range(n)]
        rings = [[(x + r * a, y + h, z + r * b) for a, b in path] for h, r in profile]
        colors = [color] * (len(rings) - 1) if isinstance(color, str) else color
        assert len(colors) == len(rings) - 1
        if wrap:
            base, height = profile[0][0], profile[-1][0] - profile[0][0]
            levels = [1 - (h - base) / height for h, _ in profile]
        for j, (paint, lo, hi) in enumerate(zip(colors, rings, rings[1:])):
            for i in range(n):
                face = [lo[i - 1], lo[i], hi[i], hi[i - 1]]
                if wrap:
                    u = ((i - 1 + n // 2) % n) / n
                    v, t = levels[j:j + 2]
                    self.face(paint, face, [(u, v), (u + 1/n, v), (u + 1/n, t), (u, t)], smooth=True)
                else:
                    self.face(paint, face, smooth=True)
        if caps:
            uv = [(.5 + .5 * a, .5 + .5 * b) for a, b in path]
            self.face(bottom or colors[0], rings[0][::-1], uv[::-1])
            self.face(top or colors[-1], rings[-1], uv)

    def disk(self, color, at, r, h, n=None):
        self.turn(color, at, [(-h / 2, r), (h / 2, r)], n)

    def circle(self, color, at, r, n=None):
        """Printed top face. Pitch the frame by 90 degrees for a wall medallion."""
        n = n or self.detail(32, 16, 8)
        x, y, z = at
        arc = [(sin(tau * i / n), cos(tau * i / n)) for i in range(n)]
        self.face(color, [(x + r * a, y, z + r * b) for a, b in arc],
                  [(.5 + .5 * a, .5 + .5 * b) for a, b in arc])

    def rod(self, color, start, end, r, tip=None, n=8):
        axis = np.subtract(end, start)
        length = np.linalg.norm(axis)
        up = axis / length
        right = np.cross(up, (0, 0, 1) if abs(up[2]) < .9 else (1, 0, 0))
        right /= np.linalg.norm(right)
        with self.at(start):
            self.basis = self.basis @ np.column_stack((right, up, np.cross(right, up)))
            self.turn(color, (0, 0, 0), [(0, r), (length, tip or r)], n)

    def mesh(self, atlas):
        return dict(vertices=list(self.points), faces=self.faces, smooth=self.smooth,
                    glass=[i for i, (color, _) in enumerate(self.paint) if color == "clear"],
                    uv=[atlas.uv(color, u, v) for color, coords in self.paint for u, v in coords])

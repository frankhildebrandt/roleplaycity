"""Swept hair cards, opaque rounded sections and the scalp share one skinned draw mesh."""

from types import SimpleNamespace

import numpy as np

from groom import unit
from .geometry import PI, X, Y, Z, frame, outline, ramp, scalp


class Groom:
    def __init__(self, seed):
        self.rng = np.random.default_rng(seed)
        self.parts = []
        self.count = 0

    def grid(self, points, normals, uv, strand):
        rows, cols = points.shape[:2]
        flow = unit(np.gradient(points, axis=0))
        indices = np.arange(rows * cols).reshape(rows, cols)[:-1, :-1] + self.count
        faces = (indices.ravel()[:, None] + [0, 1, cols, 1, cols + 1, cols]).reshape(-1, 3)
        if np.sum(np.cross(np.diff(points, axis=1)[:-1], np.diff(points, axis=0)[:, :-1])
                  * normals[:-1, :-1]) < 0:
            faces = faces[:, [1, 0, 2]]
        attrs = (points, unit(normals), flow, uv, strand)
        self.parts.append((faces, *[a.reshape(-1, a.shape[-1]) for a in attrs]))
        self.count += rows * cols

    def cap(self, volume=None, *, fade=0., part=0.):
        """Keep the foundation continuous even at a parting or on a closely shaved side."""
        u, t = np.meshgrid(np.linspace(0, 1, 57), np.linspace(.002, 1, 15))
        a = (u - .5) * 2 * PI
        phi = t * (outline(a) + .014 * np.cos(14*a) * np.sin(7*a))
        loft = 0. if volume is None else volume(a, phi)
        lift = 3.8 + (loft + .65 * np.sin(a * 18 + t * 9)) * ramp(1, .84, t)
        p = scalp(a, phi, lift)
        p[..., 0] += part * (1 - ramp(0, .96, t))
        n = unit(np.cross(np.gradient(p, axis=0), np.gradient(p, axis=1)))
        n *= np.where(np.sum(n * p, axis=-1) < 0, -1, 1)[..., None]
        n[0] = Y
        v = t * (.88 + .115 * fade) + .002
        self.grid(p, n, np.stack((.004 + .363*u, v), -1), np.stack((u + .003, t), -1))

    def card(self, path, width, normal, *, arch=.26, twist=0., solid=False):
        """Bend a three-column strip along the guide and soften the outer edge."""
        n = np.broadcast_to(np.asarray(normal), path.shape)
        tan = unit(np.gradient(path, axis=0))
        side = np.cross(tan, n)
        fallback = np.linalg.norm(side, axis=1) < .02
        side[fallback] = np.cross(tan[fallback], X)
        side = unit(side)
        front = unit(np.cross(side, tan))
        if twist:
            a = np.linspace(0, twist, len(path))[:, None]
            side, front = np.cos(a)*side + np.sin(a)*front, np.cos(a)*front - np.sin(a)*side
        x = np.array([-1., 0., 1.])[None, :, None]
        w = np.asarray(width).reshape(-1, 1, 1)
        p = path[:, None] + w * (side[:, None]*x - front[:, None]*arch*x*x)
        normals = front[:, None] + side[:, None]*x*arch*1.65
        self.surface(p, normals, solid)

    def rope(self, path, radius, sides=6, *, flat=1., twist=0., axis=X):
        """Tapered round or elliptical lock with a smooth seam."""
        u, v = frame(path, axis)
        a = np.linspace(0, 2*PI, sides+1) + np.linspace(0, twist, len(path))[:, None]
        side = u[:, None] * np.cos(a)[..., None]
        front = v[:, None] * np.sin(a)[..., None]
        p = path[:, None] + (side + flat * front) * np.asarray(radius).reshape(-1, 1, 1)
        self.surface(p, flat * side + front, True)

    def surface(self, points, normals, solid):
        rows, cols = points.shape[:2]
        u, v = np.meshgrid(np.linspace(0, 1, cols), np.linspace(0, 1, rows))
        x = .765 + u*.219 if solid else .392 + u*.342
        tex = np.stack((x, .004 + .991*v), -1)
        strand = np.stack((self.rng.random() + u * self.rng.uniform(.035, .105), v), -1)
        self.grid(points, normals, tex, strand)

    def bake(self):
        faces, points, normals, flow, uv, detail = (np.concatenate(a) for a in zip(*self.parts))
        mesh = SimpleNamespace(uv=uv, normals=normals, secondary=detail,
                               triangles=np.stack((faces, faces), -1))
        assert np.isfinite(points).all() and len(points) < 65536
        return mesh, points, flow

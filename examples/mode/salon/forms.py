"""Greenware shapes in metres. Z is up and customers face the -Y side."""

from contextlib import contextmanager
from math import cos, radians, sin, tau

import greenware as gw
import numpy as np
from greenware.geom import profile_rounded_rect

from examples.restaurant.model import Model


class Display(Model):
    @contextmanager
    def frame(self, at, yaw=0):
        """Turn a product around its own foot, leaving the fixture's collider untouched."""
        start = len(self.parts)
        a = radians(yaw)
        rotation = np.array(((cos(a), sin(a), 0), (-sin(a), cos(a), 0), (0, 0, 1)))
        yield
        for _, mesh in self.parts[start:]:
            mesh.positions = mesh.positions @ rotation + at
            mesh.normals = mesh.normals @ rotation

    def slab(self, paint, at, size, radius):
        """Extrude a rounded XY footprint about the given centre."""
        w, d, h = size
        outline = profile_rounded_rect(w, d, radius, corner_steps=(4, 2, 1)[self.lod])
        x, y, z = at
        self.put(paint, gw.loft([outline], h, at=(x, y, z-h/2), crease_deg=57))

    def drape(self, paint, rows, sides=16, *, pleats=0):
        """Join hem-to-neck rings (height, half width, half depth, optional x, y).

        A seam at the back lets the tailor draw across the chest in one continuous UV chart.
        The flat end caps use their own vertices to keep the sides smooth.
        """
        n = self.sides(sides)
        if self.lod == 2:
            n += n % 2
            if len(rows) > 4:
                rows = [rows[0], rows[len(rows)//2], rows[-2], rows[-1]]
        points, uv, faces = [], [], []
        bottom, top = rows[0][0], rows[-1][0]
        for j, row in enumerate(rows):
            z, w, d, x, y = (*row, 0, 0)[:5]
            v = (top-z) / (top-bottom)
            for i in range(n+1):
                a = tau * (i/n - .5)
                r = 1 - (i % 2) * pleats * v if self.fine else 1
                points.append((x + w*r*sin(a), y - d*r*cos(a), z))
                uv.append((i/n, v))
                if j and i:
                    t = len(points)-1
                    faces.extend(((t-n-2, t-n-1, t), (t-n-2, t, t-1)))
        for first, step in ((n-1, -1), (len(points)-n-1, 1)):
            start = len(points)
            points.extend(points[first+i*step] for i in range(n))
            points.append(np.mean(points[start:], axis=0))
            uv.extend([(.01, .5)] * (n+1))
            faces.extend((start+n, start+i, start+(i+1) % n) for i in range(n))
        mesh = self.put(paint, gw.mesh(points, faces, uv0=uv))
        for j in range(len(rows)):
            i = j * (n+1)
            normal = mesh.normals[i] + mesh.normals[i+n]
            mesh.normals[i] = mesh.normals[i+n] = normal / np.linalg.norm(normal)

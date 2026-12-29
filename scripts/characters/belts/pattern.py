"""Cut rolled straps and small hardware in unwrapped millimetres. Positive Z faces out."""

from contextlib import contextmanager

import numpy as np

from footwear.geometry import Geometry, strips
from .waist import LENGTH

MAIN, CLASP, DARK, LIGHT, STEEL = range(5)
IVORY, SHADE = 6, 8


def oval(x, y, width, height, count=16):
    angle = np.arange(count) * (2 * np.pi / count)
    return np.c_[x + 0.5 * width * np.cos(angle), y + 0.5 * height * np.sin(angle)]


def rounded(x, y, width, height, radius, steps=3):
    angle = np.arange(4)[:, None] * np.pi / 2 + np.linspace(0, np.pi / 2, steps)
    extent = np.array([width / 2, height / 2]) - radius
    corner = np.array([[1, 1], [-1, 1], [-1, -1], [1, -1]]) * extent
    edge = np.stack((np.cos(angle), np.sin(angle)), axis=-1)
    return (corner[:, None] + edge * radius + [x, y]).reshape(-1, 2)


class Belt(Geometry):
    edges = None

    def __init__(self):
        super().__init__()
        self.hardware = []

    @contextmanager
    def rigid(self, *, recess=0):
        """Bind one rigid assembly, allowing extra tuck beneath a shirt in millimetres."""
        start = len(self.patches)
        yield
        self.hardware.append((start, len(self.patches), recess))

    def strap(self, width, role=MAIN, y=0, z=6, shape=None, count=48):
        """Close the cross-section through the trousers so the edges sit flush."""
        x = np.arange(count) * (LENGTH / count) - LENGTH / 2
        half = width / 2
        if shape:
            y, half = shape(x, half)
        bottom, top = np.broadcast_to(y - half, x.shape), np.broadcast_to(y + half, x.shape)
        if self.edges is not None:
            bottom, top = np.minimum(bottom, self.edges[1]), np.maximum(top, self.edges[2])
        self.edges = x, bottom, top
        rows = [np.column_stack((x, np.broadcast_to(v, x.shape), np.full_like(x, h))) for v, h in (
            (y - half, -1), (y - half, z), (y + half, z), (y + half, -1))]
        faces = strips(len(rows) + 1, count, True) % (len(rows) * count)
        self.mesh(role, rows, faces)

    def wire(self, path, z, radius, role=CLASP, sides=6):
        """Bend a closed wire around the outline of an open buckle."""
        edge = np.vstack((path, path[0]))
        self.tube(role, np.c_[edge, np.full(len(edge), z)], radius, sides)

    def plate(self, path, z, depth, role=CLASP, bevel=0.88):
        """Chamfer the face and recess the return into the strap."""
        center = path.mean(axis=0)
        rows = []
        for ratio, h in ((1, z - depth), (1, z - 1), (bevel, z)):
            rows.append(np.c_[center + ratio * (path - center), np.full(len(path), h)])
        self.loft(role, rows)

    def stud(self, x, y, radius=3, role=CLASP, z=9, count=8):
        ring = oval(x, y, 2 * radius, 2 * radius, count)
        self.loft(role, [np.c_[ring, np.full(count, z - 4)], np.c_[ring, np.full(count, z)]])

    def keeper(self, x, height, width=11, role=SHADE):
        self.plate(rounded(x, 0, width, height, 2.5, 2), 10, 7, role, 0.84)

    def prong(self, width, height, x=0, y=0, pins=(0,), radius=3.1):
        self.wire(rounded(x, y, width, height, 5), 9, radius)
        for offset in pins:
            path = [[x - width / 2, y + offset, 9], [x, y + offset, 10], [x + width / 2 + 2, y + offset, 11]]
            self.tube(CLASP, path, radius * 0.68)

    def tape(self, path, width, role, crown=0, notch=0):
        """Lay a contrasting facing or a raised fold along a line on the strap."""
        line = np.asarray(path, float)
        tangent = np.gradient(line[:, :2], axis=0)
        side = tangent[:, ::-1] * [-1, 1] / np.linalg.norm(tangent, axis=1, keepdims=True)
        half = np.c_[side * (np.asarray(width) * 0.5).reshape(-1, 1), np.zeros(len(line))]
        rows = [line - half, line + half]
        if crown:
            ridge = line + [0, 0, crown]
            ridge[-1, :2] -= notch * tangent[-1] / np.linalg.norm(tangent[-1])
            rows.insert(1, ridge)
        self.mesh(role, rows, strips(len(rows), len(line), False))

    def inlay(self, path, z, role, crown=0, faceted=False):
        """Seat a low relief or a shadow in its backing with a single fan of triangles."""
        outline = np.c_[path, np.full(len(path), z)]
        hub = outline.mean(axis=0) + [0, 0, crown]
        ids = np.arange(len(path))
        points = np.vstack((outline, hub))
        faces = np.c_[ids, np.roll(ids, -1), np.full_like(ids, len(ids))]
        if faceted:
            points, faces = points[faces], np.arange(faces.size).reshape(-1, 3)
        self.mesh(role, points, faces)

    def eyelet(self, x, y, radius=6, role=CLASP, count=8, z=8.5):
        ring = oval(0, 0, radius * 2, radius * 2, count)
        center = [x, y]
        rows = [np.c_[center + s * ring, np.full(count, h)] for s, h in ((1, z - 4), (0.90, z), (0.53, z))]
        self.mesh(role, rows, strips(len(rows), count, True))
        self.inlay(center + ring * 0.64, z - 0.7, DARK)

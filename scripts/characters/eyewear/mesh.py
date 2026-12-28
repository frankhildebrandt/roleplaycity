"""Sweep rounded wire and bevelled acetate sections through three-dimensional paths."""

import numpy as np

from ink.inkpen import curves
from eyewear.finishes import material, opposite


def unit(vectors):
    return vectors / np.linalg.norm(vectors, axis=-1, keepdims=True)


def outline(path):
    """Preserve corners while discarding samples within a tenth of a millimetre of a chord."""
    def sample(points):
        chord = points[-1] - points[0]
        error = abs(((points - points[0]) / chord).imag) * abs(chord)
        if error.max() > .105:
            split = error.argmax()
            yield from sample(points[:split+1])
            yield from sample(points[split:])
        else:
            yield from np.linspace(points[0], points[-1], int(np.ceil(abs(chord) / 8)), endpoint=False)

    raw, = curves(path)
    line = np.array([*sample(np.asarray(raw)), raw[-1]])
    return np.column_stack((line.real, line.imag))


def stitch(a, b):
    """Connect successive rows in a grid, including a closed section's seam."""
    return np.column_stack((a[:-1], a[1:], b[1:], a[:-1], b[1:], b[:-1])).reshape(-1, 3)


class Part:
    def __init__(self):
        self.points = []
        self.faces = []
        self.coords = []
        self.count = 0

    def append(self, points, faces, coords):
        points = np.reshape(points, (-1, 3))
        self.points.append(points)
        self.faces.append(np.reshape(faces, (-1, 3)) + self.count)
        self.coords.append(np.reshape(coords, (-1, 2)))
        self.count += len(points)

    def sweep(self, path, width, depth, finish, *, axis=(0, 0, 1), loop=False, flat=False, sides=8):
        """Extrude a section with optional taper using a fixed reference for its roll."""
        line = np.asarray(path, dtype=float)
        tangent = np.roll(line, -1, 0) - np.roll(line, 1, 0) if loop else np.gradient(line, axis=0)
        across = unit(np.cross(axis, tangent))
        forward = unit(np.cross(tangent, across))
        angle = np.arange(sides) * (2 * np.pi / sides)
        section = np.stack((np.cos(angle), np.sin(angle)))
        if flat:
            section = np.sign(section) * np.sqrt(abs(section))
        r, s = section
        w = across * np.asarray(width).reshape(-1, 1) / 2
        d = forward * np.asarray(depth).reshape(-1, 1) / 2
        points = line[:, None] + w[:, None] * r[:, None] + d[:, None] * s[:, None]
        length = np.r_[0, np.cumsum(np.linalg.norm(np.diff(line, axis=0), axis=1))]
        strip = r if finish == "shell" else s
        coords = material(finish, *np.broadcast_arrays(strip, length[:, None] / length[-1]))
        rows = np.arange(len(line) * sides).reshape(-1, sides)
        rows = np.column_stack((rows, rows[:, 0]))
        if loop:
            rows = np.vstack((rows, rows[:1]))
        faces = [stitch(a, b) for a, b in zip(rows, rows[1:])]
        if not loop:
            for rim in (rows[0, ::-1], rows[-1]):
                faces.append(np.array([[rim[0], rim[i], rim[i+1]] for i in range(1, sides-1)]))
        self.append(points, np.vstack(faces), coords)

    def stud(self, center, radii, finish, *, sides=8):
        """Polished domed rivet or soft nose rest."""
        x, y, z = center
        w, h, d = radii
        self.sweep([(x, y, z-d), (x, y, z), (x, y, z+d)], np.array([.88, 2, .88])*w,
                   np.array([.88, 2, .88])*h, finish, axis=(0, 1, 0), sides=sides)

    def pair(self):
        points, faces, uv = map(np.vstack, (self.points, self.faces, self.coords))
        return (np.vstack((points, points * [-1, 1, 1])),
                np.vstack((faces, faces[:, ::-1] + len(points))), np.vstack((uv, opposite(uv))))

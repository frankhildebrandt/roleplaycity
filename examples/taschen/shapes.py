"""Soft hulls with a flat side, webbing and seams shared by every bag."""

import greenware as gw
import numpy as np
from greenware.geom import profile_circle, rounded_path


def ring(section, sides, power=3.2):
    """One closed contour of a stuffed bag: (height, back, width, depth) with its flat back at +Y."""
    height, back, width, depth = section
    angle = 2 * np.pi * (np.arange(sides + 1) + .5) / sides
    c, s = np.cos(angle), np.sin(angle)
    x = np.sign(c) * np.abs(c) ** (2 / power) * width / 2
    y = np.sign(s) * np.abs(s) ** (2 / power) * depth / 2 + back - depth / 2
    return np.column_stack((x, y, np.full_like(x, height)))


def hull(sections, sides, *, power=3.2, at=None, turn=None):
    """Stack the contours from bottom to top and close both ends. The texture runs once around."""
    rings = [ring(section, sides, power) for section in sections]
    rings = [rings[0] * (.02, .02, 1) + centre(rings[0]), *rings, rings[-1] * (.02, .02, 1) + centre(rings[-1])]
    points = np.array(rings)
    steps = np.linalg.norm(np.diff(points, axis=0), axis=2).mean(axis=1)
    v = np.concatenate(([0], np.cumsum(steps))) / steps.sum()
    u = np.linspace(0, 1, sides + 1)
    uv = np.stack(np.broadcast_arrays(u[None, :], v[:, None]), axis=2).reshape(-1, 2)
    row, column = np.meshgrid(np.arange(len(rings) - 1), np.arange(sides), indexing="ij")
    a = (row * (sides + 1) + column).ravel()
    b, c, d = a + 1, a + sides + 2, a + sides + 1
    faces = np.concatenate((np.column_stack((a, b, c)), np.column_stack((a, c, d))))
    return gw.mesh(points.reshape(-1, 3), faces, normals=slopes(points), uv0=uv, at=at, turn=turn)


def centre(contour):
    return np.array((0, contour[:-1, 1].mean() * .98, 0))


def slopes(points):
    """Smooth normals that stay continuous across the seam of the texture."""
    along = np.gradient(points, axis=0)
    around = np.roll(points[:, :-1], -1, axis=1) - np.roll(points[:, :-1], 1, axis=1)
    around = np.concatenate((around, around[:, :1]), axis=1)
    normal = np.cross(around, along)
    normal /= np.maximum(np.linalg.norm(normal, axis=2, keepdims=True), 1e-9)
    return normal.reshape(-1, 3)


def sack(m, finish, sections, *, power=3.2, sides=28, at=None, turn=None, last=2):
    """Draw the same hull with fewer corners per level. The far levels keep every second contour."""
    coarse = [sections[0], *sections[1:-1:2], sections[-1]]
    for level, (rows, corners) in enumerate(((sections, sides), (coarse, 12), (coarse[::2] + [coarse[-1]], 8))):
        if level <= last:
            m.put(finish, hull(dedupe(rows), corners, power=power, at=at, turn=turn), last=level, first=level)


def dedupe(rows):
    return [row for i, row in enumerate(rows) if i == 0 or row[0] > rows[i - 1][0]]


def cord(m, finish, path, radius, bend, sides=8, last=2):
    """A bent handle. Farther levels drop the rounded corners and keep the line."""
    for level, (corner, count) in enumerate(((bend, sides), (0, 5), (0, 3))[:last + 1]):
        points = rounded_path(path, radius=corner, steps=3) if corner else path
        m.put(finish, gw.sweep(profile_circle(radius, sides=count), points, crease_deg=75), level, level)


def webbing(m, finish, path, width, thick=.003, last=1, *, up=None):
    """A flat strap along a path. It lies level, or its width points along "up"."""
    outline = (thick, width) if up else (width, thick)
    m.put(finish, gw.sweep(outline, path, up=up, crease_deg=40), last)


def piping(m, finish, section, sides=28, radius=.003, power=3.2, last=0):
    """A round seam along one contour of a hull."""
    path = ring(section, sides, power)[:-1]
    angle = np.arange(6) * np.pi / 3
    outline = np.column_stack((np.cos(angle), np.sin(angle))) * radius
    m.put(finish, gw.sweep(outline, path, closed=True, crease_deg=70), last)

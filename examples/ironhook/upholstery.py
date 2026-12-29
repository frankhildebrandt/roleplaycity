"""Soft upholstery lofts in game coordinates. X across, Y up, Z towards the back."""

from dataclasses import replace
from math import cos, pi, sin

import greenware as gw
import numpy as np
from PIL import Image


def leather(rgb):
    """Tile a fine pebble grain. The shared finish exporter derives relief from the creases."""
    rng = np.random.default_rng(814)
    count, size = 54, 256
    y, x = np.indices((size, size)) * (count / size)
    jitter = rng.uniform(.11, .89, (count, count, 2))
    distances = []
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            u, v = x.astype(int) + dx, y.astype(int) + dy
            j = jitter[v % count, u % count]
            distances.append(np.hypot(x - u - j[..., 0], y - v - j[..., 1]))
    a, b = np.partition(distances, 1, axis=0)[:2]
    grain = 1.035 - .145 * np.exp(-9 * (b - a)) - .05 * a
    grain += rng.normal(0, .018, grain.shape)
    return Image.fromarray(np.rint(grain[..., None] * rgb).astype("uint8"))


def mesh(points, triangles):
    """Smooth before separating UV islands. Corner angles keep small piping rings rounded."""
    vertices = np.asarray(points, float)[:, (0, 2, 1)] * (1, -1, 1)
    ids = np.asarray(triangles)
    tri = vertices[ids]
    face = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    area = np.linalg.norm(face, axis=1)
    unit = face / area[:, None]
    normals = np.zeros_like(vertices)
    for k in range(3):
        a, b = tri[:, k - 1] - tri[:, k], tri[:, (k + 1) % 3] - tri[:, k]
        angle = np.arctan2(area, (a * b).sum(axis=1))
        np.add.at(normals, ids[:, k], angle[:, None] * unit)
    normals /= np.linalg.norm(normals, axis=1, keepdims=True)

    planes = np.array(((1, 2), (0, 2), (0, 1)))[np.abs(face).argmax(axis=1)]
    uv = np.take_along_axis(tri, planes[:, None, :], axis=2) / .205
    return gw.mesh(tri.reshape(-1, 3), np.arange(ids.size).reshape(-1, 3),
                   normals=normals[ids.ravel()], uv0=uv.reshape(-1, 2))


def ring(w, d, radius, inset, steps, spans):
    """Start at the left edge so each front vertex pairs with its opposite on the back."""
    for i in range(4):
        x = (w - radius) * (-1 if i in (0, 3) else 1)
        z = (d - radius) * (-1 if i < 2 else 1)
        for j in range(steps + 1):
            angle = (i - 2 + j / steps) * pi / 2
            yield x + (radius - inset) * cos(angle), z + (radius - inset) * sin(angle)
        if i % 2 == 0:
            for j in range(1, spans):
                yield x * (1 - 2 * j / spans), z + (i - 1) * (radius - inset)


def pad(m, textile, profile, half_width, half_depth, radius, place, *, spans=1, trim=None):
    """Sweep a rounded rectangle. Close the ends in strips to follow the shoulder and arms."""
    if not m.fine:
        profile = (profile[0], profile[1], profile[-2], profile[-1])
    points, faces = [], []
    steps = (5, 2, 1)[m.lod]
    spans = max(1, spans // (2 ** m.lod))
    for height, inset in profile:
        outline = ring(half_width, half_depth, radius, inset, steps, spans)
        points.extend(place(x, height, z) for x, z in outline)
    n = 4 * (steps + 1) + 2 * (spans - 1)
    for row in range(len(profile) - 1):
        for i in range(n):
            a, b = row * n + i, row * n + (i + 1) % n
            faces.extend(((a, a+n, b+n), (a, b+n, b)))
    end = len(points) - n
    for a in range(n // 2 - 1):
        b = n - 1 - a
        faces.extend(((a, b-1, b), (a, a+1, b-1),
                      (end+a, end+b, end+b-1), (end+a, end+b-1, end+a+1)))
    part = m.put(textile, mesh(points, faces))
    if m.fine and trim:
        row, colour = trim
        band = np.arange(len(faces)) // (n * 2) == row
        m.parts.append((colour, replace(part, indices=part.indices[band])))
        part.indices = part.indices[~band]

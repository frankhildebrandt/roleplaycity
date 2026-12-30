"""Sew a rounded elastic onto every open edge, so that briefs lie on the skin instead of ending flush with it."""

import numpy as np

from dresses.shell import loops
from underwear.panels import BAND, LACE


# Outward and raised position of the cross-section around the cut edge, in elastic heights.
PROFILE = np.array([(-1.15, 0.25), (-0.60, 0.97), (0.45, 0.80), (0.85, -0.18)])
SPACING = 0.014
HEIGHT = 0.0022


def unit(vectors):
    return vectors / np.maximum(1e-9, np.linalg.norm(vectors, axis=1))[:, None]


def resample(points):
    """Return source indices and fractions at even steps. Tiny splits of the pattern would twist the elastic."""
    length = np.linalg.norm(np.roll(points, -1, axis=0) - points, axis=1)
    along = np.append(0, np.cumsum(length))
    steps = np.linspace(0, along[-1], max(8, round(along[-1] / SPACING)), endpoint=False)
    first = np.clip(np.searchsorted(along, steps, side="right") - 1, 0, len(points) - 1)
    return first, (steps - along[first]) / np.maximum(1e-9, length[first])


def between(a, b, share):
    """Interpolate any pattern value from the two vertices around each step."""
    def blend(data):
        t = share if data.ndim == 1 else share[:, None]
        return data[a] + t * (data[b] - data[a])
    return blend


def bend(centre):
    """Return the direction along a closed line and one on straight runs, falling towards zero in a hairpin."""
    after, before = np.roll(centre, -1, axis=0), np.roll(centre, 1, axis=0)
    path = np.linalg.norm(after - centre, axis=1) + np.linalg.norm(centre - before, axis=1)
    return unit(after - before), np.linalg.norm(after - before, axis=1) / path


def cords(piece, faces, rings, height):
    """Yield the outline of each opening with every pattern value, its profile, normals and material."""
    material = piece.material[piece.material >= 0]
    for ring in rings:
        first, share = resample(piece.points[ring])
        blend = between(ring[first], ring[(first + 1) % len(ring)], share)
        centre, up = blend(piece.points), unit(blend(piece.values["normal"]))
        along, straight = bend(centre)
        out = unit(np.cross(along, up))
        width = out * straight[:, None]**3
        trim = np.isin(faces, ring).sum(axis=1) >= 2
        fine = 0.6 if np.median(material[trim]) == LACE else 1
        rows = [centre + fine * height * (x * width + y * up) for x, y in PROFILE]
        normals = [unit(0.7 * (x + 0.15) * out + y * up) for x, y in PROFILE]
        yield blend, np.vstack(rows), np.vstack(normals), len(centre)


def tube(count, start):
    """Join the rows of one profile into a closed tube."""
    grid = start + np.arange(len(PROFILE) * count).reshape(-1, count)
    a, d = grid, np.roll(grid, -1, axis=0)
    b, c = np.roll(a, -1, axis=1), np.roll(d, -1, axis=1)
    quads = np.stack((a, c, b, a, d, c), axis=-1)
    return quads.reshape(-1, 3)


def sew(piece, faces, start, rings=None, height=HEIGHT):
    """Follow the given edges or every open one. Return the elastics and a function that repeats any pattern value
    along them."""
    parts = list(cords(piece, faces, loops(faces) if rings is None else rings, height))
    offsets = start + np.cumsum([0] + [len(points) for _, points, _, _ in parts])
    tubes = np.vstack([tube(count, first) for (_, _, _, count), first in zip(parts, offsets)])

    def repeat(data, key=None):
        """Sink the whole elastic into the cloth wherever a shirt or a bodice pulls the edge inwards."""
        rows = np.concatenate([np.concatenate([blend(data)] * len(PROFILE)) for blend, _, _, _ in parts])
        if key not in ("underShirt", "underPoint"):
            return rows
        up = unit(repeat(piece.values["normal"]))
        return rows - 1.5 * height * up * np.clip(np.linalg.norm(rows, axis=1) / 0.0015, 0, 1)[:, None]

    points = np.vstack([points for _, points, _, _ in parts])
    normals = np.vstack([normals for _, _, normals, _ in parts])
    return tubes, np.full(len(tubes), BAND), points, normals, repeat

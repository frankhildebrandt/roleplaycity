"""Curves and directions in millimetres around the centre of the skull. +Y is up, -Z is forward."""

import numpy as np

from groom import unit

X, Y, Z = np.eye(3)
PI = np.pi


def ramp(a, b, x):
    """Ease from zero at a to one at b. Swap the ends for a falling edge."""
    u = np.clip((np.asarray(x, dtype=float) - a) / (b - a), 0, 1)
    return u * u * (3 - 2 * u)


def farther(a, b, soft=14.):
    """Blend towards the larger value without a crease."""
    return .5 * (a + b + np.sqrt((a - b) ** 2 + soft * soft))


def vector(x, y, z):
    return np.stack(np.broadcast_arrays(x, y, z), axis=-1).astype(float)


def dot(a, b):
    return (a * b).sum(axis=-1, keepdims=True)


def heading(theta, phi):
    """Point from the skull centre. Theta turns from the forehead to the right, phi leans off the crown."""
    s = np.sin(phi)
    return vector(np.sin(theta) * s, np.cos(phi), -np.cos(theta) * s)


def slerp(a, b, t):
    """Follow the great circle between two unit directions."""
    angle = np.arccos(np.clip(dot(a, b), -1, 1))
    t = np.asarray(t, dtype=float)[..., None]
    s = np.maximum(np.sin(angle), 1e-6)
    return unit(np.where(angle < 1e-4, a, (np.sin((1 - t) * angle) * a + np.sin(t * angle) * b) / s))


def spline(knots, t):
    """Evaluate a Catmull-Rom curve through knots along the first axis at parameters from 0 to 1."""
    k = np.asarray(knots, dtype=float)
    k = np.concatenate((2 * k[:1] - k[1:2], k, 2 * k[-1:] - k[-2:-1]))
    x = np.asarray(t, dtype=float) * (len(k) - 3)
    i = np.clip(x.astype(int), 0, len(k) - 4)
    s = (x - i).reshape(-1, *[1] * (k.ndim - 1))
    a, b, c, d = (k[i + j] for j in range(4))
    return b + .5 * s * (c - a + s * (2*a - 5*b + 4*c - d + s * (3*(b - c) + d - a)))


def lengths(paths):
    """Accumulate the arc length along the first axis."""
    steps = np.linalg.norm(np.diff(paths, axis=0), axis=-1)
    return np.concatenate((np.zeros_like(steps[:1]), np.cumsum(steps, axis=0)))


def strands(knots, rows, *, spread=None):
    """Run evenly spaced points through landmarks. Every further axis holds another strand."""
    fine = spline(knots, np.linspace(0, 1, 12 * len(knots)))
    shape = fine.shape
    fine = fine.reshape(shape[0], -1, 3)
    s = lengths(fine)
    t = np.linspace(0, 1, rows) if spread is None else np.asarray(spread)
    out = np.empty((len(t), fine.shape[1], 3))
    for i in range(fine.shape[1]):
        for axis in range(3):
            out[:, i, axis] = np.interp(t * s[-1, i], s[:, i], fine[:, i, axis])
    return out.reshape(len(t), *shape[1:])


def relax(paths, steps):
    """Even out strands between their fixed ends."""
    for _ in range(steps):
        paths[1:-1] += .25 * (paths[2:] - 2 * paths[1:-1] + paths[:-2])
    return paths


def frame(path, hint):
    """Carry a side vector along the path without sudden half-turns."""
    tangent = unit(np.gradient(path, axis=0))
    side = np.empty_like(tangent)
    previous = np.asarray(hint, dtype=float)
    for i, t in enumerate(tangent):
        axis = previous - t * np.dot(t, previous)
        if np.dot(axis, axis) < 1e-8:
            axis = np.cross(t, Y if abs(t[1]) < .8 else X)
        previous = side[i] = axis / np.linalg.norm(axis)
    return side, np.cross(tangent, side)

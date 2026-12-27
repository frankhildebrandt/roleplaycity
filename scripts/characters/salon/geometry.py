"""Build guides in millimetres around a reference scalp. +Y is up, -Z is forward."""

import numpy as np

from groom import unit

Y = np.array([0., 1., 0.])
X = np.array([1., 0., 0.])
Z = np.array([0., 0., 1.])
RADII = np.array([76., 98., 104.])
PI = np.pi


def ramp(a, b, x):
    u = np.clip((x - a) / (b - a), 0, 1)
    return u * u * (3 - 2 * u)


def angles(count):
    return np.arange(count) * (2 * PI / count)


def vector(x, y, z):
    return np.stack(np.broadcast_arrays(x, y, z), axis=-1)


def radial(theta):
    return vector(np.sin(theta), 0, -np.cos(theta))


def across(theta):
    return vector(np.cos(theta), 0, np.sin(theta))


def outline(theta):
    """Trace the widow's peak, temple, sideburn, ear arch and nape."""
    a = np.arccos(np.clip(np.cos(theta), -1, 1))
    return np.interp(a, [0, .32, .51, .75, .90, 1.05, 1.13, 1.27, 1.47, 1.69, 1.92, 2.12, 2.48, PI],
                     [1.035, .99, 1.05, 1.26, 1.31, 1.72, 1.62, 1.42, 1.39, 1.48, 1.92, 2.16, 2.35, 2.40])


def scalp(theta, phi, lift=0):
    direction = radial(theta) * np.sin(phi)[..., None] + np.cos(phi)[..., None] * Y
    return direction * (RADII + np.asarray(lift)[..., None])


def curve(knots, steps):
    """Evaluate a Catmull-Rom strand through a small number of landmarks."""
    keys = np.asarray(knots, dtype=float)
    t = np.linspace(0, len(keys) - 1, steps)
    i = np.minimum(t.astype(int), len(keys) - 2)
    s = (t - i)[:, None]
    k = np.vstack((2 * keys[0] - keys[1], keys, 2 * keys[-1] - keys[-2]))
    a, b, c, d = (k[i + j] for j in range(4))
    return b + .5 * s * (c - a + s * (2*a - 5*b + 4*c - d + s * (3*(b-c) + d-a)))


def frame(path, hint):
    """Parallel transport avoids sudden half-turns in a hanging lock."""
    tangent = unit(np.gradient(path, axis=0))
    u = np.empty_like(tangent)
    previous = np.asarray(hint, dtype=float)
    for i, t in enumerate(tangent):
        axis = previous - t * np.dot(t, previous)
        if np.dot(axis, axis) < 1e-8:
            axis = np.cross(t, Y if abs(t[1]) < .8 else X)
        previous = u[i] = axis / np.linalg.norm(axis)
    return u, np.cross(tangent, u)

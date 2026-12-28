"""Fit loose bindings and metalwork along weighted paths on the finished garment."""

import numpy as np

from dresses.shell import unit
from underwear.panels import BUTTON

from .hardware import Mount


def soften(curve, passes=2):
    """Let a free strip bridge small creases while keeping both ends anchored."""
    for _ in range(passes):
        curve[1:-1] = (curve[:-2] + 2 * curve[1:-1] + curve[2:]) / 4


def sample(path, t):
    """Interpolate position, morphs and weights together by distance in three dimensions."""
    lengths = np.linalg.norm(np.diff(path[:, :3], axis=0), axis=1)
    arc = np.r_[0, np.cumsum(lengths)]
    return np.column_stack([np.interp(t * arc[-1], arc, values) for values in path.T])


class Clasp(Mount):
    """Turn a buckle with the webbing and use the exact weights of its centre."""

    def __init__(self, shell, centre, span, index):
        x = unit(span[index])
        z = unit(np.cross(x, centre[index - 1, :3] - centre[index + 1, :3]))
        self.axes = np.array([x, np.cross(z, x), z])
        self.origin = centre[[index]].copy()
        self.origin[:, :3] -= 0.002 * z
        self.shell = shell

    def vertices(self, offsets):
        return super().vertices(np.asarray(offsets) @ self.axes)


def chain(view, start, end):
    """Share the curve's skinning along each link so bending cannot pull the loops apart."""
    t = np.linspace(0, 1, 61)
    xy = np.linspace(start, end, len(t))
    xy[:, 1] -= 0.137 * 4 * t * (1 - t)
    path = view.pin(xy, 0.013 + 0.009 * np.sin(np.pi * t))
    soften(path)
    count = 21
    angle = np.linspace(0, 2 * np.pi, 10, endpoint=False)
    c, s = np.cos(angle)[:, None], np.sin(angle)[:, None]
    for i in range(count):
        arc = (i + 0.7 + 0.66 * c[:, 0]) / (count + 0.4)
        link = sample(path, arc)
        tangent = unit((sample(path, arc + 0.01) - sample(path, arc - 0.01))[:, :3])
        across = unit(np.cross([0, 0, 1], tangent))
        if i % 2:
            across = 0.6 * across + 0.8 * np.cross(tangent, across)
        link[:, :3] += 0.007 * s * across
        normal = np.cross(tangent, across)
        rings = []
        for a in np.linspace(0, 2 * np.pi, 5, endpoint=False):
            row = link.copy()
            row[:, :3] += 0.0022 * ((c * tangent + s * across) * np.cos(a) + normal * np.sin(a))
            rings.append(view.shell.add(row))
        for first, last in zip(rings, rings[1:] + rings[:1]):
            view.shell.band(first, last, BUTTON)
    for xy in (start, end):
        view.button(*xy, 0.008, 0.018)

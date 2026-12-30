"""Pull a strap taut between its anchors, so that it takes the shortest way over the body."""

import numpy as np

from harness.surface import unit

STEP = 0.007


def lengths(points):
    return np.append(0, np.cumsum(np.linalg.norm(np.diff(points, axis=0), axis=1)))


def resample(points, count):
    along = lengths(points)
    return np.column_stack([np.interp(np.linspace(0, along[-1], count), along, axis) for axis in points.T])


def tighten(surface, start, end):
    """Shorten the line between two spots while it stays on the surface."""
    count = max(5, int(np.linalg.norm(end - start) * 1.3 / STEP))
    line = start + np.linspace(0, 1, count)[:, None] * (end - start)
    line = np.vstack((start, surface.settle(line)[0][1:-1], end))
    for _ in range(40):
        line[1:-1] = surface.settle(0.5 * (line[:-2] + line[2:]))[0]
        line = resample(line, count)
    return line


class Path:
    """A resting line with normals, evenly spaced. A closed path repeats its first point."""

    def __init__(self, surface, anchors, *, closed=False, trim=(0, 0)):
        spots = [*anchors, anchors[0]] if closed else list(anchors)
        parts = [tighten(surface, a, b) for a, b in zip(spots, spots[1:])]
        line = np.vstack([part[:-1] for part in parts] + [spots[-1][None]])
        for _ in range(6):
            line = self.relax(surface, line, closed)
        total = lengths(line)[-1]
        fine = resample(line, max(3, int(total / 0.001)))
        fine = fine[int(1000 * trim[0]):len(fine) - int(1000 * trim[1])]
        self.points = resample(fine, max(4, round(lengths(fine)[-1] / STEP) + 1))
        self.points, self.normals = surface.settle(self.points)
        self.closed = closed
        self.length = lengths(self.points)[-1]

    @staticmethod
    def relax(surface, line, closed):
        """Round the corners at the anchors a little."""
        inner = surface.settle(0.25 * line[:-2] + 0.5 * line[1:-1] + 0.25 * line[2:])[0]
        ends = line[[0, -1]]
        if closed:
            ends = np.repeat(surface.settle((0.25 * line[-2] + 0.5 * line[0] + 0.25 * line[1])[None])[0], 2, axis=0)
        return np.vstack((ends[0], inner, ends[1]))

    @property
    def tangents(self):
        line = self.points
        along = np.gradient(line, axis=0)
        if self.closed:
            along[0] = along[-1] = line[1] - line[-2]
        return unit(along - np.sum(along * self.normals, axis=1)[:, None] * self.normals)

    def at(self, share):
        """Return a spot on the path with its axes along, across and away from the body."""
        row = share * (len(self.points) - 1)
        first = min(int(row), len(self.points) - 2)
        mix = lambda data: data[first] + (row - first) * (data[first + 1] - data[first])
        along, normal = unit(mix(self.tangents)), unit(mix(self.normals))
        return mix(self.points), np.array([along, np.cross(normal, along), normal])

    def top(self, share):
        """Return the height of the strap above the resting surface."""
        return np.interp(share, np.linspace(0, 1, len(self.height)), self.height)

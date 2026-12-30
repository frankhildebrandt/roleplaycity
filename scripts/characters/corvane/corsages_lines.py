"""Lines on the surface of a corsage that cords, flounces and petals follow."""

import numpy as np
from scipy.ndimage import maximum_filter1d, uniform_filter1d

from underwear.flounces import Line, Strand, spread, trace, unit


def runs(piece, distance, keep=None):
    """Trace a line of the pattern. A line that touches a cut edge in a single point moves aside by a millimetre."""
    for nudge in (0, 0.9, -0.9, 1.8):
        try:
            return list(trace(piece, distance + nudge, keep))
        except AssertionError:
            continue
    raise ValueError("The line keeps touching an edge of the cloth")


def smoothed(push):
    """Spread a push over its neighbours, so that a hem bulges instead of tearing."""
    return uniform_filter1d(uniform_filter1d(maximum_filter1d(push, 9, mode="wrap"), 9, mode="wrap"), 7, mode="wrap")


def level(vectors):
    """Point horizontally away from the body."""
    return unit(vectors * [1, 0, 1])


class Path:
    """Walk over the surface through free points of the pattern. It offers the same fields as a line of the pattern."""

    closed = False
    down, waves, ends = Line.down, Line.waves, Line.ends

    def __init__(self, finery, points, step):
        points = np.asarray(points, float)
        along = np.append(0, np.cumsum(np.linalg.norm(np.diff(points[:, :2], axis=0), axis=1)))
        steps = np.linspace(0, along[-1], max(2, round(along[-1] / step) + 1))
        spots = np.column_stack([np.interp(steps, along, points[:, i]) for i in (0, 1)])
        pins = [finery.pin(x, y, points[0, 2]) for x, y in spots]
        cloth = finery.piece.values
        self.values = {key: np.array([mix @ cloth[key][face] for face, mix in pins])
                       for key in ("outer", "normal", "weights", *finery.keys)}
        self.points, self.up = self.values["outer"], unit(self.values["normal"])
        self.along = unit(np.gradient(self.points, axis=0))
        self.steps = np.append(0, np.cumsum(np.linalg.norm(np.diff(self.points, axis=0), axis=1)))
        self.length = self.steps[-1]


class Round(Strand):
    """Anchor one closed round of petals to a single point of the pattern."""

    closed = True

    def __init__(self, root, normal, count):
        self.values, self.up = spread(root, count), np.tile(normal, (count, 1))

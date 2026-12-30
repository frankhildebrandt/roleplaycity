"""Lay single, slanted folds around the arms and the body of a heavy knit."""

from dataclasses import dataclass

import numpy as np

from complexion import fade
from dresses.shell import unit


@dataclass(frozen=True)
class Fold:
    """Lengths in metres along the tube, angles in radians from the front towards +x."""
    along: float
    around: float
    slope: float    # metres the crest falls per radian
    reach: float    # half the arc covered by the fold
    width: float
    depth: float


class Tube:
    """Measure the length and angle of points around a bent centre line."""

    def __init__(self, line, side):
        steps = np.linspace(0, len(line) - 1, 400)
        rows = np.column_stack([np.interp(steps, range(len(line)), axis) for axis in np.array(line).T])
        for _ in range(4000):
            rows[1:-1] = 0.5 * rows[1:-1] + 0.25 * (rows[:-2] + rows[2:])
        self.line = rows
        self.axis = unit(np.gradient(rows, axis=0))
        self.length = np.r_[0, np.linalg.norm(np.diff(rows, axis=0), axis=1).cumsum()]
        self.side = side

    def measure(self, points):
        """Return the length, the angle, the outward direction and the direction of the axis."""
        nearest = np.concatenate([((part[:, None] - self.line)**2).sum(axis=2).argmin(axis=1)
                                  for part in np.array_split(points, len(points) // 2000 + 1)])
        axis = self.axis[nearest]
        radial = points - self.line[nearest]
        along = (radial * axis).sum(axis=1)
        radial -= along[:, None] * axis
        front = unit(np.array([0, 0, -1]) - axis * -axis[:, 2:])
        across = np.cross(axis, front) * self.side
        angle = np.arctan2((radial * across).sum(axis=1), (radial * front).sum(axis=1))
        return self.length[nearest] + along, angle, unit(radial), axis


def crease(folds, along, angle):
    """Raise each crest gradually from above and let it drop over the hollow below."""
    lift, slip = np.zeros_like(along), np.zeros_like(along)
    for fold in folds:
        turn = (angle - fold.around + np.pi) % (2 * np.pi) - np.pi
        window = fade(1, 0.15, abs(turn) / fold.reach)
        sag = 0.8 * fold.width * (1 - (turn / fold.reach)**2)
        t = (along - fold.along - fold.slope * turn - sag) / fold.width
        crest = np.exp(-(t / np.where(t < 0, 1.15, 0.50))**2)
        hollow = np.exp(-((t - 1.05) / 0.42)**2)
        lift += fold.depth * window * (crest - 0.40 * hollow)
        slip += fold.depth * window * 0.62 * crest
    return lift, slip


def displace(points, tube, folds, share, overhang=0):
    """Move the cloth out of its tube and along it, scaled by the share each point follows.

    The overhang lets the loose cloth sink over a tight band by the given length."""
    along, angle, outward, axis = tube.measure(points)
    lift, slip = crease(folds, along, angle)
    lift, slip = share * lift + 0.45 * overhang, share * slip + overhang
    return points + lift[:, None] * outward + slip[:, None] * axis


def refine(piece, limit):
    """Halve every long cloth edge once per pass, interpolating all pattern values along it."""
    while True:
        f = piece.faces
        a, b = f, np.roll(f, -1, axis=1)
        low, high = np.minimum(a, b), np.maximum(a, b)
        length = np.linalg.norm(piece.points[a] - piece.points[b], axis=2)
        long = (length > limit) & (piece.material >= 0)[:, None]
        if not long.any():
            return
        size = len(piece.points)
        keys = low * size + high
        pairs = np.unique(keys[long])
        i, j = pairs // size, pairs % size
        for name, data in piece.values.items():
            piece.values[name] = np.concatenate((data, (data[i] + data[j]) / 2))
        middle = np.searchsorted(pairs, keys).clip(max=len(pairs) - 1)
        cut = pairs[middle] == keys
        halve(piece, cut, size + middle)


def halve(piece, cut, middle):
    """Replace each triangle by two, three or four, starting from its first uncut corner."""
    keep = ~cut.any(axis=1)
    faces, corners, material = [piece.faces[keep]], [piece.uv[keep]], [piece.material[keep]]
    templates = {1: ((0, 3, 2), (3, 1, 2)), 3: ((0, 3, 5), (3, 1, 4), (5, 4, 2), (3, 4, 5))}
    for count in (1, 2, 3):
        rows = np.flatnonzero(cut.sum(axis=1) == count)
        if not len(rows):
            continue
        # One cut edge starts the triangle. Two cut edges follow the uncut one.
        start = cut[rows].argmax(axis=1) if count == 1 else (~cut[rows]).argmax(axis=1) if count == 2 else 0
        turn = (np.arange(3) + np.reshape(start, (-1, 1))) % 3
        at = rows[:, None]
        points = np.hstack((piece.faces[at, turn], middle[at, turn]))
        uv = piece.uv[at, turn]
        uv = np.concatenate((uv, (uv + np.roll(uv, -1, axis=1)) / 2), axis=1)
        for shape in templates.get(count, ((4, 2, 5), (0, 1, 4), (0, 4, 5))):
            faces.append(points[:, shape])
            corners.append(uv[:, shape])
            material.append(piece.material[rows])
    piece.faces, piece.uv, piece.material = map(np.concatenate, (faces, corners, material))

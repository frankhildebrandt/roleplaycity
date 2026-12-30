"""Hang free sleeves of any width from a fitted armhole, as closed cloth around the bare arm."""

import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.spatial import cKDTree

from complexion import fade
from dresses.shell import unit
from underwear.panels import BAND, CLOTH


class Limb:
    """Measure the right arm by its length, 1 at the elbow and 2 at the wrist. The left arm is its mirror."""

    def __init__(self, model, body):
        self.joints = [model.joints[name + "_r"] for name in ("upperarm", "lowerarm", "hand")]
        arms = [i for i, name in enumerate(model.joints) if name.startswith(("upperarm", "lowerarm", "hand"))]
        self.body = body[(body[:, 15:][:, arms].sum(axis=1) > 0.6)]
        self.sides = {side: self.body[side * self.body[:, 0] > 0] for side in (-1, 1)}
        self.trees = {side: cKDTree(rows[:, :3]) for side, rows in self.sides.items()}

    def axis(self, s):
        """Return the centre and the direction at a share of the length, turning softly at the elbow."""
        a, b, c = self.joints
        near, far = b - a, c - b
        s = np.asarray(s, float)[:, None]
        centre = a + np.minimum(s, 1) * near + np.maximum(s - 1, 0) * far
        turn = fade(0.75, 1.25, s)
        return centre, unit((1 - turn) * unit(near) + turn * unit(far))

    def rows(self, points, side):
        """Carry weights and shapes of the arm below, without the torso beside it."""
        distance, ids = self.trees[side].query(points, k=10)
        share = 1 / (0.02**2 + distance**2)**2
        share /= share.sum(axis=1, keepdims=True)
        return np.column_stack((points, np.sum(share[:, :, None] * self.sides[side][ids, 3:], axis=1)))


def reach(limb, s, turn, side):
    """Measure how far the arm extends around its axis at each station."""
    centre, along = limb.axis(s)
    down, behind = frame(along)
    rows = limb.sides[1][:, :3]
    result = []
    for c, a, d, b in zip(centre, along, down, behind):
        offset = rows - c
        ring = abs(offset @ a) < 0.022
        flat = np.column_stack((offset[ring] @ d, offset[ring] @ b))
        aim = np.column_stack((np.cos(turn), np.sin(turn)))
        result.append((flat @ aim.T).max(axis=0))
    return np.array(result)


def frame(along):
    """Span each cross-section between the underside of the arm and its back."""
    down = unit(np.array([0, -1.0, 0]) - along * -along[:, 1:2])
    return down, unit(np.cross(along, down)) * np.sign(np.cross(along, down)[:, 2:3])


def sew(loose, model, start, end, ease, *, hang=0, back=0, fold=0, count=7, border=(), role=CLOTH, flat=0, sides=(-1, 1)):
    """Loft a sleeve. Ease lists (length, mm) around the arm, hang and back add mm below and behind it at the end.
    Flat turns the surplus from a round bell into the thin bag of a kimono."""
    limb = Limb(model, loose.body)
    span = np.linalg.norm(limb.joints[1] - limb.joints[0])
    bands = [end - 0.001 * mm / span for mm, _ in border]
    body = np.linspace(start, [*bands, end][0], max(5, round((end - start) * span / 0.030)))
    roles = [role] * (len(body) - 1) + [kind for _, kind in border]
    s = np.array([*body, *bands[1:], end] if border else body)
    turn = np.linspace(0, 2 * np.pi, max(24, 4 * count if fold else 24), endpoint=False)
    centre, along = limb.axis(s)
    down, behind = frame(along)
    room = 0.001 * PchipInterpolator(*np.array(ease, float).T)(s)
    grown = fade(start, start + (0.75 - 0.35 * flat) * (end - start), s)[:, None]
    radius = reach(limb, s, turn, 1) + room[:, None]
    radius += 0.001 * fold * (1 + np.cos(count * turn)) * grown
    below, rear = np.cos(turn), np.sin(turn)
    lobe = np.maximum(0, below)**(1 + 3 * flat) * hang + np.maximum(0, rear)**(1 + 3 * flat) * back
    radius += 0.001 * lobe * grown
    grid = centre[:, None] + radius[:, :, None] * (below[:, None] * down[:, None] + rear[:, None] * behind[:, None])
    for side in sides:
        points = grid * [side, 1, 1]
        rows = np.array([limb.rows(ring, side) for ring in points])
        rows = rows if side < 0 else rows[:, ::-1]
        loose.sheet(outward(rows, points, centre * [side, 1, 1]), roles, closed=True)


def outward(rows, points, centre):
    """Turn the grid so that its outside faces away from the arm."""
    a, b, c = rows[0, 0, :3], rows[0, 1, :3], rows[1, 0, :3]
    return rows if np.cross(b - a, c - a) @ (a - centre[0]) > 0 else rows[:, ::-1]


def puff(loose, model, start, end, size, **options):
    """Gather a short balloon at both ends."""
    middle = 0.5 * (start + end)
    sew(loose, model, start, end, [(start, 3), (middle, size), (end - 0.04, 0.75 * size), (end, 2)],
        border=((9, BAND),), **options)

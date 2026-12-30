"""Hang shirt tails and skirts over the hips without touching them."""

import numpy as np

from underwear.flounces import Line, Trim, trace, unit
from underwear.panels import CLOTH

CLEARANCE = 0.0052


class Hem(Trim):
    """Loose trim that knows the body below."""

    def clear(self, points, gap):
        """Push points outwards, away from the vertical axis, until they float above the skin."""
        body = self.block.values
        for _ in range(4):
            distance, near = self.tree.query(points, k=6)
            share = 1 / (0.004 + distance)**2
            share /= share.sum(axis=1, keepdims=True)
            normal = unit(np.sum(share[:, :, None] * body["normal"][near], axis=1))
            height = np.sum((points - np.sum(share[:, :, None] * body["points"][near], axis=1)) * normal, axis=1)
            points = points + (np.maximum(0, gap - height))[:, None] * normal * [1, 0, 1]
        return points

    def hang(self, distance, length, keep=None, *, pleat=0, pitch=40, curve=0, rows=7, step=0.009, swing=0.006):
        """Let a strip fall straight down from a line and rest on the hips. Length and pleat depth are
        millimetres. A curve above zero shortens the sides by that share, as on a shirt tail."""
        t = np.linspace(0, 1, rows)
        for values, run, closed in trace(self.piece, distance, keep):
            line = Line(values, run, closed, step)
            away = unit(line.up * [1, 0, 1])
            fold = 0.0005 * pleat * (1 - np.cos(line.waves(pitch)))
            side = np.exp(-((line.points[:, 2] + 0.045) / 0.050)**2)
            fall = 0.001 * length / (rows - 1) * (1 - curve * side)
            row = line.points + 0.0024 * line.up
            grid = [row]
            for s in t[1:]:
                row = self.clear(row - fall[:, None] * [0, 1, 0], CLEARANCE)
                grid.append(row + (s**0.7 * fold)[:, None] * away)
            self.sheet(line, np.array(grid), t, CLOTH, np.zeros(rows), swing)

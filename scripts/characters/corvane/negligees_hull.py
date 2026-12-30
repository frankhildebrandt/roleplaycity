"""The outside of a finished gown as one surface that loose cloth can lie on."""

import numpy as np
from scipy.interpolate import LinearNDInterpolator

from dresses.shell import unit


class Hull:
    """Find the outside of the gown by direction and height, from the bust down to the hem."""

    def __init__(self, bodice, drape, shoulder):
        self.drape, self.shoulder = drape, shoulder
        x, y, z = bodice[:, :3].T
        body = (abs(x) < 0.215) & (y < shoulder - 0.07)
        rows = bodice[body]
        angle = self.direction(rows[:, 0], rows[:, 2])
        near = np.concatenate((angle - 2 * np.pi, angle, angle + 2 * np.pi))
        spread = np.column_stack((0.2 * near, np.tile(rows[:, 1], 3)))
        self.upper = LinearNDInterpolator(spread, np.tile(rows, (3, 1)))

    def direction(self, x, z):
        width, depth = self.drape.size
        return np.arctan2(x / width, (self.drape.waist_depth - z) / depth)

    def at(self, angle, y, lift=0):
        """Return packed points lift metres off the cloth. Height is absolute."""
        angle, y, lift = np.broadcast_arrays(np.asarray(angle, float), np.asarray(y, float), lift)
        turn = (angle + np.pi) % (2 * np.pi) - np.pi
        rows = self.drape.surface(turn, np.maximum(0, self.drape.waist - y))
        above = y > self.drape.waist
        if above.any():
            found = self.upper(np.column_stack((0.2 * turn[above], y[above])))
            assert np.isfinite(found).all(), "Band above the bodice"
            rows[above] = found
        out = unit(np.column_stack((np.sin(turn), np.zeros_like(turn), -np.cos(turn))))
        rows[:, :3] += lift[:, None] * out
        return rows

    def down(self, mm):
        return self.shoulder - 0.001 * np.asarray(mm, float)

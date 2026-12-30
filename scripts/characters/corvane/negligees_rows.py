"""Even spacing and soft body shapes for rows of packed points."""

import numpy as np


def resampled(rows, step, closed=False):
    """Walk along packed rows at even steps."""
    if closed:
        rows = np.vstack((rows, rows[:1]))
    along = np.append(0, np.cumsum(np.linalg.norm(np.diff(rows[:, :3], axis=0), axis=1)))
    steps = np.linspace(0, along[-1], max(4, round(along[-1] / step)), endpoint=not closed)
    i = np.clip(np.searchsorted(along, steps, side="right") - 1, 0, len(rows) - 2)
    t = ((steps - along[i]) / np.maximum(1e-9, along[i + 1] - along[i]))[:, None]
    return rows[i] + t * (rows[i + 1] - rows[i]), steps, along[-1]


def even(grid, closed, steps=16):
    """Fair body shapes and weights over a sheet so that no fold turns over between torso and arm."""
    for _ in range(steps):
        wide = np.pad(grid, ((1, 1), (0, 0), (0, 0)), mode="edge")
        grid = 0.25 * wide[:-2] + 0.5 * grid + 0.25 * wide[2:]
        wide = np.pad(grid, ((0, 0), (1, 1), (0, 0)), mode="wrap" if closed else "edge")
        grid = 0.25 * wide[:, :-2] + 0.5 * grid + 0.25 * wide[:, 2:]
    return grid

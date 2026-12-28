"""Carved owl mask with open eye sockets and a folded bill, fixed to the head joint."""

import numpy as np

from dresses.bindings import shifted

from .fabric import ACCENT, BAND, PEARL, PRINT
from .ornaments import plate, rigid


def mask(shell, model):
    eye, height, depth = model.joints["eye_r"]

    def face(x, y, lift=0):
        """Bend around the temples, clearing the maximum bridge and nose tip offsets."""
        nose = 0.029 * np.exp(-(x / 0.018)**2) * np.clip((0.014 - y) / 0.030, 0, 1)
        z = depth - 0.035 - lift + 0.028 * (x / 0.071)**2 - nose
        return rigid(model, "head", np.column_stack((x, height + y, z)))

    for side in (-1, 1):
        angle = np.linspace(0, 2 * np.pi, 32, endpoint=False) * side
        c, s = np.cos(angle), np.sin(angle)
        hollow = face(side * (eye + 0.022 * c), 0.016 * s + 0.002 * c)
        lip = face(side * (eye + 0.026 * c), 0.021 * s + 0.002 * c, 0.004)
        ruffle = 0.0025 * np.cos(8 * angle) * (1 - s)
        outer = face(side * (eye + (0.034 + 0.006 * c + ruffle) * c),
                     (0.032 + ruffle) * s + 0.005 * c, 0.001)
        inner = shifted((outer + hollow) / 2, [0, 0, 0.005])
        shell.facing([hollow, lip, outer], [ACCENT, PRINT], inner)
        for plume, material in (
            ([(6, 14), (26, 34), (61, 40), (91, 65), (70, 27), (35, 25)], ACCENT),
            ([(47, 21), (64, 32), (90, 43), (71, 10), (57, 8)], PRINT),
            ([(56, 6), (81, 19), (70, -9), (57, -14)], BAND),
        ):
            x, y = np.array(plume).T / 1000
            row = face(side * x, y, 0.006)
            ridge = face(side * x.mean(keepdims=True), y.mean(keepdims=True), 0.013)
            plate(shell, row, ridge, material)
        x = side * np.array([0.054, 0.068, 0.074, 0.075, 0.072])
        z = depth + np.array([-0.020, -0.009, 0.016, 0.055, 0.092])
        strap = rigid(model, "head", np.column_stack((x, np.full_like(x, height + 0.004), z)))
        shell.facing([strap, shifted(strap, [0, -0.010, 0])], [PRINT],
                     shifted(strap, [-0.003 * side, -0.005, 0]), closed=False)

    outline = np.array([[0, 0.023], [0.013, 0.010], [0.011, -0.024], [0, -0.051],
                        [-0.011, -0.024], [-0.013, 0.010]])
    beak = face(*outline.T, 0.012)
    peak = rigid(model, "head", [[0, height - 0.021, depth - 0.078]])
    plate(shell, beak, peak, ACCENT)
    upper = face(np.array([-0.007, 0, 0.007, 0]), np.array([0.016, 0.030, 0.016, 0.005]), 0.016)
    plate(shell, upper, shifted(upper.mean(axis=0, keepdims=True), [0, 0, -0.005]), PEARL)

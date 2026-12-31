"""Fold a continuous shirt collar from the two front points around the neck."""

import numpy as np

from complexion import fade
from dresses.applique import Surface
from dresses.bindings import shifted
from dresses.shell import loops, unit
from gltf import normals
from underwear.panels import BAND, STITCH


def stand(shell, height):
    """Follow the neckline between two equal-height stops on the V."""
    points = shell.rows[0]
    neck = max(loops(shell.faces[0]), key=lambda edge: points[edge, 1].mean())
    edge = points[np.roll(neck, -points[neck, 1].argmin())]
    first, last = np.flatnonzero(edge[:, 1] > height)[[0, -1]]
    for i, j in ((first - 1, first), (last + 1, last)):
        edge[i] += (edge[j] - edge[i]) * (height - edge[i, 1]) / (edge[j, 1] - edge[i, 1])
    edge = edge[first - 1:last + 2]
    length = np.linalg.norm(np.diff(edge[:, :3], axis=0), axis=1)
    path = np.cumsum(np.r_[0, length])
    sample = np.linspace(0, path[-1], 81)
    return np.column_stack([np.interp(sample, path, values) for values in edge.T])


def drape(shell, tip, z):
    """Blend each collar point into the actual cloth surface, leaving the shoulder fold free."""
    for back, weight in ((False, fade(-0.057, -0.088, z)), (True, fade(0.031, 0.058, z))):
        area = weight > 0
        pinned = Surface(shell, back).pin(tip[area, :2], 0.007)
        tip[area] += weight[area, None] * (pinned - tip[area])
    for _ in range(4):
        tip[1:-1] = (tip[:-2] + 2 * tip[1:-1] + tip[2:]) / 4


def settle(shell, row, z, height):
    """Lay a wide fold onto the shoulders and the back, following the nearest cloth in every pose."""
    values, faces = np.vstack(shell.rows), np.vstack(shell.faces)
    used = np.unique(faces)
    cloth, normal = values[used], normals(values[:, :3], faces)[used]
    distance = np.linalg.norm(row[:, None, :3] - cloth[None, :, :3], axis=2)
    near = np.argsort(distance, axis=1)[:, :6]
    share = 1 / (np.take_along_axis(distance, near, axis=1) + 0.002)
    share /= share.sum(axis=1, keepdims=True)
    rested = np.einsum("ij,ijk->ik", share, cloth[near])
    rested[:, :3] += height * unit(np.einsum("ij,ijk->ik", share, normal[near]))
    row += fade(-0.088, -0.057, z)[:, None] * (rested - row)
    for _ in range(3):
        row[1:-1] = (row[:-2] + 2 * row[1:-1] + row[2:]) / 4


def collar(shell, y, style, roles=(STITCH, BAND, STITCH), rest=None):
    """Shape the turned-down ends into pointed leaves or the upper half of a notch.
    A collar on a wide neck rests its outer edge at the given height above the shoulders."""
    lapel = style == "lapel"
    stop = {"shirt": 0.051, "lapel": 0.037, "polo": 0.031}[style]
    edge = stand(shell, y - stop)
    x, h, z = edge[:, :3].T
    front = fade(-0.043, -0.127, z)
    shoulder = fade(0.010, 0.085, h - y)
    radial = unit(np.column_stack((x, np.zeros_like(h), z + 0.026)))
    stand_up = shifted(edge, 0.004 * radial)
    stand_up[:, 1] += 0.010 - 0.006 * front
    turn = shifted(stand_up, 0.008 * radial + [0, -0.004, 0])
    tip = shifted(edge, (0.018 + 0.026 * shoulder)[:, None] * radial)
    tip[:, 0] += np.sign(x) * front * (0.045 if lapel else 0.031)
    tip[:, 1] += -0.037 + 0.027 * shoulder + front * (0.043 if lapel else -0.017)
    drape(shell, tip, z)
    if rest:
        settle(shell, tip, z, rest)
    inner = shifted(edge, -0.005 * radial + [0, -0.010, 0])
    shell.facing([stand_up, turn, 0.09 * turn + 0.91 * tip, tip], roles, inner, closed=False)

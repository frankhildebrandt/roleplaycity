"""Carnival unicorn with a candy twist horn, a swept fringe and a ribbon tail."""

import numpy as np

from . import faces
from .fabric import ACCENT, PEARL, SEQUIN
from .plush import GOLD, IRIS, MILK, PLUSH, ROSE, SEA, Plush, cap


RAINBOW = (ROSE, GOLD, SEA, IRIS, ACCENT)
COLLAR_TOP = 0.074


def twist(head):
    """Wrap a narrowing ivory spiral around the golden horn."""
    root, tip = np.array([0, 0.118, -0.123]), np.array([0, 0.359, -0.188])
    head.cord(np.linspace(root, tip, 6), [0.048, 0.040, 0.033, 0.022, 0.011, 0.002], GOLD, 15)
    t = np.linspace(0.048, 0.951, 61)
    angle = t * 9 * np.pi
    offset = np.column_stack((np.cos(angle), 0.26 * np.sin(angle), np.sin(angle)))
    spiral = root + np.outer(t, tip - root) + (0.047 - t * 0.046)[:, None] * offset
    head.cord(spiral, 0.009 - 0.007 * t, MILK, 6)
    head.oval(tip, [0.010, 0.014, 0.010], GOLD, 9, 6)


def mane(head):
    """Curve overlapping locks around the ears and leave a clear view of both eyes."""
    for i, dye in enumerate(RAINBOW):
        x = (i - 2) * 0.031
        head.curl([[x, 0.112, -0.070], [x, 0.175, -0.032], [x, 0.206, 0.060],
                   [1.32*x, 0.156, 0.151], [1.65*x, 0.030, 0.199],
                   [2*x - 0.010, -0.096, 0.211], [2*x + 0.026, -0.190, 0.237],
                   [2*x + 0.013, -0.284 + abs(x), 0.274]],
                  [0.031, 0.037, 0.032, 0.046, 0.048, 0.043, 0.034, 0.003], dye, 7)
    for side in (-1, 1):
        for i, dye in enumerate((SEA, IRIS, ROSE)):
            path = np.array([[0.016, 0.146, -0.042], [0.041, 0.169, -0.104], [0.100, 0.130, -0.121],
                             [0.155, 0.077, -0.101], [0.184, -0.014, -0.069],
                             [0.208, -0.112, -0.031], [0.173, -0.187 + i * 0.031, 0.060]])
            path[:, 0] = (path[:, 0] + i * 0.008) * side
            path[:, 2] += 0.034 * i
            head.curl(path, [0.017, 0.031, 0.025, 0.026, 0.031, 0.023, 0.003], dye, 7)


def glint(head, center, size):
    """Sew a small four-pointed flash onto each cheek."""
    angle = np.arange(8) * np.pi / 4
    radii = size * np.where(np.arange(8) % 2, 0.29, 1)
    points = np.column_stack((radii * np.sin(angle), radii * np.cos(angle), np.zeros(8)))
    centre = head.origin + center
    points[:, 2] += np.sign(center[0]) * points[:, 0] * 0.76
    edge = head.shell.add(head.skin(centre + points))
    cap(head.shell, edge, head.skin(centre[None] - [0, 0, 0.006])[0], MILK)


def headpiece(head):
    """Attach the horn, cheek stars and rainbow mane to the removable hood."""
    head.oval([0, 0, 0], [0.199, 0.191, 0.199], PLUSH + SEQUIN, 24, 15)
    head.oval([0, -0.026, -0.132], [0.119, 0.124, 0.138], PLUSH + SEQUIN, 17, 11)
    faces.ears(head, False)
    faces.eyes(head, 0.102, 0.015, -0.167, IRIS, 1.06, True)
    faces.muzzle(head, [0, -0.074, -0.235], [0.124, 0.085, 0.086], ROSE)
    for side in (-1, 1):
        head.oval([side * 0.133, -0.049, -0.146], [0.034, 0.024, 0.009], ACCENT, 10, 5, yaw=side * 0.78)
        glint(head, [side * 0.133, -0.049, -0.164], 0.020)
    twist(head)
    mane(head)


def dress(shell, block, neck):
    """Seat the sequinned hood above a rose collar and a cabochon clasp."""
    neck.loft([(0, -0.117, 0, 0.137, 0.125), (0, -0.051, -0.010, 0.134, 0.122),
               (0, -0.036, -0.010, 0.140, 0.122), (0, -0.004, -0.009, 0.119, 0.125),
               (0, COLLAR_TOP, -0.014, 0.097, 0.117)], [PLUSH + SEQUIN, GOLD, ROSE, PLUSH + SEQUIN], 20)
    neck.oval([0, -0.043, -0.144], [0.038, 0.038, 0.024], GOLD, 11, 6)
    neck.oval([0, -0.042, -0.165], [0.023, 0.023, 0.013], SEA + PEARL, 9, 6)
    shell.headpiece(headpiece, Plush(shell, block.model, "head", (0, 0.061, -0.019)))
    tail = Plush(shell, block.model, "pelvis")
    for i, dye in enumerate(RAINBOW):
        x = (i - 2) * 0.038
        path = [[0, 0.023, 0.080], [0.50*x, 0.052, 0.165], [x - 0.055, 0.093, 0.264],
                [x - 0.105, 0.022, 0.356], [x - 0.125, -0.110, 0.397],
                [x - 0.171, -0.245, 0.403], [x - 0.246, -0.356, 0.372],
                [x - 0.228, -0.466 + abs(x), 0.280]]
        tail.curl(path, [0.028, 0.032, 0.041, 0.048, 0.047, 0.038, 0.031, 0.003], dye, 7)


def fold(points):
    """Turn the upper sequin band down under the chin when the human face is exposed."""
    rim = np.isclose(points[:, 1], COLLAR_TOP)
    assert rim.sum() == 21
    delta = np.zeros_like(points)
    delta[rim, 1] = -0.060 + 0.07 * points[rim, 2]
    delta[rim, 2] = -0.21 * points[rim, 2]
    return delta

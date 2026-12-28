"""A long-necked festival giraffe with tufted ossicones, a short mane and a brush tail."""

import numpy as np

from . import faces, flecks
from .fabric import ACCENT, PEARL
from .plush import GOLD, MILK, PLUSH, ROSE, Plush


BASE, ROLL = -0.102, -0.042


def tuck(points):
    """Round the exposed lower edge into a shirt instead of flaring over the shoulders."""
    x, y, z = points.T
    hem, roll = np.isclose(y, BASE), np.isclose(y, ROLL)
    assert hem.sum() == 19 and roll.sum() == 18
    delta = np.zeros_like(points)
    delta[hem, 0] = -0.41 * x[hem]
    delta[hem, 1] = 0.051 + 0.22 * z[hem]
    delta[hem, 2] = -0.52 * z[hem] - 0.020
    delta[roll, 0] = -0.08 * x[roll]
    delta[roll, 1] = 0.019 + 0.16 * z[roll]
    delta[roll, 2] = -0.12 * z[roll] - 0.010
    return delta


def headpiece(head):
    """Set the horns behind the brow and taper the bridge into a wide velvet muzzle."""
    head.oval([0, 0, 0], [0.179, 0.158, 0.168], PLUSH, 22, 14)
    head.oval([0, -0.035, -0.111], [0.117, 0.119, 0.114], PLUSH, 16, 10)
    faces.ears(head, True)
    for side in (-1, 1):
        horn = np.array([[0.068, 0.106, 0.026], [0.077, 0.169, 0.022], [0.093, 0.220, 0.012]])
        horn[:, 0] *= side
        head.cord(horn, [0.042, 0.025, 0.021], PLUSH, 10)
        head.oval(horn[-1], [0.037, 0.034, 0.035], ACCENT, 11, 6)
        for x, y, z, r in ((0.041, 0.094, -0.128, 0.023), (0.120, -0.063, -0.102, 0.022),
                           (0.169, 0.002, 0.038, 0.039), (0.110, 0.058, 0.112, 0.038)):
            angle = np.arctan2(x, -z) * side
            head.oval([side * x, y, z], [r, r * 0.77, 0.009], ACCENT, 7, 4, side * 0.31, angle)
    for i in (-1, 0, 1):
        crest = [[i * 0.025, 0.132, -0.044], [i * 0.033, 0.163, -0.047],
                 [i * 0.033 + 0.014, 0.193 - 0.016 * abs(i), -0.082]]
        head.cord(crest, [0.021, 0.023, 0.003], ACCENT, 8)
    faces.eyes(head, 0.096, 0.015, -0.145, ACCENT, 0.87)
    faces.muzzle(head, [0, -0.081, -0.187], [0.140, 0.078, 0.105], MILK)
    for side in (-1, 1):
        head.oval([side * 0.131, -0.035, -0.119], [0.021, 0.012, 0.008], ROSE, 8, 5, yaw=side * 0.72)


def mane(neck):
    """Keep the spotted extension and the mane with the head when it is lifted off."""
    neck.loft([(0, BASE, 0, 0.130, 0.111), (0, ROLL, 0, 0.115, 0.109),
               (0, 0.055, 0, 0.099, 0.099), (0, 0.149, -0.009, 0.093, 0.097),
               (0, 0.244, -0.030, 0.102, 0.102)], PLUSH, 18)
    for i in range(3):
        y = 0.016 + 0.069 * i
        for j in range(7):
            a = 2 * np.pi * j / 7 + 0.39 * i
            r = 0.102 - 0.007 * min(1, i)
            neck.oval([r * np.sin(a), y, -r * np.cos(a) - i * 0.004],
                      [0.033, 0.024, 0.005], ACCENT, 7, 4, 0.24 * (-1)**j, a)
    for i in range(6):
        neck.oval([0, 0.036 * i, 0.102 - i * 0.003], [0.028, 0.040, 0.036], ACCENT, 8, 5)


def dress(shell, block, neck):
    """Leave the gold collar, chest spots and brush tail on the suit."""
    flecks.spots(shell)
    shell.headpiece(mane, neck)
    neck.loft([(0, -0.070, -0.022, 0.151, 0.128), (0, -0.054, -0.022, 0.153, 0.131),
               (0, -0.025, -0.012, 0.127, 0.119)], [GOLD, ACCENT], 20)
    neck.oval([0, -0.054, -0.155], [0.032, 0.034, 0.014], GOLD, 12, 6)
    neck.oval([0, -0.054, -0.168], [0.018, 0.020, 0.006], ACCENT + PEARL, 10, 5)
    shell.headpiece(headpiece, Plush(shell, block.model, "head", (0, 0.179, -0.026)))
    tail = Plush(shell, block.model, "pelvis")
    tail.curl([[0, 0.019, 0.086], [0.035, 0.004, 0.181], [0.093, -0.057, 0.262],
               [0.179, -0.154, 0.303], [0.225, -0.218, 0.285]],
              [0.032, 0.026, 0.022, 0.016, 0.012], PLUSH, 10)
    for i in (-1, 0, 1):
        tail.curl([[0.217, -0.206, 0.289], [0.234 + i * 0.021, -0.258, 0.270],
                   [0.233 + i * 0.023, -0.341 + abs(i) * 0.024, 0.221]],
                  [0.015, 0.029, 0.003], ACCENT, 8)

"""Original stitched marks. Gegenlitze uses the actual pin on the repaired bell-bottoms."""

import numpy as np

from bottoms.hardware import Mount
from swimwear.tailor import EDGE
from underwear.panels import BAND, STITCH


def imprint(back, centre):
    """Satzkontor pairs the two corners of a typesetter's frame."""
    for sign in (-1, 1):
        angle = np.array([[-15, -5], [-15, 9], [-12, 12], [4, 12]])
        back.tape(centre + sign * angle * 0.001, 0.0035, STITCH)


def ramp(back, centre):
    """Rollensturz places a small wheel over the curve of a quarter pipe."""
    t = np.linspace(0, np.pi / 2, 10)
    path = centre + np.column_stack((0.032 * np.sin(t) - 0.016, 0.017 - 0.032 * np.cos(t)))
    back.tape(path, 0.005, BAND, 0.006)
    Mount(back, centre + [-0.007, 0.006], 0.007).ring((1, 0), 8, 8, 1.8)


def hook(back, centre):
    """Kranlasche threads a flat lifting hook through a small eye."""
    path = np.array([[-3, 10], [-3, -6], [0, -11], [6, -13], [11, -9], [12, -3]])
    back.tape(centre + 0.001 * path, 0.0045, STITCH, 0.006)
    Mount(back, centre + [-0.003, 0.011], 0.007).ring((1, 0), 5, 5, 1.6)


def arch(front, centre):
    """Bogenhain nests two contour lines on the thigh."""
    t = np.linspace(0, np.pi, 11)
    for radius in (0.011, 0.020):
        path = centre + radius * np.column_stack((np.cos(t), np.sin(t)))
        front.tape(path, 0.004, BAND)


def gauge(front, centre):
    """Pegelzug's two marks rise from a single wave."""
    x = np.linspace(-0.027, 0.027, 13)
    front.tape(centre + np.column_stack((x, 0.005 * np.sin(x * 114))), 0.004, EDGE)
    for dx, height in ((-0.007, 0.018), (0.004, 0.028)):
        front.tape(centre + np.linspace([dx, 0.006], [dx, height], 4), 0.004, EDGE)

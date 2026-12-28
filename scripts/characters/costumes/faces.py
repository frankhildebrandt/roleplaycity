"""Sewn eye rims, shaped muzzles and raised smiles for the three mascot heads."""

import numpy as np

from .fabric import ACCENT, SEQUIN
from .plush import GOLD, INK, MILK, PLUSH, ROSE


def eyes(head, x, y, z, color, size=1, lashes=False):
    """Turn the eyes around the muzzle and place both catchlights on the same side."""
    for side in (-1, 1):
        angle = 0.41 * side
        centre = np.array([side * x, y, z])
        up = np.array([0, 1, 0])
        forward = np.array([np.sin(angle), 0, -np.cos(angle)])
        across = np.cross(forward, up)
        for depth, radius, dye in (
            (0, (0.046, 0.054, 0.019), INK),
            (0.005, (0.043, 0.048, 0.020), MILK),
            (0.015, (0.032, 0.042, 0.019), color),
            (0.023, (0.023, 0.031, 0.015), INK),
        ):
            head.oval(centre + forward * depth * size, np.array(radius) * size, dye, 16, 8, yaw=angle)
        for dx, dy, radius in ((-0.009, 0.013, 0.0105), (0.010, -0.010, 0.0045)):
            depth = 0.024 + 0.015 * np.sqrt(1 - (dx / 0.023)**2 - (dy / 0.031)**2)
            point = centre + size * (forward * depth + up * dy + across * dx)
            radii = np.array([radius, radius, 0.42 * radius]) * size
            head.oval(point, radii, MILK, 9, 4, yaw=angle)
        if lashes:
            for i in range(3):
                root = centre + size * (across * side * (0.042 - i * 0.006) + up * (0.012 + 0.011 * i))
                head.cord([root, root + across * side * 0.014 + up * 0.009,
                           root + across * side * 0.022 + up * (0.020 + i * 0.005)],
                          [0.006, 0.004, 0.001], INK, 5)
        else:
            brow = centre + up * 0.065 * size - forward * 0.021
            border = across * 0.022 - up * (0.002 * side)
            head.curl([brow - border, brow + up * 0.012, brow + border], [0.002, 0.007, 0.002], INK, 6)


def muzzle(head, center, radii, material, bear=False):
    """Lay the embroidery directly on the padded surface, including the corners of the grin."""
    head.oval(center, radii, material, 20, 12)

    def pin(x, y, lift=0.002):
        z = -np.sqrt(1 - x**2 - y**2)
        return center + np.array(radii) * [x, y, z] - [0, 0, lift]

    if bear:
        head.oval(pin(0, 0.34), [0.053, 0.035, 0.028], INK, 14, 8)
        head.oval(pin(-0.15, 0.46, 0.025), [0.013, 0.006, 0.005], MILK, 7, 4)
        head.cord([pin(0, y) for y in np.linspace(0.25, -0.15, 5)], 0.004, INK)
        for side in (-1, 1):
            arc = [pin(side * t * 0.48, -0.13 - 0.22 * np.sin(t * np.pi)) for t in np.linspace(0, 1, 9)]
            head.cord(arc, 0.004, INK)
    else:
        for side in (-1, 1):
            head.oval(pin(0.43 * side, 0.24), [0.012, 0.017, 0.007], INK,
                      9, 6, -0.47 * side, 0.42 * side)
        arc = [pin(t * 0.57, -0.36 + 0.23 * t**2) for t in np.linspace(-1, 1, 11)]
        head.cord(arc, [0.002] + [0.0045] * 9 + [0.002], INK)


def bear(head):
    """Make a broad teddy face with round double-layer ears and a contrasting muzzle."""
    head.oval([0, 0, 0], [0.226, 0.198, 0.189], PLUSH, 24, 15)
    for side in (-1, 1):
        head.oval([side * 0.166, 0.147, 0.008], [0.085, 0.088, 0.056], PLUSH, 13, 9)
        head.oval([side * 0.168, 0.151, -0.030], [0.057, 0.058, 0.023], ACCENT, 12, 7)
        head.oval([side * 0.135, -0.040, -0.148], [0.028, 0.016, 0.009], ROSE, 10, 6, yaw=side * 0.61)
    eyes(head, 0.088, 0.025, -0.172, GOLD, 0.85)
    muzzle(head, [0, -0.056, -0.177], [0.121, 0.094, 0.073], ACCENT, True)


def ears(head, long):
    """Taper two cupped ear leaves away from the crown."""
    for side in (-1, 1):
        tilt = side * (-1.10 if long else -0.45)
        x, y = (0.178, 0.103) if long else (0.120, 0.152)
        head.oval([x * side, y, 0], [0.052, 0.102, 0.038], PLUSH if long else PLUSH + SEQUIN, 11, 8, tilt)
        head.oval([x * side, y, -0.026], [0.031, 0.077, 0.018], ROSE, 9, 6, tilt)

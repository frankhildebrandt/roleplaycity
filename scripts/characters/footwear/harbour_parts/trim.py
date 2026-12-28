"""Shaped heel seats, curved seams and bindings for the harbour boots."""

import numpy as np

from footwear import SHADE, SOLE, THREAD


def heel(s, profile, role=SHADE):
    """Round the corners of a stacked heel and let its breast slope under the arch."""
    a = np.arange(16) * np.pi / 8
    arc = np.c_[np.sin(a), np.zeros_like(a), np.cos(a)]
    arc = np.sign(arc) * np.abs(arc) ** 0.7
    rings = [arc * [width * s.width, 1, depth] + [1, y, z] for y, width, depth, z in profile]
    s.loft(SOLE, rings[:2])
    s.loft(role, rings[1:])


def apron(s, role=THREAD, radius=1.6):
    """Stitch a rounded U from one quarter around the toe box to the other."""
    side = [(135, 0.92), (147, 0.88), (162, 0.84), (183, 0.82), (201, 0.80),
            (218, 0.76), (232, 0.69), (241, 0.56), (246, 0.34)]
    path = []
    for z, t in [*side, (248, 0), *((z, -t) for z, t in reversed(side))]:
        cx, width, _, _ = s.section(z)
        x = cx + t * width
        path.append((x, s.top(z, x) + radius * 0.55, z))
    s.tube(role, path, radius)
    return np.array(path)


def piping(boot, role, y, lift, radius):
    """Close the binding on the same ring used by the underlying leather."""
    loop = boot.ring(y, lift)
    boot.shoe.tube(role, [*loop, loop[0]], radius, 5)


def contour(boot, height, lift):
    """Sample a seam whose height varies around the leg, following the actual shaft."""
    return np.array([boot.at(height(a), np.degrees(a), lift) for a in boot.angles])

"""Separate sculpted heels. The rear of each ground ring also defines the roll pivot."""

import numpy as np

from footwear import ACCENT, GOLD, MAIN, SHADE, SOLE
from footwear.geometry import strips


def stack(s, role, *levels, flutes=0):
    """Turn a heel about the common axis, optionally cutting shallow vertical flutes."""
    a = np.arange(32 if flutes else 16) * (np.pi / (16 if flutes else 8))
    arc = np.c_[np.sin(a), np.zeros_like(a), np.cos(a)]
    arc *= 1 - flutes * (np.arange(len(a)) % 2)[:, None]
    s.loft(role, [arc * [width * s.width, 1, depth] + [1, y, 44] for y, width, depth in levels])


def waisted(s, radius, waist, role=MAIN, flutes=0):
    """Join the flared foot and breast of a turned heel through a narrow waist."""
    base = (4, radius + 1, radius + 1)
    neck = (s.heel * 0.47, waist, waist + 1)
    stack(s, SOLE, (0, radius, radius), base)
    stack(s, role, base, (9, radius, radius), (s.heel * 0.27, waist + 1, waist + 2), neck,
          (s.heel * 0.72, waist + 2, waist + 4), (s.heel * 0.92, 18, 24), (s.heel + 1, 28, 33),
          flutes=flutes)
    stack(s, GOLD, (4, radius + 1.4, radius + 1.4), (7, radius + 1.4, radius + 1.4))


def outline():
    """Trace the same paired lobes on the heel and its small enamel brooch."""
    half = np.array([(0, 13), (6, 23), (14, 29), (24, 29), (32, 24), (37, 15),
                     (37, 5), (33, -5), (25, -15), (15, -25), (5, -34), (0, -38)])
    return np.vstack((half, half[-2:0:-1] * [-1, 1]))


def heart_frame(s):
    """Bridge the two lobes to the seat and bevel the inside of a through-cut heart."""
    stack(s, SOLE, (0, 11, 12), (4, 12, 13))
    stack(s, GOLD, (4, 12, 13), (9, 12, 12), (12, 9, 8))
    stack(s, SHADE, (70, 19, 30), (77, 25, 34), (s.heel + 1, 30, 37))
    z, y = outline().T
    width = 12 + y * 0.12

    def edge(role, *profile):
        rings = [np.c_[1 + x * width, 45 + y * r, 44 + z * r] for x, r in profile]
        s.mesh(role, rings, strips(len(rings), len(y), True))

    edge(MAIN, (-1, 0.94), (-0.8, 1), (0.8, 1), (1, 0.94))
    edge(ACCENT, (1, 0.94), (1, 0.71))
    edge(GOLD, (1, 0.71), (0.8, 0.62), (-0.8, 0.62), (-1, 0.71))
    edge(ACCENT, (-1, 0.71), (-1, 0.94))

"""A zippered street runner on three open transverse shock absorbers."""

import numpy as np

from footwear import ACCENT, LIGHT, LINING, METAL, SHADE, SOLE
from footwear.geometry import strips
from footwear.street_parts.trim import instep

from .soles import sole
from .upper import Upper


def chamber(s, center, reach):
    """Bevel both mouths of a hollow oval and leave the daylight path unobstructed."""
    a = np.arange(20) * np.pi / 10
    x, y = np.sin(a), np.cos(a)

    def ring(side, size, inset):
        z = center + size * (reach * x + 5 * y)
        return np.c_[s.edge(z, side) * (1 - inset), 17 + 15 * size * y, z]

    def wall(role, *rings):
        s.mesh(role, rings, strips(len(rings), len(a), True)[:, ::-1])

    wall(SOLE, ring(1, 1, 0.05), ring(-1, 1, 0.05))
    wall(ACCENT, ring(-1, 1, 0.05), ring(-1, 0.92, 0), ring(-1, 0.62, 0), ring(-1, 0.53, 0.06))
    wall(LINING, ring(-1, 0.53, 0.06), ring(1, 0.53, 0.06))
    wall(ACCENT, ring(1, 0.53, 0.06), ring(1, 0.62, 0), ring(1, 0.92, 0), ring(1, 1, 0.05))


def zip_runner(s):
    """Sweeping welded panels meet a diagonal zip at the outside shoulder."""
    sole(s, 40, 6, 1.08, 7, [(0, 6), (9, 0), (17, 0), (25, 15), (33, 28), (149, 28),
                             (166, 25), (178, 8), (191, 0), (219, 0), (263, 9)], rim=LIGHT, flare=2)
    for z, reach in ((47, 24), (98, 26), (150, 25)):
        chamber(s, z, reach)
    tread = []
    for z in (12, 25, 50, 80, 105, 135, 165, 190):
        left, right = s.edge(z, -1), s.edge(z)
        tread.append([(0.88 * left, 0, z), (0.88 * right, 0, z), (0.98 * right, 2, z),
                      (0.98 * right, 5, z), (0.98 * left, 5, z), (0.98 * left, 2, z)])
    s.loft(SOLE, tread)
    u = Upper(s, 117, 118, 41, back=5, scoop=12)
    u.roll(LINING, 5)
    u.panel(SHADE, [(6, 18, 89), (17, 15, 90), (42, 39, 90), (69, 61, 90),
                    (94, 59, 90), (117, 31, 90), (138, 32, 90), (164, 47, 89),
                    (192, 65, 89), (221, 78, 90), (243, 85, 90)])
    u.seam(ACCENT, [(19, 34), (40, 55), (64, 75), (83, 78), (100, 66), (118, 46),
                    (139, 43), (157, 53), (178, 72), (201, 83)], 2.3, 3)
    path = [(118, -4), (127, -1), (139, 6), (153, 12), (168, 16), (185, 17), (201, 14), (218, 9)]
    for shift in (-4.2, 4.2):
        s.tube(SOLE, [instep(s, z, x + shift, 1.7) for z, x in path], 3.5, 6)
    s.tube(METAL, [instep(s, z, x, 3.2) for z, x in path], 2.1, 5)
    tab = [(124, -7, 6), (120, -3, 9), (124, 1, 11), (143, 9, 10), (147, 6, 9),
           (147, 0, 9), (143, -2, 10), (124, -7, 6)]
    s.tube(METAL, [instep(s, z, x, h) for z, x, h in tab], 2.3, 6)

"""Cushioned road shoes, low gum courts and padded high-tops."""

import numpy as np

from footwear import ACCENT, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD

from .trim import arch, binding, flank, lace, panel, patch, stud, toecap, tongue


def tread(s, side):
    """Split the rubber into beveled pods underneath the foam midsole."""
    for z in (18, 45, 72, 131, 158, 185, 212, 239):
        rings = []
        for depth in (z - 10, z, z + 10):
            x = s.edge(depth, side)
            y = max(0, s.bed(depth) - s.height) if depth > 190 else 0
            rings.append([(x + side * dx, y + dy, depth)
                          for dx, dy in ((-6, 0), (0, 0), (3, 4), (2, 9), (-5, 10))])
        s.loft(ACCENT if z in (45, 185) else SOLE, rings)


def pull_loop(s):
    """Keep the back of the webbing on the inside of the bend."""
    path = np.array([(64, 2), (89, 5), (115, -3), (120, 4), (108, 13), (99, 16)])
    normal = np.gradient(path, axis=0)[:, ::-1] * [-1, 1]
    inner = path + 3 * normal / np.linalg.norm(normal, axis=1, keepdims=True)
    s.loft(ACCENT, [[(-7, *p), (7, *p), (7, *q), (-7, *q)] for p, q in zip(path, inner)])


def runner(s):
    s.sole(height=21, heel=10, style="wedge", width=1.03, toe=5)
    s.upper(collar=104, throat=119, toe=41)
    binding(s, SHADE, 4)
    pull_loop(s)
    tongue(s, SHADE, [(119, 26, 7), (132, 25, 4), (151, 24, 3), (170, 22, 3), (189, 15, 1)])
    lace(s, [(128, 22), (142, 21), (156, 20), (170, 19), (184, 17)], LIGHT, 2.4, ACCENT, rise=5)
    for side in (-1, 1):
        tread(s, side)
        panel(s, side, SHADE, [(6, 31, 57), (17, 31, 83), (39, 31, 76), (60, 31, 54),
                               (84, 31, 40), (99, 30, 34)])
        panel(s, side, ACCENT, [(65, 31, 37), (77, 32, 46), (96, 38, 63), (110, 53, 78),
                                (123, 68, 87), (131, 79, 91)], 3.8)
        panel(s, side, ACCENT, [(97, 30, 35), (114, 28, 57), (132, 42, 75),
                                (145, 55, 83), (154, 52, 80), (164, 37, 62),
                                (174, 26, 47), (190, 21, 33), (204, 21, 26)])
        s.tube(LIGHT, [flank(s, side, z, y, 2) for z, y in ((7, 57), (18, 74), (41, 66), (67, 45))],
               1.8, sides=4)


def indoor(s):
    s.sole(height=12, width=0.99, role=GUM, rim=GUM)
    s.upper(collar=91, throat=122, toe=36)
    binding(s, ACCENT, 2.5)
    seam = [(a, 249 - 44 * (abs(a) / 90) ** 2) for a in range(-90, 91, 15)]
    toecap(s, GUM, seam)
    s.tube(THREAD, [arch(s, z, a, 3) for a, z in seam], 1.4, sides=4)
    tongue(s, SHADE, [(122, 29, 3), (144, 30, 2), (167, 28, 2), (186, 23, 1)])
    lace(s, [(133, 18), (149, 18), (165, 16), (181, 14)], ACCENT, offset=8)
    for side in (-1, 1):
        panel(s, side, ACCENT, [(19, 51, 67), (43, 42, 75), (70, 38, 73),
                                (95, 29, 64), (126, 20, 46), (150, 15, 23)])
        for z in (49, 64, 79, 94, 109):
            y = 55 - 0.18 * (z - 49)
            s.tube(SHADE, [flank(s, side, z + d, y + d, 2.5) for d in (-5, 0, 5)], 2, sides=4)
        for z in (184, 198, 212, 226):
            s.tube(THREAD, [arch(s, z + d, side * a, 0.9) for a, d in
                            ((0, 10), (13, 9), (24, 5), (36, -3), (48, -14), (63, -21), (81, -24))],
                   1.4, sides=4)


def cuff(s):
    """Turn a high padded ankle opening back into its lining."""
    angles = np.arange(24) * (np.pi / 12)

    def ring(y, extra):
        return np.array([s.leg(y + 6 * np.cos(a), a, extra) for a in angles])

    ankle, rim = ring(132, 8), ring(151, 8)
    s.loft(MAIN, [s.collar, ankle], caps=False)
    s.loft(ACCENT, [ankle, ring(135, 11), ring(148, 11), rim], caps=False)
    s.loft(LINING, [rim, ring(155, 4), ring(153, -2), ring(131, -3)], caps=False)
    tab = [[s.leg(y, a, 13) for a in np.linspace(0.7, 1.6, 6)] for y in (137, 147)]
    patch(s, LIGHT, tab, [-3, 0, -2])
    front = [[s.leg(y, a, 14) for a in np.linspace(-0.49, 0.49, 7)] for y in (117, 137, 157, 167)]
    patch(s, SHADE, front, [0, 0, -9])
    for sign in (-1, 1):
        s.tube(LIGHT, [s.leg(127 + t * 9, sign * t * 0.48, 14 + (4 + sign * 2) * (1 - t * t))
                       for t in np.linspace(-1, 1, 5)], 3, sides=5)


def basketball(s):
    s.sole(height=23, width=1.07, toe=4, role=ACCENT)
    s.upper(collar=122, throat=117, toe=46)
    cuff(s)
    tongue(s, SHADE, [(117, 29, 9), (132, 28, 7), (152, 28, 5), (172, 26, 5), (193, 21, 1)])
    lace(s, [(125, 24), (141, 23), (157, 23), (173, 21), (189, 19)], LIGHT, 3, METAL, rise=6)
    for side in (-1, 1):
        panel(s, side, LIGHT, [(23, 39, 101), (47, 42, 107), (69, 45, 101), (97, 49, 87),
                               (120, 56, 76), (137, 58, 64)])
        panel(s, side, ACCENT, [(6, 23, 64), (18, 23, 100), (35, 23, 86), (55, 23, 53),
                                (79, 23, 38), (108, 23, 32), (130, 23, 27)], 4)
    seam = [(a, 248 - 79 * (abs(a) / 90) ** 2) for a in range(-90, 91, 15)]
    toecap(s, ACCENT, seam)
    for z, count in ((202, 5), (215, 4), (227, 3)):
        for x in (np.arange(count) - (count - 1) / 2) * 13:
            stud(s, LINING, z, x, 2.5)

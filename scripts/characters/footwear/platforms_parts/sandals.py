"""Open cuts with a carved wedge, a swept heel, twin piers or a stack of lenses."""

from math import cos, pi, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LINING, MAIN, METAL, SHADE, SOLE
from footwear.extra_parts.heels import stack
from footwear.geometry import unit
from footwear.summer_parts.straps import ankle, band, buckle, stud
from footwear.summer_parts.uppers import bind, toe, vamp

from .heels import block
from .last import anchor, instep, settle
from .soles import platform


def sandbar(s):
    """Bridge the hollowed wood with a flexible rubber strip and drape a fringed apron."""
    arch = [(0, 9), (12, 0), (33, 0), (43, 4), (55, 24), (70, 32), (87, 35),
            (103, 32), (117, 24), (132, 7), (144, 0), (218, 0)]
    platform(s, 41, 43, 1.055, 9, arch, [(SOLE, 0.1, 0.99), (GUM, 0.8, 1), (ACCENT, 0.93, 1.01)])
    block(s, SOLE, (0, 84, 27, 60), (3, 84, 30, 65), (7, 84, 29, 65))
    front, _ = vamp(s, 138, 158, 0.56, 1.8, 29, wing=21)
    piping = front.copy()
    piping[[0, -1]] += [[-2, -2.5, 0], [2, -2.5, 0]]
    bind(s, piping, ACCENT, 3.2)

    def apron(t, d, h):
        arch = t * pi / 2
        outward = np.array([sin(arch), cos(arch), 0])
        return toe(s, t, 172 + 12 * t + d, 0.56) + (h + 1) * outward

    for i in range(-4, 5):
        length = 28 - 3 * abs(i)
        edge = [(-0.047, 0), (0.047, 0), (0.047, 2), (-0.047, 2)]
        s.loft(ACCENT, [[apron(i * 0.105 + dt, d, h + rise) for dt, h in edge]
                        for d, rise in ((0, 1), (9, 2), (length, 1.6))])
    band(s, MAIN, apron, np.linspace(-0.88, 0.88, 19), 13, 4.5)
    for side in (-1, 1):
        stud(s, apron, side * 0.76, GOLD, 5.4)
    settle(s)


def stays(s, cuff, z, width, role):
    """Bury the ends inside the heel seat and taper into the ankle strap."""
    for side in (-1, 1):
        def stay(t, d, h):
            base = anchor(s, side, z + d, h)
            end = cuff(side * (pi / 2 - d / 48), -4, 0.2 + 0.4 * h)
            bow = 8 * sin(pi * t) * (1 - t)
            return (1 - t) * base + t * end + [side * bow, 0, 0]

        band(s, role, stay, np.linspace(0, 1, 7), width, 3.8, 5)


def port(s):
    """Lean one diagonal sail into the ankle over a reverse-curved heel."""
    s.sole(height=36, heel=53, width=1.05, toe=3, style="custom", rim=SHADE)
    block(s, SOLE, (0, 37, 28, 22), (5, 37, 30, 24))
    block(s, ACCENT, (5, 37, 30, 24), (10, 43, 29, 24), (20, 59, 26, 22),
          (28, 64, 24, 19), (35, 62, 24, 19), (46, 50, 29, 29), (54, 43, 32, 34))
    cuff = ankle(s, 160, 20, ACCENT)
    buckle(s, cuff, 1.34, 0.28, 23)
    stays(s, cuff, 49, 25, ACCENT)

    def sail(t, d, h):
        z = 171 + 26 * t + d * (0.68 + 0.32 * cos(pi * t / 2))
        return instep(s, t, z, 0.2 + h)

    steps = np.linspace(-1, 1, 21)
    band(s, MAIN, sail, steps, 86, 5, 10)
    for edge in (-41, 41):
        s.tube(ACCENT, [sail(t, edge, 5) for t in steps], 2.4, 5)
    for t in (0.28, 0.44, 0.60):
        s.tube(GOLD, [sail(t, 0, h) for h in (4, 7.5)], 3.8, 8)


def gate(s):
    """Mount a broad, riveted T-bar on two separate heel blades."""
    s.sole(height=28, heel=57, width=1.04, toe=3, style="custom", rim=SHADE)
    for z, lean in ((21, 5), (72, -4)):
        block(s, SOLE, (0, z, 25, 10), (6, z, 28, 12))
        block(s, ACCENT, (6, z, 28, 12), (47, z + lean, 27, 10), (58, z + lean, 28, 15))
        block(s, METAL, (7, z, 28.5, 12.7), (10, z, 28.5, 12.7))
    block(s, MAIN, (49, 44, 28, 32), (58, 44, 32, 35))
    cuff = ankle(s, 165, 34, MAIN)
    stays(s, cuff, 51, 40, MAIN)
    buckle(s, cuff, 1.43, 0.33, 38, METAL)

    def bridge(t, d, h):
        return instep(s, t, 191 + d + 6 * cos(pi * t), 1 + h)

    band(s, MAIN, bridge, np.linspace(-1, 1, 19), 44, 6, 5)

    def tongue(z, d, h):
        spread = np.interp(z, (126, 155, 201), (0.27, 0.26, 0.42))
        base = instep(s, d * spread, max(z, 126), h + np.interp(z, (158, 177), (1.5, 6)))
        if z >= 126:
            return base
        top = cuff(d * 0.49, -4, h + 1)
        t = (126 - z) / 24
        return (1 - t) * base + t * top + [0, 0, 4 * sin(pi * t)]

    band(s, ACCENT, tongue, np.linspace(102, 201, 18), 2, 5.5, 9)
    for z in (110, 132, 151, 171, 191):
        across = tongue(z, 0.1, 5.5) - tongue(z, -0.1, 5.5)
        along = tongue(z - 1, 0, 5.5) - tongue(z + 1, 0, 5.5)
        normal = unit(np.cross(across, along))
        s.tube(METAL, [tongue(z, 0, 5.5) + h * normal for h in (-2, 2.2)], 4.5, 9)


def beacon(s):
    """Cushion two crossed rolls above three stacked, rounded lenses."""
    s.sole(height=32, heel=56, width=1.03, style="custom", rim=SHADE)
    stack(s, SOLE, (0, 26, 26), (5, 28, 28))
    stack(s, LINING, (5, 21, 21), (52, 21, 21), (57, 32, 35))
    for y, r, role in ((5, 29, ACCENT), (21, 34, MAIN), (37, 30, ACCENT)):
        stack(s, role, (y, r - 9, r - 9), (y + 2, r - 3, r - 3), (y + 6, r, r), (y + 10, r, r),
              (y + 14, r - 3, r - 3), (y + 16, r - 9, r - 9))
    for side in (-1, 1):
        def cushion(t, d, h):
            fill = 0.65 + 1.35 * (1 - (d / 20) ** 2) * (1 - t * t)
            overlap = (1 + side) * 4.8 * (1 - t * t) ** 5
            return instep(s, t, 179 + d + side * 34 * t, 0.4 + h * fill + overlap)

        band(s, ACCENT if side < 0 else MAIN, cushion, np.linspace(-1, 1, 21), 40, 5, 7)

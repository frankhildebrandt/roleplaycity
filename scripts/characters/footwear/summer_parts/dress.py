"""Low shoes cut from the same foot envelope with different openings and toes."""

import numpy as np

from footwear import ACCENT, GOLD, GUM, LINING, MAIN, METAL, SHADE, THREAD

from .straps import arch, band, buckle, sling
from .uppers import bind, quarters, toe, vamp


def binding(s, front, heights, trim, radius=1.6):
    """Continue the neckline of the vamp around the heel in one loop."""
    rear = quarters(s, front, heights)
    bind(s, np.vstack((rear, front[-5:2:-1])), trim, radius)


def heel_band(s, role, y, height, rx, rz):
    """Finish the transition from the replaceable heel tip to the heel itself."""
    a = np.arange(14) * np.pi / 7
    outline = np.c_[rx * s.width * np.sin(a), np.zeros_like(a), rz * np.cos(a)]
    profile = [(0, 0.82), (0.65, 1), (height - 0.65, 1), (height, 0.82)]
    s.loft(role, [outline * scale + [1, y + h, 44] for h, scale in profile], caps=False)


def ballet(s):
    """A round two-tone flat with cord loops, loose ends and a wrapped knot."""
    s.sole(height=7, heel=5, width=0.98, toe=4, style="block", rim=SHADE)
    front, seam = vamp(s, 168, 201, cap=SHADE)
    binding(s, front, [(0, 60), (45, 50), (74, 34), (120, 25), (157, 26)], ACCENT, 2.2)
    s.tube(THREAD, seam, 1, 5)
    knot = front[8] + [0, 4, 4]
    for side in (-1, 1):
        a = np.linspace(0, 2 * np.pi, 16)
        arc = np.c_[side * (2 + 11 * (1 - np.cos(a))), 3 * np.sin(a), -8 * np.sin(a)]
        s.tube(ACCENT, knot + arc, 2.65)
        tail = [[2, 0, 0], [9, 0, 4], [13, -2, 11], [17, -5, 16], [18, -7, 23 + side * 4]]
        end = knot + np.array(tail) * [side, 1, 1]
        s.tube(ACCENT, end, 2.1)
        s.tube(GOLD, end[-2:], 2.45)
    s.tube(MAIN, [knot + [0, 1, z] for z in (-5, 5)], 5.2, 10)


def espadrille(s):
    """A canvas slipper with an angled throat, woven sole and reinforced heel loop."""
    s.sole(height=23, heel=6, width=1.02, toe=5, style="wedge", role=LINING, rim=GUM)
    front, seam = vamp(s, 129, 158, 0.72, 3.2, 34)
    binding(s, front, [(0, 70), (25, 68), (70, 50), (100, 43), (120, 42)], ACCENT, 2)
    s.tube(THREAD, seam, 1.4, 5)
    tab = np.array([(15, 2), (56, 5), (70, 6), (81, 3), (84, 7), (81, 11), (65, 9)])
    normal = np.gradient(tab, axis=0)[:, ::-1] * [1, -1]
    normal /= np.linalg.norm(normal, axis=1, keepdims=True)

    def loop(i, x, h):
        y, z = tab[i] + h * normal[i]
        return x, s.bed(2) + y, z

    band(s, ACCENT, loop, range(len(tab)), 20, 2.4)
    for side in (-1, 1):
        for i in range(25):
            z = 13 + 10 * i
            rows = []
            for h, shift, scale in ((4, -5, 0.92), (5, -4, 1.018), (12, 3, 1.018),
                                    (19, -4, 1.018), (20, -5, 0.92)):
                rows.append([(s.edge(d, side) * scale, s.bed(d) - h, d)
                             for d in (z + shift, z + shift + 4)])
            s.grid(THREAD, rows)


def slingback(s):
    """A bias-cut vamp, narrow back strap and shortened pin heel."""
    s.sole(height=7, heel=36, width=0.97, toe=14, style="stiletto", rim=SHADE)
    front, seam = vamp(s, 149, 193, 0.83, 2, 54, ACCENT, wing=22)
    bind(s, front, MAIN, 2)
    s.tube(GOLD, seam, 1.1, 5)
    point = sling(s, 64, 131, 15, ACCENT)
    buckle(s, point, 1.33, 0.1, 18)
    heel_band(s, GOLD, 4, 5, 5.7, 7.3)


def pump(s):
    """A squared toe, curved quarters and a single buckled strap on a block heel."""
    s.sole(height=8, heel=57, width=0.99, toe=6, style="block", rim=LINING)
    front, _ = vamp(s, 160, 194, 0.58, 1.3)
    binding(s, front, [(0, 74), (35, 65), (88, 32), (125, 22), (145, 26)], SHADE, 1.8)

    def point(t, d, h):
        x, y, z = arch(s, t, 146 - 21 * t + d, 1 + h)
        tuck = max(0, abs(t) - 0.72)
        return np.array([x * (1 - 0.9 * tuck), y, z])

    band(s, ACCENT, point, np.linspace(-0.82, 0.84, 19), 16)
    buckle(s, point, 0.58, 0.13, 20, METAL)
    heel_band(s, SHADE, 4, 8, 30.1, 35.1)


def stiletto(s):
    """A very low waist with a long spear point and a tall, metal-tipped heel."""
    s.sole(height=6, heel=89, width=0.96, toe=30, style="stiletto", rim=SHADE)
    front, _ = vamp(s, 170, 207, 0.81, 2.4, -26)
    binding(s, front, [(0, 78), (35, 63), (65, 36), (106, 13), (145, 11), (162, 20)], ACCENT)
    for side in (-1, 1):
        path = [toe(s, side * t, 284 - 70 * t, 0.81) for t in np.linspace(0, 0.86, 13)]
        s.tube(SHADE, path, 1.6, 5)
    heel_band(s, GOLD, 4, 18, 5.9, 7.4)

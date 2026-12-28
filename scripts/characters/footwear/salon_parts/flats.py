"""Low-cut shoes with a divided waist, T-bar, crossed ribbons and ghillie loops."""

import numpy as np

from footwear import ACCENT, GOLD, LINING, MAIN, METAL, SHADE
from footwear.geometry import strips
from footwear.shoe import ease
from footwear.summer_parts.dress import binding
from footwear.summer_parts.straps import band, buckle, stud
from footwear.summer_parts.uppers import bind

from .finish import broaden, stacked
from .openings import fitted, ribbon, vamp


def counter(s, profile, role):
    """Finish the two free ends of an isolated heel cup down at the footbed."""
    stations, heights = np.array(profile).T
    z = np.r_[stations[:0:-1], stations]
    h = np.r_[heights[:0:-1], heights]
    x = np.r_[s.edge(stations[:0:-1]), 0, s.edge(stations[1:], -1)]
    rows = []
    for t in np.linspace(0, 1, 6):
        scale = 0.91 + 0.07 * np.sin(np.pi * t) + t * (0.03 - 0.08 * ease((63 - z) / 39))
        y = s.bed(z) - 1 + t * (h + 1)
        rows.append(np.c_[x * scale, y, z + 6.8 * ease((34 - z) / 34) * t * t])
    s.mesh(role, rows, strips(len(rows), len(z), False))
    bind(s, rows[-1], SHADE, 2.2)


def dorsay(s):
    """Separate an angled pointed vamp from a high, sweeping heel counter."""
    stacked(s, 7, 8, 0.955, 28)
    front = vamp(s, lambda t: 203 - 53 * np.hypot(t, 0.1) + 10 * t - 11 * t**4, 0.79)
    bind(s, front, ACCENT, 2.8)
    counter(s, [(1.6, 68), (3, 68), (9, 67), (18, 64), (30, 60), (43, 52),
                (57, 39), (69, 24), (80, 10), (89, 2)], ACCENT)


def t_bar(s):
    """Set a narrow T-strap into a flared toe and button it beside the instep."""
    stacked(s, 8, 14, 0.99, 8, SHADE)
    front = vamp(s, lambda t: 159 + 28 * ease(1 - (abs(t) / 0.81) ** 1.6), 0.69)
    binding(s, front, [(0, 66), (39, 61), (81, 47), (114, 39), (148, 29)], SHADE, 2.1)
    top = ribbon(s, 127, -9)
    buckle(s, top, 0.51, 0.14, 17)

    def spine(z, d, h):
        flare = ease((z - 164) / 33)
        t = d * (1 + 1.8 * flare) / 100
        lift = 1.2 + 3.3 * ease((142 - z) / 12) + 3.9 * flare
        return fitted(s, t, z, h + lift)

    band(s, ACCENT, spine, np.linspace(122, 197, 18), 11, 3.6, 4)
    stud(s, spine, 128, GOLD, 3.25)
    stud(s, spine, 187, GOLD, 3.8)


def square(s):
    """Cross two wide ribbons over a shallow square-cut ballet slipper."""
    s.sole(height=6, width=0.99, toe=3, rim=LINING)
    front = vamp(s, lambda t: 173 + 29 * ease(1 - (abs(t) / 0.78) ** 3), 0.54)
    binding(s, front, [(0, 59), (34, 49), (82, 27), (123, 19), (165, 20)], ACCENT, 2.8)
    for side in (-1, 1):
        ribbon(s, 145, side * 34, 4 if side > 0 else 0)
    broaden(s, 0.56)


def ghillie(s):
    """Draw six independent pointed tabs together with a criss-cross cord."""
    s.sole(height=9, heel=5, width=1.015, toe=7, style="wedge", rim=SHADE)
    front = vamp(s, lambda t: 172 + 18 * ease(1 - abs(t) / 0.78), 0.72)
    binding(s, front, [(0, 71), (38, 63), (71, 41), (110, 31), (152, 28)], SHADE, 2.3)
    stations = (124, 146, 168)
    for side in (-1, 1):
        for z in stations:
            def tab(t, d, h):
                round_end = 0.06 * (d / 10) ** 2 * ease((0.22 - t) / 0.22)
                angle = side * (0.19 + 0.75 * t + round_end)
                point = fitted(s, angle, z + d * (0.56 + 0.58 * t), 1.3 + h)
                point[0] *= 1 - 0.12 * ease((t - 0.77) / 0.23)
                return point

            band(s, MAIN, tab, np.linspace(0, 1, 13), 20, 3.6, 3)
            stud(s, tab, 0.09, METAL, 4.3)
        for start, end in zip(stations, stations[1:]):
            cord = [fitted(s, 0.258 * side * (1 - 2 * t), start + (end - start) * t,
                           5.2 + (3.4 + 2.1 * side) * np.sin(t * np.pi)) for t in np.linspace(0, 1, 9)]
            s.tube(ACCENT, cord, 2.1)
    s.tube(ACCENT, [fitted(s, t, 168, 5.2) for t in np.linspace(-0.26, 0.26, 7)], 2.1)

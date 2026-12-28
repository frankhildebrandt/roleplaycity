"""Low vamps for a velvet slipper, snaffle loafer, tasselled mule and soft flat."""

import numpy as np

from footwear import ACCENT, GOLD, GUM, MAIN, SHADE
from footwear.shoe import ease
from footwear.street_parts.leather import apron
from footwear.street_parts.trim import arch, binding, instep
from footwear.summer_parts.dress import binding as neckline
from footwear.summer_parts.straps import band
from footwear.summer_parts.uppers import bind

from .finish import stacked
from .openings import leather, vamp


def albert(s):
    """Dip the side seams below a projecting velvet tongue edged in grosgrain."""
    stacked(s, 7, 9, 0.975, 17, SHADE)

    def opening(t):
        return np.interp(abs(t), (0, 0.17, 0.33, 0.5, 0.58, 0.67, 0.75, 1),
                         (128, 130, 136, 149, 156, 160, 157, 164))

    front = vamp(s, opening, 0.75)
    neckline(s, front, [(0, 68), (33, 59), (74, 34), (107, 24), (143, 21)], ACCENT, 3.2)
    angle = np.linspace(0, 2 * np.pi, 17)
    radius = (1 - np.cos(angle)) / 2
    curve = list(zip(0.01 + 0.27 * radius, 179 - 24 * radius + 5.2 * np.sin(angle)))
    for side in (-1, 1):
        s.tube(GOLD, [leather(s, side * t, z, 0.75) + [0, 0.8, 0] for t, z in curve], 1.65)
    s.tube(ACCENT, [leather(s, 0, z, 0.75) + [0, 1.7, 0] for z in (148, 158, 169, 181)], 2.2)


def bit(s):
    """Hinge two brass links between leather tabs over a low, long apron."""
    stacked(s, 9, 13, 0.97, 13)
    s.upper(collar=94, throat=130, toe=35)
    binding(s, SHADE, 2.4)
    apron(s, MAIN, SHADE, 2.6)

    def link(x, z, h=8):
        return instep(s, 158 + z, x, h)

    for side in (-1, 1):
        def tab(a, d, h):
            return np.array(arch(s, 158 + d, side * a, h + 1 + 3 * max(0, (47 - a) / 22)))

        band(s, ACCENT, tab, np.linspace(26, 78, 11), 18, 3.7)
        ring = [link(side * (26 + 9 * np.cos(a)), 10 * np.sin(a)) for a in np.linspace(0, 2 * np.pi, 17)]
        s.tube(GOLD, ring, 2.15, 7)
        s.tube(GOLD, [link(side * x, side * z, h) for x, z, h in
                      ((18, 0, 8), (13, 0, 9), (7, 2, 10), (1, 2, 10))], 2.65, 8)
    s.tube(GOLD, [link(0, z, 10) for z in (-3.5, 3.5)], 3.7, 9)


def tassels(s):
    """Bring a pair of flared leather tassels down the backless loafer's apron."""
    stacked(s, 9, 10, 1.015, 8, GUM)
    front = vamp(s, lambda t: 134 - 34 * abs(t) ** 3.5, 0.68)
    bind(s, front, ACCENT, 3.1)

    def point(t, z, h):
        return leather(s, t, z, 0.68) + [0, h, 0]

    for side in (-1, 1):
        tie = [(0.72, 143, -1), (0.64, 146, 1), (0.48, 147, 3), (0.3, 149, 5),
               (0.19, 152, 6), (0.15, 155, 6), (0.12, 165, 6)]
        s.tube(ACCENT, [point(side * t, z, h) for t, z, h in tie], 3.6, 7)
        s.tube(GOLD, [point(side * 0.12, z, 6) for z in (160, 167)], 6, 10)
        for i in range(-2, 3):
            run = ((165, 0.12, 0.021, 6), (176, 0.143, 0.045, 6),
                   (185, 0.185, 0.055, 4), (194 - abs(i) * 2, 0.2, 0.061, 2.4))
            s.tube(ACCENT if i % 2 == 0 else SHADE,
                   [point(side * (t + offset * i), z, h) for z, t, offset, h in run], 2.4)


def gathered(s):
    """Gather four soft bias folds under a narrow keeper on the outer side."""
    s.sole(height=9, heel=3, width=1.02, toe=5, style="wedge", rim=SHADE)
    front = vamp(s, lambda t: 141 + (15 + 27 * t) * ease(1 - (abs(t) / 0.84) ** 2), 0.68)
    neckline(s, front, [(0, 61), (40, 54), (68, 41), (110, 31), (135, 32)], SHADE, 2.4)

    def fold(t, index, h):
        z = 179 + 11 * t + (index - 1) * (13 - 8 * t) + 10 * (1 - t * t)
        point = leather(s, t, z, 0.68)
        gather = (0.9 + 0.18 * np.sin(3.2 * t + index)) * ease((t + 0.88) / 0.42)
        return point + np.array([t, 1 - t * t, 0]) * h * gather

    span = np.linspace(-0.88, 0.72, 21)
    for i in range(4):
        layers = [(-0.5, -0.5), (-0.3, 2.5), (0.12, 6), (0.36, 5.2), (0.5, -0.5)]
        rows = [[fold(t, i + d, h * (1 - 0.45 * t * t)) for t in span] for d, h in layers]
        s.grid(MAIN, rows)

    def keeper(t, d, h):
        return fold(0.65 + d / 82, t, 4.1 + h - 4.5 * (abs(t - 1.5) / 2.7) ** 4)

    band(s, ACCENT, keeper, np.linspace(-1.2, 4.2, 9), 14, 2.9)

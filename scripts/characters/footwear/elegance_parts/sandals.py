"""Open toes with a sail, ghillie lacing, ankle strap, gathered knot or Y-bar."""

import numpy as np

from footwear import ACCENT, GOLD, MAIN, METAL, SHADE
from footwear.extra_parts.heels import waisted
from footwear.summer_parts.straps import ankle, band, buckle, sling, stud

from .heels import carved, needle
from .panels import apron, cabochon, counter, instep, sash


def sail(s):
    """Span one long diagonal from a wide lateral wing to a narrow medial anchor."""
    s.sole(height=7, heel=68, style="custom", rim=SHADE)
    carved(s, (0, 29, 11, 6), (0.25, 30, 11, 7), (0.55, 33, 13, 9),
           (0.77, 38, 17, 15), (0.93, 42, 23, 24), power=0.65)
    apron(s, lambda t: 149 - 39 * t, lambda t: 206 - 17 * t)
    back = sling(s, 49, 134, 14, ACCENT)
    buckle(s, back, 1.26, 0.11, 17)


def ghillie(s):
    """Lace three opposing pairs of eyelets across a cut-away instep."""
    s.sole(height=8, heel=48, width=0.985, style="custom", rim=SHADE)
    waisted(s, 16, 10, SHADE)
    counter(s, 54, 118)
    sash(s, 207, 27, -5)
    depths = (127, 154, 181)

    def eye(t, z, h):
        return instep(s, t, z, 1 + h)

    def facing(t, d, h):
        corner = 0.19 * (d / 38) ** 8
        return eye(t + (np.sign(t) - t) * corner, 154 + d, h)

    for side in (-1, 1):
        band(s, MAIN, facing, np.linspace(side * 0.37, side, 12), 76, 4, columns=17)
        for z in depths:
            ring = [eye(side * (0.45 + 0.049 * np.cos(a)), z + 4.7 * np.sin(a), 4.6)
                    for a in np.linspace(0, 2 * np.pi, 13)]
            s.tube(METAL, ring, 1.45)
    for a, b in zip(depths, depths[1:]):
        for side in (-1, 1):
            lace = [eye(side * 0.45 * (2 * t - 1), a + (b - a) * t,
                        4.5 + (2 + 2 * side) * np.sin(t * np.pi)) for t in np.linspace(0, 1, 15)]
            s.tube(ACCENT, lace, 2.4)


def quay(s):
    """Connect a fine ankle band to the sole with a single flared back stay."""
    s.sole(height=6.5, heel=83, width=0.98, style="custom", rim=SHADE)
    needle(s, rake=0, radius=4.2)
    front = sash(s, 201, 18, 8)
    stud(s, front, 0.46, GOLD, 4.5)
    cuff = ankle(s, 156, 12, ACCENT)
    buckle(s, cuff, 1.21, 0.2, 15)

    def stay(t, d, h):
        a = np.pi + d * (0.18 + 0.66 * (1 - t) ** 2)
        base = np.array([1 + (34 + h) * np.sin(a), s.bed(15) - 1, 40 + (34 + h) * np.cos(a)])
        return base * (1 - t) + cuff(a, -2, 0.6 + 0.75 * h) * t

    band(s, MAIN, stay, np.linspace(0, 1, 8), 2, 3.8, 11)


def knot(s):
    """Gather two opposing satin folds into a small gold keeper over the toes."""
    s.sole(height=8, heel=61, style="custom", rim=SHADE)
    carved(s, (0, 45, 16, 14), (0.16, 44, 13, 12), (0.43, 42, 8, 9),
           (0.62, 42, 9, 10), (0.79, 43, 14, 16), (0.93, 43, 23, 25), role=ACCENT)
    back = sling(s, 58, 143, 13)
    buckle(s, back, 1.32, 0.09, 16)
    for side in (-1, 1):
        def fold(t, d, h):
            z = 189 + side * t * 32 + d * (0.32 + 0.68 * abs(t))
            gather = (1 - t * t) ** 4
            lift = 1.7 + (4.5 + side * 2.7) * gather + 2.5 * np.sin(d * np.pi / 18) ** 2
            return instep(s, t, z, h + lift * (1 - t * t))

        band(s, MAIN if side == 1 else ACCENT, fold, np.linspace(-1, 1, 25), 36, 4, 9)

    def keeper(t, d, h):
        arc = np.array([np.sin(t), np.cos(t)])
        depth, rise = np.sign(arc) * abs(arc) ** 0.7
        z = 189 + (10 + h) * depth
        lift = 9 + (6.2 + h) * rise
        return instep(s, d / 85, z, lift)

    band(s, GOLD, keeper, np.linspace(-np.pi, np.pi, 21), 12, 2.4)


def buoy(s):
    """Set a diamond-shaped opening over the toes on a turned teardrop heel."""
    s.sole(height=8, heel=65, width=0.99, style="custom", rim=SHADE)
    carved(s, (0, 45, 10, 10), (0.11, 45, 15, 15), (0.26, 45, 18, 18),
           (0.38, 45, 17, 17), (0.56, 44, 11, 11), (0.68, 43, 8, 8),
           (0.8, 43, 10, 12), (0.94, 44, 22, 24), role=ACCENT)
    counter(s, 49, 85)
    sash(s, 213, 17, role=ACCENT)
    for side in (-1, 1):
        def wing(t, d, h):
            z = 160 + 54 * t + d * (0.5 + t)
            return instep(s, side * t, z, 1 + h + 4 * t ** 3)

        band(s, MAIN, wing, np.linspace(0, 1, 16), 21, 3.8, 5)

    def yoke(t, d, h):
        z = 160 - 60 * abs(t) + d
        return instep(s, t, z, 1 + h)

    band(s, MAIN, yoke, np.linspace(-1, 1, 31), 13, 4)
    cabochon(s, yoke(0, 0, 4), (0, 0.79, 0.61), 8)

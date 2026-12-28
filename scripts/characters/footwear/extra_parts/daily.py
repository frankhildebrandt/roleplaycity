"""Shoes for town and home, from a welted monk strap to a padded slipper."""

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.street_parts.trim import arch, binding, flank, instep, panel, toecap
from footwear.summer_parts.dress import binding as neckline
from footwear.summer_parts.straps import band, buckle, stud
from footwear.summer_parts.uppers import bind, toe, vamp

from .heels import stack
from .trim import strap, stripe


def mary_jane(s):
    """Two slender buttoned straps above a round cap and a low school heel."""
    s.sole(height=12, heel=21, toe=5, style="block", rim=SHADE)
    front, seam = vamp(s, 159, 182, 0.62, 3.2, cap=ACCENT)
    neckline(s, front, [(0, 69), (42, 62), (76, 43), (116, 28), (149, 30)], ACCENT, 2.2)
    s.tube(THREAD, seam, 1.15, 5)
    for z, bias in ((127, -6), (152, -10)):
        point = strap(s, z, bias, ACCENT)
        stud(s, point, 0.58, GOLD, 5.2)
        s.tube(MAIN, [point(t, 0, 4.2) for t in np.linspace(-0.75, 0.44, 13)], 1.6, 5)


def monk(s):
    """Cut the tongue on a slant and lay two brass frames over the outside quarter."""
    s.sole(height=11, heel=22, width=0.965, toe=20, style="block", rim=GUM)
    s.upper(collar=110, throat=118, toe=38)
    binding(s, LINING, 2.5)
    saddle = [[arch(s, z + a * 0.14, a, 2) for a in range(-60, 81, 10)] for z in (126, 140, 157, 176)]
    s.grid(SHADE, saddle)
    for start in (133, 161):
        def flap(a, d, h):
            return np.array(arch(s, start + a * 0.14 + d, a, h + 1.8))

        band(s, ACCENT, flap, np.linspace(-63, 72, 15), 17, 3.3)
        buckle(s, flap, 47, 13, 21)
        for a in (14, 24):
            stud(s, flap, a, LINING, 1.8)
    seam = [(a, 215 - 16 * (a / 90) ** 2) for a in range(-90, 91, 15)]
    toecap(s, SHADE, seam)
    s.tube(THREAD, [arch(s, z + 4, a, 2.7) for a, z in seam], 1, 4)
    for side in (-1, 1):
        panel(s, side, SHADE, [(10, 34, 71), (24, 33, 75), (49, 32, 63), (71, 31, 39)])


def clog(s):
    """A backless wooden bed with a rolled leather apron and inset nail heads."""
    s.sole(height=26, heel=31, width=1.06, toe=6, style="custom", role=LINING, rim=GUM)
    stack(s, LINING, (0, 27, 32), (5, 28, 33))
    stack(s, GUM, (5, 28, 33), (17, 27, 31), (32, 34, 38))
    front, _ = vamp(s, 127, 144, 0.54, 2.6, -12, wing=26)
    bind(s, front, ACCENT, 5.5)

    def saddle(t, d, h):
        a = t * np.pi / 2
        outward = np.array([np.sin(a), np.cos(a), 0])
        return toe(s, t, 155 + d - 7 * t, 0.54) + h * outward

    band(s, ACCENT, saddle, np.linspace(-0.84, 0.84, 21), 19, 4.5)
    for side in (-1, 1):
        stud(s, saddle, side * 0.67, METAL, 6)
        stripe(s, side, SHADE, 16, 1.5)
        for z in range(121, 250, 18):
            p = toe(s, side * 0.94, z, 0.54)
            s.tube(GOLD, [p - [side * 3, 0, 0], p + [side * 2, 0, 0]], 3, 7)


def tassel(s, side):
    """Tie a soft pompom to each side of the fleece cuff."""
    z = 166 + 7 * side
    ball = np.array(instep(s, z, side * 16, 13))
    cord = [instep(s, d, side * x, h) for d, x, h in ((127, 6, 5), (141, 9, 8), (z - 9, 16, 9))]
    s.tube(ACCENT, [*cord, ball], 2.5, 6)
    a = np.arange(12) * np.pi / 6
    loop = np.c_[np.sin(a), np.zeros_like(a), np.cos(a)] * (1 + 0.09 * np.cos(6 * a[:, None]))
    s.loft(LIGHT, [ball + r * loop + [0, h, 0] for h, r in ((-12, 4), (-7, 11), (4, 13), (11, 7), (13, 3))])


def slipper(s):
    """Turn a wide scalloped fleece cuff over a channel-quilted upper."""
    s.sole(height=15, heel=3, width=1.095, toe=-3, style="wedge", role=SOLE, rim=GUM)
    s.upper(collar=105, throat=125, toe=50)
    center = s.collar.mean(axis=0)
    wave = 2.6 * np.cos(np.arange(len(s.collar)) * 2 * np.pi / 3)
    rings = []
    for h, scale in ((-24, 1.01), (-20, 1.32), (-11, 1.44), (6, 1.43), (13, 1.18), (10, 0.88), (-9, 0.79)):
        rim = center + (s.collar - center) * [scale, 1, scale]
        rim[:, 1] += h + wave
        rings.append(rim)
    s.loft(ACCENT, rings[:3], caps=False)
    s.loft(LIGHT, rings[2:], caps=False)
    angles = np.linspace(-90, 90, 17)
    for z in range(133, 239, 25):
        rows = [[arch(s, z + d + 6 * np.cos(np.radians(a)), a, h) for a in angles]
                for d, h in ((0, -0.5), (5, 3), (12, 5), (20, 3), (25, -0.5))]
        s.grid(MAIN, rows)
        s.tube(SHADE, [arch(s, z + 6 * np.cos(np.radians(a)), a, 1) for a in angles], 1.6, 5)
    for side in (-1, 1):
        tassel(s, side)
        run = (9, 25, 45, 70, 105, 134, 166, 194, 214, 231, 251)
        s.tube(ACCENT, [flank(s, side, z, s.bed(z) + 4, 2.2) for z in run], 3.4, 6)

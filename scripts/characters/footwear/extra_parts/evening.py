"""An open heart frame, folded satin bow and woven dance sandals."""

import numpy as np

from footwear import ACCENT, GOLD, LINING, MAIN, METAL, SHADE
from footwear.geometry import unit
from footwear.summer_parts.dress import binding
from footwear.summer_parts.sandals import stays
from footwear.summer_parts.straps import ankle, band, bridge, buckle
from footwear.summer_parts.uppers import vamp

from .heels import heart_frame, outline, waisted
from .trim import instep, strap


def heart(s):
    """Repeat the pierced heel silhouette in a gold-edged jewel over the rounded toe."""
    s.sole(height=16, heel=83, toe=11, style="custom", rim=SHADE)
    heart_frame(s)
    front, _ = vamp(s, 164, 190, 0.63, 1.6)
    binding(s, front, [(0, 62), (42, 48), (73, 24), (110, 14), (150, 21)], ACCENT, 2.4)
    for bias, role, lift in ((-26, MAIN, 0), (26, ACCENT, 5)):
        strap(s, 144, bias, role, lift)
    center = [5, s.skin(204, 5) + 10, 204]
    rim = outline() @ np.array([[1, 0, 0], [0, 0.64, -0.77]])
    normal = np.array([0, 0.77, 0.64])
    s.loft(GOLD, [center + r * rim + h * normal for r, h in ((0.48, -5), (0.54, 2), (0.48, 4))])
    s.loft(ACCENT, [center + r * rim + h * normal for r, h in ((0.44, 3), (0.38, 6), (0.21, 8))])


def ribbon(s, center, side):
    """Fold a wide strip back into the knot, leaving a hollow loop and a loose tail."""
    profile = np.array([(1, 3, 5), (12, 8, 9), (33, 12, 15), (46, 10, 17), (51, 5, 17),
                        (51, -2, 16), (46, -7, 14), (30, -8, 12), (14, -4, 8), (1, -3, 5)])
    normals = unit(np.gradient(profile[:, :2], axis=0))[:, ::-1] * [-1, 1]
    across = np.array([side, 0, 0])
    up = np.array([0, 0.6, -0.8])
    out = np.array([0, 0.8, 0.6])

    def fold(i, d, h):
        x, y = profile[i, :2] + normals[i] * h
        return center + across * x + out * (y - d * d * 1.7) + up * (d * profile[i, 2] + 0.13 * x)

    band(s, ACCENT, fold, range(len(profile)), 2, 2.6, 5)
    s.tube(MAIN, [fold(i, 0.8, 2.7) for i in range(len(profile))], 1, 4)

    def tail(i, d, h):
        return center + across * (i * 34 + d) + out * (h - i * 6) - up * (i * 28 - d * 0.55)

    band(s, SHADE, tail, (0, 0.5, 1), 17, 3)


def bow(s):
    """Point the upper into a long toe and balance the bow on a slim flared heel."""
    s.sole(height=8, heel=82, width=0.97, toe=26, style="custom", rim=SHADE)
    waisted(s, 9, 5)
    front, _ = vamp(s, 168, 201, 0.83, 2.6, -25)
    binding(s, front, [(0, 73), (36, 57), (79, 24), (120, 14), (152, 15)], SHADE)
    center = np.array([5, s.skin(199, 5) + 14, 199])
    for side in (-1, 1):
        ribbon(s, center, side)
    s.tube(ACCENT, [center + [0, h * 0.6, -h * 0.8] for h in (-10, 10)], 10, 10)
    s.tube(GOLD, [center + [0, h * 0.6, -h * 0.8] for h in (-2, 2)], 11, 10)


def dance(s):
    """Weave narrow toe straps into a T-bar and suspend the back on two side stays."""
    s.sole(height=8, heel=64, width=0.99, style="custom", rim=LINING)
    waisted(s, 15, 7, SHADE)
    for z, bias, role in ((177, -8, MAIN), (199, -3, ACCENT), (219, 3, MAIN)):
        bridge(s, z, 12, role, bias)
    cuff = ankle(s, 145, 14, MAIN)
    buckle(s, cuff, 1.2, 0.24, 18, METAL)
    stays(s, 145, 45, 16, ACCENT)

    def spine(z, d, h):
        depth = np.interp(z, (105, 150, 172), (0.5, 0.5, 4.7))
        p = instep(s, d / 82, z, depth + h)
        t = np.clip((z - 103) / 17, 0, 1)
        return cuff(d / 35, 0, 1 + h) * (1 - t) + p * t

    band(s, ACCENT, spine, np.linspace(103, 221, 15), 11, 3.2)
    for z in (125, 149, 177, 199, 219):
        s.tube(GOLD, [spine(z, 0, h) for h in (2, 5)], 3.3, 7)

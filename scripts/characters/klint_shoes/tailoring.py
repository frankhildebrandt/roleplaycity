"""Cut leather quarters, shaped toe shields and heels over the fitted adult last."""

import numpy as np

from footwear import ACCENT, GOLD, MAIN, METAL, SHADE, THREAD
from footwear.docklauf_parts.trim import belt, rivet
from footwear.docklauf_parts.upper import Upper
from footwear.elegance_parts.panels import counter, turn, vamp
from footwear.salon_parts.finish import stacked, welt
from footwear.summer_parts.straps import buckle
from footwear.track_parts.trim import tie


def derby(s, thickness, heel, tip, throat, width=1):
    stacked(s, thickness, heel, width, tip)
    u = Upper(s, 93 + heel / 3, throat, 35 + thickness / 3, back=5, scoop=8)
    u.roll(SHADE, 3)
    welt(s, SHADE, 1.4)
    return u


def bars(s, count, spacing, span=15, cord=ACCENT, crossed=False):
    tie(s, [(s.throat + 6 + i * spacing, span - i) for i in range(count)],
        cord, eye=SHADE, radius=1.8, crossed=crossed)


def shield(u, role, start, sweep, scallops, amplitude):
    """Cut the toe shield in one piece from the centre fold out to both welts."""
    angles = np.arange(-90, 91, 5)
    z = start - sweep * (angles / 90)**2 + amplitude * np.cos(np.radians(angles * 2 * scallops))
    u.guard(role, angles, z, THREAD)


def monk(u, z, width, bias, metal=GOLD):
    strap = belt(u, z, width, ACCENT, bias)
    buckle(u.s, strap, 45, 14, width + 4, metal)
    for a in (4, 14, 24):
        rivet(u.s, lambda h: strap(a, 0, h), 1.7, SHADE, 4)


def rosette(s, center, petals, radius, metal=GOLD):
    """Curl each petal up from the base, then pin the layers to a central boss."""
    for i, a in enumerate(np.arange(petals) * 2 * np.pi / petals):
        axis = np.array([np.cos(a), 0, np.sin(a)])
        across = np.cross(axis, [0, 1, 0])
        rings = []
        for t, w, y in ((0, 0.06, 0), (0.55, 0.32, 0.28), (0.9, 0.27, 0.38), (1, 0.09, 0.6)):
            root = center + radius * (axis * t + [0, y - 0.25 * t * axis[2], 0])
            rings.append([root + across * w * radius * side + [0, h, 0]
                          for side, h in ((1, 0), (1, 2), (-1, 2), (-1, 0))])
        s.loft(ACCENT if i % 2 else MAIN, rings)
    s.tube(metal, [center - [0, 7, 0], center + [0, 7, 0]], radius * 0.29, 10)


def pump(s, heel, tip, throat, bias, wing, cap=MAIN, thickness=8):
    """Cut the two sides independently and leave the heel support to each design."""
    s.open = True
    s.sole(height=thickness, heel=heel, width=0.985, toe=tip, style="custom", rim=SHADE)
    edge, seam = vamp(s, 146, throat, 0.74, 1.6, bias, cap, wing)
    turn(s, edge)
    if cap != MAIN:
        s.tube(METAL, seam, 1.3, 5)
    counter(s, 45, 92 + wing, 75 + wing / 2)

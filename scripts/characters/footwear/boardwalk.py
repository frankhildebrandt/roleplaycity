"""Square-toed thong sandals on a separate block heel and a deep forefoot platform."""

import numpy as np

from footwear import ACCENT, MAIN, SOLE
from footwear.platforms_parts.heels import block
from footwear.platforms_parts.last import instep
from footwear.platforms_parts.soles import platform
from footwear.summer_parts.straps import band


def base(shoe):
    """Round the corners of the broad toe and scoop the arch out to the heel seat."""
    profile = [(0, 86), (36, 86), (57, 84), (77, 78), (96, 67), (115, 49),
               (126, 31), (135, 10), (142, 3), (151, 0), (218, 0)]
    platform(shoe, 37, 65, 1.035, 5, profile, [(MAIN, 0.87, 1), (MAIN, 0.96, 0.99)], footbed=MAIN)
    for _, points, _ in shoe.patches:
        x, _, z = points.T
        x *= np.where(x > 0, np.interp(z, (230, 258, 270), (1, 1.40, 2.26)),
                       np.interp(z, (230, 258, 270, 275), (1, 1.09, 1.30, 1)))
    block(shoe, SOLE, (0, 39, 25, 23), (2, 39, 26, 24), (4, 39, 26, 24))
    block(shoe, MAIN, (4, 39, 26, 24), (10, 39, 27, 24), (81, 39, 32, 29), (88, 39, 33, 30))


def straps(shoe):
    """Fold one continuous strip over the toe post and anchor both ends in the welt."""
    center = -13.35
    front = 227
    a = np.arange(12) * np.pi / 6
    post = np.c_[0.8 * (np.sin(a) + np.cos(a)), np.zeros_like(a), 2.4 * np.cos(a)]
    pin = np.array([center, shoe.bed(front) - 1, front])
    join = np.array([center, shoe.skin(front, center) + 4, front])
    shoe.loft(ACCENT, [pin + post, join + post])

    def strap(t, d, h):
        rise = 1 - abs(t)
        z = front - 117 * abs(t) + d * (1 - 0.55 * rise)
        angle = t - 0.19 * rise + d * 0.008 * rise * np.tanh(t * 9)
        return instep(shoe, angle, z, 0.6 + h + rise)

    band(shoe, ACCENT, strap, np.linspace(-1, 1, 41), 25, 4, columns=4)


def sandal(shoe):
    shoe.open = True
    base(shoe)
    straps(shoe)


CUTS = {257: sandal}


def build(shoe, cut):
    CUTS[cut](shoe)

"""Cut the plain full briefs below the suspender belts 283-307."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from underwear import tangas
from underwear.panels import BAND, LACE, LEGS, SKIN, STITCH


class Base(NamedTuple):
    """Waist heights at the hip, front and back, the waistband, the leg line and its binding."""

    hip: int
    front: int
    back: int
    band: int
    leg: tuple
    binding: int = 5
    trim: int = STITCH


# Half-widths of front and seat for a cut leg, or its height outside and inside for one with a straight leg.
BRIEF = (56, 92, 164), (66, 116, 156, 186)
HIGH = (55, 84, 142), (58, 106, 146, 178)
RETRO, SHORT, TRUNK, LONG = (-72, -141), (-100, -172), (-150, -188), (-174, -184)
BASES = {
    283: Base(120, 114, 118, 12, RETRO),
    284: Base(86, 78, 84, 12, BRIEF),
    285: Base(104, 98, 102, 9, SHORT, 16, LACE),
    286: Base(96, 88, 94, 10, HIGH),
    287: Base(92, 84, 90, 10, BRIEF),
    288: Base(50, 40, 46, 9, BRIEF),
    289: Base(112, 106, 110, 10, HIGH, 12, LACE),
    290: Base(98, 90, 94, 10, RETRO, 7),
    291: Base(98, 92, 98, 34, TRUNK, 12),
    292: Base(108, 102, 106, 18, LONG, 26, BAND),
    293: Base(76, 66, 72, 10, BRIEF),
    294: Base(100, 92, 98, 10, RETRO, 12, LACE),
    295: Base(34, 26, 32, 9, HIGH),
    296: Base(108, 60, 104, 10, BRIEF, 8, BAND),
    297: Base(122, 118, 120, 8, HIGH),
    298: Base(112, 108, 110, 10, SHORT, 9, BAND),
    299: Base(92, 86, 90, 14, TRUNK, 9),
    300: Base(98, 92, 96, 44, BRIEF, 11, BAND),
    301: Base(106, 100, 104, 10, HIGH),
    302: Base(72, 64, 70, 9, RETRO, 6),
    303: Base(104, 124, 40, 6, HIGH),
    304: Base(110, 104, 108, 10, SHORT, 12, LACE),
    305: Base(58, 48, 54, 14, HIGH),
    306: Base(70, 62, 66, 10, RETRO, 10, LACE),
    307: Base(98, 92, 96, 10, SHORT, 6),
}


def hems(leg, x, y, back):
    """Return the distance above the leg opening for a cut or a straight leg."""
    if isinstance(leg[0], tuple):
        return tangas.opening(tangas.Cut("plain", 0, 0, 0, 0, *leg), x, y, back)
    outside, inside = leg
    blend = fade(24, 194, abs(x))
    if inside > -150:
        blend = fade(22, 166, abs(x))
        blend += back * (blend**2.5 - blend)
    return y - inside - blend * (outside - inside)


def tailor(piece, block, base):
    """Publish the pattern values, cut waist and legs and bind both."""
    tangas.fit_waist(piece, block.hip)
    x, y, z = piece.points.T
    turn = np.degrees(np.arctan2(abs(x), -(z + 0.030)))
    x, y = 1000 * x, 1000 * (y - block.hip)
    back = fade(-0.080, 0.008, z)
    dip = base.hip - base.front - back * (base.back - base.front)
    v = piece.values
    v.update(x=x, y=y, back=back, turn=turn, rise=base.hip - dip * fade(140, 0, abs(x)) - y,
             hem=hems(base.leg, x, y, back))
    piece.cut(v["rise"], SKIN)
    piece.binding(v["rise"], base.band, BAND)
    piece.cut(v["hem"], LEGS)
    piece.binding(v["hem"], base.binding, base.trim)

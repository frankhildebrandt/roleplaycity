"""Shared construction of leather shafts and trainers on moulded soles."""

from math import cos

import numpy as np

from footwear import ACCENT, LIGHT, METAL, SHADE, SOLE
from footwear.docklauf_parts.trim import rivet, zipper
from footwear.docklauf_parts.upper import Upper
from footwear.track_parts.sleeve import Sleeve
from footwear.track_parts.soles import sole


def boot(s, top, padding, slope=0, scallop=0, toe=41):
    """Join the upper to a shaped cuff, leaving the full collar inside the shaft."""
    s.shaft = True
    rise = max(119, 86 + s.height + s.heel)
    u = Upper(s, rise, 117, toe)
    levels = [(rise + 18, 5), (rise + 33, 4)]
    levels.extend((y, padding) for y in np.linspace(rise + 33, top, 2 + int((top - rise)/31))[1:])
    shaft = Sleeve(s, levels, lambda a: slope*cos(a) + scallop*cos(2*a))
    shaft.band(SHADE, (top - 6, 0), (top - 5, 2), (top, 2), (top, -2))
    return u, shaft


def cuff(shaft, y, width, role=ACCENT, lift=5):
    """Mould a padded band around the ankle with a rolled upper and lower lip."""
    shaft.band(role, (y-width, -1), (y-width+2, lift-1), (y-width/2, lift),
               (y-2, lift-1), (y, -1))


def buttons(shaft, levels, angle, radius=5, role=METAL):
    for y in levels:
        rivet(shaft.shoe, lambda h: shaft.at(y, angle, h), radius, role, 6)


def zip_side(shaft, angle, drift=0):
    def point(y, d, h):
        return shaft.at(y, angle + d + drift * (y / shaft.top - 1), h)

    zipper(shaft.shoe, point, np.linspace(shaft.levels[1], shaft.top - 10, 10))


def trainer(s, height, pitch, tip, width, throat, collar, *, flare=2, rim=LIGHT, rubber=SOLE, arch=5):
    """Separate heel and forefoot at the waist of a flared cup sole."""
    sole(s, height, pitch, width, tip,
         [(0, 5), (12, 0), (62, 0), (90, arch), (118, arch), (149, 0), (208, 0)],
         rim=rim, flare=flare, rubber=rubber, belt=ACCENT)
    u = Upper(s, collar, throat, 31 + height * 0.5, back=7, scoop=12)
    u.roll(SHADE, 2 + height * 0.14)
    return u


def fins(u, count, start, step, sweep, role=ACCENT):
    """Taper a row of ribs from the sidewall towards the laces."""
    for i in range(count):
        z = start + i * step
        u.panel(role, [(z, 74, 88), (z + 11, 57, 88), (z + sweep, 18, 48),
                       (z + sweep + 10, 16, 23)], lift=3)

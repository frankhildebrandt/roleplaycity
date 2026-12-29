"""Risslaut. Sharp toes, steel, a lace-in zip and a chain over a sawtooth sole."""

from math import cos, sin

import numpy as np

from footwear import ACCENT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.trim import buckle
from footwear.salon_parts.finish import broaden, stacked
from footwear.street_parts.trim import lace, tongue
from footwear.summer_parts.straps import buckle as clasp
from footwear.track_parts.sleeve import Sleeve
from footwear.track_parts.soles import lugs, sole, spring

from .trim import belt, heel_loop, rivet, zipper
from .upper import Upper


def picker(s):
    """Splay two straps over a pointed nose and pull the third across a peaked cuff."""
    stacked(s, 8, 29, 0.966, 43, SHADE)
    u = Upper(s, 114, 119, 35)
    shaft = Sleeve(s, [(130, 5), (148, 6), (167, 6), (186, 8), (201, 8)],
                   lambda a: 12 * cos(a) + 10 * cos(2 * a))
    u.cap(METAL, 276, 19, thread=None)
    for z, bias in ((138, -7), (171, 11)):
        strap = belt(u, z, 17, ACCENT, bias)
        clasp(s, strap, 38, 12, 20, METAL)
        for a in (2, 14):
            rivet(s, lambda h: strap(a, 0, h), 2, SOLE, 4)
    shaft.panel(SHADE, [(y, -24, 21) for y in shaft.levels], lift=2)
    buckle(shaft, 157, METAL, ACCENT)
    shaft.band(SOLE, (192, 0), (196, 2), (201, 2))


def steel(s):
    """Bolt a deep metal bumper over a broad three-eye derby with a broken commando tread."""
    sole(s, 24, 12, 1.105, 5, [(0, 7), (76, 7), (91, 20), (118, 20), (136, 7)],
         rim=SOLE, belt=ACCENT, flare=2.4)
    lugs(s, (19, 47, 72, 143, 171, 199, 227, 253), 20, 9, rake=4)
    u = Upper(s, 109, 119, 53, scoop=13, back=5)
    u.roll(LINING, 5)
    u.panel(SHADE, [(88, 12, 16), (104, 0, 47), (119, 4, 56), (131, 12, 62),
                    (153, 9, 54), (174, 13, 36), (182, 22, 27)])
    u.cap(METAL, 214, 21, thread=None)
    for a in range(-72, 73, 24):
        rivet(s, lambda h: u.arch(223 - 21 * (a / 90)**2, a, h), 3.3, SOLE)
    tongue(s, MAIN, [(119, 23, 8), (134, 26, 5), (162, 20, 2), (180, 17, 1)])
    lace(s, [(128, 22), (148, 21), (168, 19)], ACCENT, 3.3, METAL, rise=7, lift=2)
    broaden(s, 0.24)


def zip_boot(s):
    """Lace each side of a full-length zip into a scalloped boot tongue."""
    sole(s, 18, 19, 1.04, 12, [(0, 5), (74, 5), (84, 19), (100, 19), (146, 5)], rim=SOLE)
    lugs(s, (16, 40, 64, 144, 168, 192, 216, 240, 263), 17, 7)
    u = Upper(s, 117, 121, 43)
    shaft = Sleeve(s, [(135, 5), (165, 6), (197, 8), (228, 8), (260, 8),
                       (290, 9), (323, 9), (346, 8)], lambda a: 8 * cos(a))
    u.cap(SHADE, 215, 15, thread=THREAD)

    def front(t, d, h):
        if t < 117:
            return u.arch(121 + 117 - t, d, h)
        return shaft.at(t, d * 1.18, h)

    zipper(s, front, [42, 57, 72, 87, 102, *shaft.levels[:-1], 336])
    for side in (-1, 1):
        for t in (58, 84, 110, 142, 175, 208, 241, 274, 307):
            rivet(s, lambda h: front(t, side * 29, h), 5, METAL, 3)
            cord = [(t - 13, 7, 2), (t - 7, 20, 4.5), (t, 29, 4), (t + 7, 19, 5), (t + 13, 7, 2)]
            s.tube(ACCENT, [front(y, side * a, h) for y, a, h in cord], 2.8, 4)
    shaft.band(SHADE, (330, 0), (334, 3), (346, 2))
    heel_loop(shaft)


def teeth(s):
    """Lean the transverse cleats in opposite directions under heel and ball."""
    for z in (19, 45, 71, 148, 176, 204, 232, 258):
        rake = 5 if z < 94 else -5
        rings = []
        for h, shift, span, scale in ((0, rake, 6, 0.97), (3, rake, 8, 1.04), (21, 0, 13, 1)):
            corners = [(-1, -1), (-1, 1), (1, 1), (1, -1)]
            rings.append([(s.edge(d, side) * scale, h + spring(s, d), d) for side, sign in corners
                          for d in (z + shift + sign * span,)])
        s.loft(SOLE, rings)


def chain(shaft):
    """Alternate the tilt of the hanging steel links between two anchored rings."""
    s = shaft.shoe
    for i, a in enumerate(range(28, 155, 14)):
        y = 206 - 39 * sin(np.pi * i / 9)
        if i in (0, 9):
            rivet(s, lambda h: shaft.at(y, a, h), 5.2, METAL, 11)
        tilt = 0.95 if i % 2 else -0.61
        loop = [shaft.at(y + 6 * cos(tilt) * sin(t) - 6 * cos(t) * cos(np.pi * i / 9),
                         a + 10 * cos(t), 9 + 6 * sin(tilt) * sin(t)) for t in np.linspace(0, 2*np.pi, 11)]
        s.tube(METAL, loop, 2.2, 4)


def platform(s):
    """Cut out a deep waist and cap the kicked-up collar with a row of pyramid studs."""
    sole(s, 51, 10, 1.08, 12, [(0, 17), (79, 17), (96, 42), (114, 42), (138, 17)],
         rim=SHADE, belt=ACCENT, flare=4.5)
    teeth(s)
    u = Upper(s, 137, 124, 48)
    shaft = Sleeve(s, [(154, 7), (173, 8), (206, 10), (222, 9), (237, 12), (259, 14)],
                   lambda a: 21 * cos(a) - 7 * cos(2 * a))
    u.cap(SOLE, 245, 63, thread=None)
    belt(u, 156, 37, ACCENT, -20, 6)
    chain(shaft)
    shaft.band(ACCENT, (222, 0), (228, 4), (255, 4), (259, 1))
    for a in range(-150, 181, 30):
        base = [shaft.at(241 + y, a + da, 2) for da, y in ((-9, 0), (0, 9), (9, 0), (0, -9))]
        s.mesh(METAL, [*base, shaft.at(241, a, 17)], [(i, (i + 1) % 4, 4) for i in range(4)])

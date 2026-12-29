"""Kordt & Venn. Six different closures on fine leather soles and separate heels."""

from math import cos

import numpy as np

from footwear import ACCENT, GOLD, GUM, LINING, MAIN, SHADE, SOLE, THREAD
from footwear.elegance_parts.heels import carved
from footwear.salon_parts.finish import broaden, stacked, welt
from footwear.salon_parts.openings import leather, vamp
from footwear.street_parts.trim import lace, stud, tongue
from footwear.summer_parts.dress import binding as neckline
from footwear.summer_parts.straps import band, buckle
from footwear.track_parts.sleeve import Sleeve

from .trim import belt, rivet, zipper
from .upper import Upper


def wholecut(s):
    """Leave a single unbroken vamp under five straight bars and a punched double V."""
    stacked(s, 7, 19, 0.956, 18)
    u = Upper(s, 92, 122, 34, back=5, scoop=5)
    u.roll(SHADE, 2.7)
    tongue(s, LINING, [(122, 8, 3), (145, 5, 1.5), (176, 2, 1)])
    lace(s, [(126 + i * 11, 12 - i) for i in range(5)], ACCENT, 1.65, SHADE,
         crossed=False, rise=4.2, lift=-1.7)
    for z in (211, 224):
        for i in range(-3, 4):
            stud(s, LINING, z + 4 * abs(i), 6 * i, 2.2 if i == 0 else 1.5)
    welt(s, SHADE, 1.35)
    broaden(s, -0.19)


def monk(s):
    """Taper a wide saddle into a single brass clasp on the outside of a square last."""
    stacked(s, 10, 14, 1.01, 9, GUM)
    u = Upper(s, 96, 123, 40, scoop=8, back=5)
    u.roll(SHADE, 3)
    u.seam(SHADE, [(10, 30), (23, 26), (60, 33), (97, 52), (122, 78)], 1.4, 1.2)
    u.cap(MAIN, 212, 7, thread=SHADE)
    u.panel(ACCENT, [(63, 24, 27), (84, 0, 40), (105, 0, 60), (123, 15, 80),
                     (133, 34, 88), (144, 75, 90)], sides=(-1,))
    strap = belt(u, 145, 29, ACCENT, bias=10)
    buckle(s, strap, 39, 15, 33)
    for a in (7, 16, 25):
        rivet(s, lambda h: strap(a, 0, h), 1.65, LINING, 4)
    band(s, SHADE, lambda a, d, h: strap(63 + d, a, h + 3), (-17, 0, 17), 8, 3)
    broaden(s, 0.29)


def spat(u, shaft):
    """Sweep the lower edge of the two-tone spat across the instep and round the heel."""
    stations = [(156, 0), (151, 15), (143, 28), (129, 38), (109, 46), (88, 52),
                (67, 55), (47, 51), (30, 44), (16, 36), (11, 34), (8, 24), (7, 0)]

    def ring(lift):
        half = [u.at(z, a, 1, lift) for z, a in stations]
        return np.array(half + [u.at(z, a, -1, lift) for z, a in stations[-2:0:-1]])

    edge = ring(3)
    ankle = shaft.ring(111, 2)
    fold = 0.5 * (edge + ankle) + 3.5 * shaft.outward + [0, 5, 0]
    u.s.loft(ACCENT, [ring(-1), edge, fold, ankle, *(shaft.ring(y, 1) for y in shaft.levels[1:])],
             caps=False)


def button(s):
    """Continue an asymmetric boot top down the outer quarter beneath six domed buttons."""
    stacked(s, 9, 24, 0.985, 14, SHADE)
    u = Upper(s, 111, 121, 37)
    shaft = Sleeve(s, [(126, 4), (147, 5), (171, 6), (199, 6), (222, 7), (238, 6)],
                   lambda a: 10 * cos(a) - 5 * cos(2 * a))
    u.cap(SHADE, 211, 25, thread=LINING)
    spat(u, shaft)
    edge = [(117, 32), (138, 45), (159, 58), (180, 66), (201, 68), (222, 64), (238, 59)]
    shaft.panel(MAIN, [(y, a - 13, a + 8) for y, a in edge], columns=3, lift=3)
    s.tube(SHADE, [shaft.at(y, a + 8, 3.3) for y, a in edge], 1.5, 5)
    for y, a in edge[:-1]:
        rivet(s, lambda h: shaft.at(y, a - 2, h), 5.2, LINING, 7)
        rivet(s, lambda h: shaft.at(y, a - 2, h), 2.4, GOLD, 8)
    shaft.band(SHADE, (228, 1), (230, 3), (238, 3))
    broaden(s, -0.13)


def opera(s):
    """Pinch a pair of fluted grosgrain loops across the low-cut evening slipper."""
    stacked(s, 6, 12, 0.974, 12, SHADE)
    front = vamp(s, lambda t: 149 + 23 * np.maximum(0, 1 - abs(t / 0.65)**2.4), 0.76)
    neckline(s, front, [(0, 65), (35, 54), (72, 35), (106, 19), (144, 18)], ACCENT, 2.1)

    def bow(t, d, h):
        span = 0.5 - 0.5 * np.cos(t)
        z = 184 + d * (0.50 + 0.64 * span)
        p = leather(s, side * (0.025 + 0.415 * span), z, 0.76)
        p[0] += side * h * (2 * span - 1)
        p[1] += 5 + (4 + h) * np.sin(t) + span * (d / 6)**2
        return p

    for side in (-1, 1):
        band(s, ACCENT, bow, np.linspace(0, 2 * np.pi, 13), 24, 1.7, 5)
    knot = np.array([leather(s, 0, z, 0.76) for z in (176, 184, 192)])
    s.tube(ACCENT, knot + [0, 6, 0], 7.3, 8)


def longwing(s):
    """Extend the brogued wing straight through to the heel of an open-laced blucher."""
    stacked(s, 13, 15, 1.043, 6, LINING)
    u = Upper(s, 102, 120, 45, back=4, scoop=6)
    u.roll(SHADE, 3.2)
    wing = [(13, 35), (30, 43), (74, 52), (112, 62), (156, 63),
            (177, 52), (190, 33), (201, 22), (211, 15), (218, 11)]
    u.counter(ACCENT, [(z, a, 90) for z, a in wing], 2.5)
    a = np.arange(-90, 91, 15)
    u.guard(ACCENT, a, np.interp(abs(a), (0, 15, 30, 90), (196, 209, 211, 214)))
    u.seam(THREAD, [(z, a + 2) for z, a in wing[:-1]], 1.1, 3.2)
    s.tube(THREAD, [u.arch(199 + 0.71 * abs(a), a, 3.2) for a in np.linspace(-17, 17, 9)], 1.1, 4)
    for z in range(19, 207, 10):
        angle = np.interp(z, *zip(*wing)) + 8
        for side in (-1, 1):
            rivet(s, lambda h: u.at(z, angle, side, h), 2.2, LINING, 3.6)
    u.panel(SHADE, [(89, 11, 18), (116, 0, 31), (128, 10, 38), (158, 9, 34), (175, 18, 30)])
    lace(s, [(127, 19), (140, 19), (154, 18), (167, 16)], LINING, 2, GUM, lift=1.5)
    broaden(s, 0.14)


def beat(s):
    """Rake the Cuban heel forward under a centre-seamed boot with a medial zipper."""
    s.sole(height=9, heel=39, width=0.965, toe=24, style="custom", rim=LINING)
    carved(s, (0, 53, 26, 28), (0.35, 50, 26, 29), (0.86, 43, 30, 36), role=GUM, power=0.56)
    u = Upper(s, 119, 124, 38)
    shaft = Sleeve(s, [(136, 6), (154, 6), (178, 5), (202, 5), (222, 6)], lambda a: 7 * cos(a))
    spine = [u.arch(z, 0, 1) for z in range(289, 125, -10)]
    s.tube(SHADE, spine + [shaft.at(y, 0) for y in shaft.levels], 1.85, 5)
    shaft.panel(ACCENT, [(119, 119, 168), (136, 124, 180), (154, 136, 184), (178, 145, 187),
                         (202, 163, 191), (222, 174, 193)], lift=2)
    shaft.band(SOLE, (216, 0), (219, 2), (222, 2))
    zipper(s, lambda y, d, h: shaft.at(y, -84 + d * 1.1, h), shaft.levels, SHADE, GOLD)

"""Kippbeton. Padded skate tongues, vulcanised foxing and sculpted street soles."""

from math import cos, sin, pi

import numpy as np

from footwear import ACCENT, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.boots_parts.trim import facing, tab
from footwear.geometry import unit
from footwear.salon_parts.finish import broaden
from footwear.shoe import ease
from footwear.street_parts.trim import lace as bars
from footwear.summer_parts.straps import band
from footwear.track_parts.sleeve import Sleeve
from footwear.track_parts.soles import sole, spring
from footwear.track_parts.trim import pull

from .trim import badge, zipper
from .upper import Upper


def puff(s):
    """Thread thick cords through four pairs of fabric loops on a puffed cupsole shoe."""
    sole(s, 30, 5, 1.12, 8, [(0, 3), (6, 0), (89, 0), (118, 5), (154, 0)],
         rubber=GUM, rim=LIGHT, belt=SHADE, flare=2.8)
    u = Upper(s, 121, 119, 49, back=8, scoop=17)
    u.roll(SHADE, 8)
    u.panel(ACCENT, [(13, 9, 62), (42, 23, 72), (64, 24, 73), (69, 24, 50),
                     (91, 24, 50), (98, 8, 50), (115, 7, 45), (129, 20, 33)])
    badge(u, 40, 40, LIGHT)
    u.cap(SHADE, 234, 44, thread=THREAD)

    def pad(z, a, h=0):
        rise = np.interp(z, (119, 128, 145, 178, 204), (18, 25, 16, 11, 3))
        return u.arch(z, a, rise * (1 - 0.0007 * a * a) + h)

    pillow = [[pad(z, a) for a in range(-32, 33, 8)] for z in (119, 128, 145, 164, 178, 196, 204)]
    facing(s, ACCENT, pillow, [0, -26, 0])
    for z in (134, 154, 174, 194):
        for side in (-1, 1):
            def keeper(a, d, h):
                bridge = np.interp(a, (15, 20, 25, 30, 36), (-2, 4, 5, 1, -3))
                return pad(z + d, side * a, bridge + h)

            band(s, MAIN, keeper, (15, 20, 25, 30, 36), 12, 3.8)
            if z == 194:
                continue
            cord = [pad(z + 20*t, side * (21 - 42*t), 3 + (3 + side * 3) * sin(t*pi))
                    for t in np.linspace(0, 1, 7)]
            s.tube(LIGHT, cord, 3.7, 5)
    broaden(s, 0.16)


def vert(s):
    """Block the outer ollie zone with a ribbed shield below a wraparound ankle tab."""
    sole(s, 20, 2, 1.048, 3, [(0, 2), (4, 0)], rubber=GUM, rim=LIGHT, belt=ACCENT)
    u = Upper(s, 106, 122, 42)
    shaft = Sleeve(s, [(123, 6), (146, 9), (168, 11), (187, 14), (201, 12)],
                   lambda a: 12 * cos(a) + 6 * cos(2 * a))
    u.panel(SHADE, [(93, 82, 89), (112, 33, 90), (135, 32, 90), (178, 48, 90),
                    (208, 68, 89), (216, 85, 90)], sides=(1,))
    ribs = [(110, 82), (119, 62), (128, 45), (136, 62), (140, 82),
            (148, 66), (159, 49), (167, 66), (173, 82), (190, 64)]
    s.tube(ACCENT, [u.at(z, a, 1, 3) for z, a in ribs], 2.8, 5)
    u.cap(MAIN, 256, 39, thread=SHADE)
    lace(shaft, [195, 176, 158, 141], [106, 128, 148, 169], LIGHT, METAL)
    shaft.band(ACCENT, (146, 0), (149, 5), (169, 5), (172, 0))
    shaft.panel(SHADE, [(149, 45, 99), (160, 40, 110), (169, 43, 103)], columns=6, lift=8)
    shaft.bolster(SHADE, (170, 0), (178, 5), (189, 6), (201, 0))
    tab(shaft, 180)
    badge(u, 55, 30)


def bumper(s):
    """Turn a thick vulcanised lip around the toe and taper both ends into the foxing."""
    stations = np.array([144, 165, 190, 213, 230, 244, 255, 263, 266, 269])
    inside = np.c_[s.edge(stations, -1), stations]
    outside = np.c_[s.edge(stations), stations]
    path = np.vstack((inside, [s.edge(s.length), s.length], outside[::-1]))
    normals = unit(np.gradient(path, axis=0))[:, ::-1] * [-1, 1]
    section = np.array([(-5, -8), (3, -8), (6, -4), (5, 1), (2, 5), (-6, 6)])
    rings = []
    for (x, z), (dx, dz) in zip(path, normals):
        scale = 0.25 + 0.75 * ease((z - 144) / 42)
        width, height = (section * scale).T
        width -= 4 * (1 - scale)
        rings.append(np.c_[x + dx * width, s.bed(z) - 2 + height, z + dz * width])
    s.loft(LIGHT, rings)


def shroud(s):
    """Run a swept zip down one side of the lace shield above a turned rubber skirt."""
    s.sole(height=15, width=1.025, toe=1, role=GUM, rim=LIGHT)
    u = Upper(s, 90, 121, 39, back=5, scoop=11)
    u.roll(ACCENT, 4)
    u.panel(SHADE, [(9, 12, 90), (13, 4, 90), (30, 6, 88), (57, 48, 87), (80, 68, 89),
                    (133, 77, 90), (174, 74, 90), (211, 64, 90), (225, 59, 90)])
    u.cap(LIGHT, 255, 46, thread=None)
    bumper(s)
    stops = [119, 128, 146, 162, 182, 198, 208]
    cover = [[u.arch(z, a, h) for a in np.linspace(left, right, 9)]
             for z, left, right, h in zip(stops, (-18, -35, -39, -37, -31, -21, -6),
                                          (16, 23, 30, 33, 36, 34, 23), (4, 7, 8, 8, 7, 5, 2))]
    facing(s, MAIN, cover, [0, -10, 0])

    def track(t, d, h):
        z = 327 - t
        angle = np.interp(z, stops, (12, 18, 25, 28, 31, 29, 18))
        return u.arch(z, angle + d, h + np.interp(z, stops, (3, 6, 7, 7, 6, 4, 1)))

    zipper(s, track, [327 - z for z in reversed(stops)])
    badge(u, 33, 35)


def terrace(s):
    """Fold a long football tongue down over the top bars on a low gum sole."""
    sole(s, 11, 4, 0.985, 13, [(0, 4), (8, 0), (77, 0), (99, 5), (132, 0)],
         rubber=GUM, rim=GUM)
    u = Upper(s, 91, 123, 35, scoop=8, back=9)
    u.roll(LINING, 3)
    u.counter(ACCENT, [(18, 9, 41), (32, 9, 30), (61, 10, 17)])
    u.cap(SHADE, 235, 35, thread=THREAD)
    bars(s, [(132 + 14*i, 18 - i) for i in range(6)], LIGHT, 2.15, LINING, crossed=False)
    flap = []
    for z, width, lift in ((124, 19, -1), (119, 24, 8), (120, 25, 15), (131, 29, 16),
                           (150, 32, 13), (169, 34, 11), (181, 30, 10), (187, 20, 8)):
        flap.append([u.arch(z, a, lift) for a in np.linspace(-width, width, 9)])
    facing(s, ACCENT, flap, [0, -3, 0])
    s.tube(THREAD, [row[0] for row in flap[2:]] + flap[-1][1:] + [row[-1] for row in flap[-2:1:-1]], 1.2, 5)
    badge(u, 93, 40)


def pods(s):
    """Open flex channels between discrete chamfered foam cushions."""
    for start, end in ((6, 44), (50, 86), (138, 170), (175, 215), (220, 251), (255, 272)):
        rings = []
        for y, bevel, spread in ((0, 4, -2), (4, 2, 3), (11, 0, 5), (15, 0, 1)):
            bounds = [start + bevel, (start + end)/2, end - bevel]
            ring = []
            for side in (-1, 1):
                for z in bounds[::side]:
                    ring.append((s.edge(z, side) + side * spread, y + spring(s, z), z))
            rings.append(ring)
        s.loft(SOLE, rings[:2])
        s.loft(ACCENT, rings[1:], caps=False)


def viaduct(s):
    """Brace the split foam sole with three curved ribs feeding a raised lace rail."""
    sole(s, 36, 11, 1.065, 5, [(0, 12), (83, 12), (94, 22), (117, 24), (141, 12)], flare=6)
    pods(s)
    u = Upper(s, 113, 120, 43, back=9, scoop=15)
    u.roll(ACCENT, 6)
    pull(s, 119, SHADE, width=17, back=8)
    u.panel(SHADE, [(8, 12, 80), (27, 24, 89), (72, 54, 89), (101, 80, 90)])
    u.seam(ACCENT, [(210, 87), (217, 63), (230, 46), (250, 33), (257, 16), (258, 0)], 2.5)
    for start, end in ((42, 125), (99, 148), (188, 171)):
        profile = [(start, 82, 90), (0.55 * start + 0.45 * end, 45, 62), (end, 17, 26)]
        u.panel(ACCENT, sorted(profile), lift=4)
    bars(s, [(126, 20), (148, 20), (171, 20)], LINING, 2.8, METAL, rise=5, lift=3)
    badge(u, 19, 47, LIGHT)

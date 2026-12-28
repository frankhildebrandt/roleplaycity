"""Grippy climbing slippers, cushioned trainers and deep street soles."""

import numpy as np

from footwear import ACCENT, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.geometry import unit
from footwear.street_parts.trim import arch, binding, flank, lace, panel, toecap, tongue
from footwear.summer_parts.platforms import inlay
from footwear.summer_parts.straps import band


def climbing(s):
    """Wrap the outside toes in rubber and sweep the rand up to twin pull tabs."""
    s.sole(height=9, width=0.93, toe=-4, rim=SOLE)
    s.upper(collar=94, throat=130, toe=34)
    binding(s, ACCENT, 3.8)
    seam = [(a, 205 - 0.27 * a - 27 * (a / 90) ** 2) for a in range(-90, 91, 10)]
    toecap(s, SOLE, seam)
    s.tube(ACCENT, [arch(s, z, a, 2.3) for a, z in seam], 2.3, 5)
    for side in (-1, 1):
        panel(s, side, SOLE, [(2, 9, 47), (9, 9, 68), (15, 9, 74), (31, 9, 68), (52, 9, 45),
                              (73, 9, 25), (104, 9, 18), (130, 9, 27), (165, 9, 17), (201, 9, 14)])
        path = ((7, 64), (12, 72), (24, 55), (48, 41), (76, 35), (114, 35), (140, 27), (147, 12))
        s.tube(ACCENT, [flank(s, side, z, y, 2.5) for z, y in path], 3.2, 5)
        loop = np.array([(54, 4), (86, 7), (115, 10), (122, 17), (117, 24), (87, 25)])
        inner = loop + 3 * unit(np.gradient(loop, axis=0))[:, ::-1] * [-1, 1]
        x = side * 11
        s.loft(ACCENT, [[(x - 5, *p), (x + 5, *p), (x + 5, *q), (x - 5, *q)] for p, q in zip(loop, inner)])

        def elastic(a, d, h):
            crossing = (side + 1) * 2.1 * np.cos(np.radians(a)) ** 4
            return arch(s, 161 + side * a * 0.21 + d, a, 0.5 + h + crossing)

        band(s, SHADE, elastic, range(-90, 91, 10), 18, 3.6)
        s.tube(ACCENT, [elastic(a, 0, 3.8) for a in range(-90, 91, 10)], 1.7, 5)


def trainer(s):
    """Anchor a pair of opposed wide tabs in the side cage above split foam pads."""
    s.sole(height=22, heel=13, width=1.07, toe=7, style="wedge", rim=LIGHT)
    s.upper(collar=116, throat=119, toe=44)
    binding(s, SHADE, 6)
    tongue(s, LINING, [(119, 29, 11), (137, 29, 6), (160, 27, 4), (188, 22, 2)])
    for sign, start, role in ((-1, 144, ACCENT), (1, 177, MAIN)):
        def strap(a, d, h):
            taper = np.interp(a, [42, 56, 61], [1, 0.9, 0.6])
            extra = np.interp(a, (-84, -45, 0, 45, 61), (-1, 0, 5, 0, -1))
            return arch(s, start + d * taper - a * 0.17, sign * a, extra + h)

        band(s, role, strap, [-84, -65, -44, -23, -10, 0, 12, 28, 42, 56, 61], 29, 6)
        for a in (43, 52):
            s.tube(THREAD, [strap(a, d, 6.2) for d in (-10, 0, 10)], 1.7, 4)
    for side in (-1, 1):
        panel(s, side, ACCENT, [(9, 42, 69), (19, 38, 83), (34, 36, 84), (52, 35, 74), (69, 35, 68),
                                (87, 34, 69), (107, 30, 81), (128, 27, 76), (143, 28, 42)])
        for z in (44, 58, 72, 86):
            vent = [flank(s, side, z + dy * 0.35, 55 + dy, 3) for dy in (-9, 0, 9)]
            s.tube(SHADE, vent, 2.8, 5)
        for z in (21, 54, 87, 155, 188, 221):
            rings = []
            for d, lift in ((-14, -2), (-10, 3), (10, 3), (14, -2)):
                x = s.edge(z + d, side)
                rings.append([(x + side * (lift + dx), y + 0.2 * d, z + d)
                              for dx, y in ((-9, 6), (0, 6), (2, 15), (-8, 18))])
            s.loft(SHADE if z < 100 else ACCENT, rings)
    seam = [(a, 237 - 46 * (a / 90) ** 2) for a in range(-90, 91, 10)]
    toecap(s, SHADE, seam)
    s.tube(THREAD, [arch(s, z, a, 2.5) for a, z in seam], 1.2, 5)


def platform(s):
    """A layered creeper sole with fluted walls, broad bar laces and a contrast saddle."""
    s.sole(height=43, heel=6, width=1.09, toe=9, style="wedge", role=GUM, rim=LIGHT)
    s.upper(collar=124, throat=117, toe=48)
    binding(s, ACCENT, 6)
    tongue(s, SHADE, [(117, 33, 11), (147, 32, 7), (176, 27, 4), (194, 23, 2)])
    lace(s, [(128, 24), (146, 23), (164, 22), (182, 20)], LIGHT, 3.6, METAL, crossed=False, rise=7)
    for side in (-1, 1):
        panel(s, side, ACCENT, [(35, 49, 73), (60, 49, 77), (94, 49, 96), (123, 48, 100),
                                (149, 45, 90), (173, 44, 71), (197, 45, 54)])
        piping = ((34, 74), (60, 78), (94, 97), (123, 101), (149, 91), (173, 72), (197, 55))
        s.tube(THREAD, [flank(s, side, z, y, 2.5) for z, y in piping], 1.7, 5)
        for z in (84, 106):
            s.tube(METAL, [flank(s, side, z, 65, d) for d in (1, 4)], 5, 9)
            s.tube(SHADE, [flank(s, side, z, 65, d) for d in (3, 5)], 3, 8)
        run = (6, 10, 25, 43, 61, 80, 105, 127, 150, 169, 190, 213, 230, 260)
        inlay(s, side, SHADE, run, lambda z, t: s.bed(z) - 7 + 2.7 * t)
        for z in range(19, 255, 17):
            rings = []
            for h, dx in ((11, -1), (13, 2.7), (29, 2.7), (33, -1)):
                d = z + h * 0.25
                rings.append([(s.edge(d + dz, side) + side * (dx + x), s.bed(d + dz) - h, d + dz)
                              for x, dz in ((-5, -5), (0, -4), (0, 4), (-5, 5))])
            s.loft(LIGHT, rings)

"""A light blucher, side-laced Haferl, Norwegian split toe and two-tone saddle."""

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE, THREAD
from footwear.street_parts.trim import arch, binding, flank, instep, lace, panel, tongue
from footwear.summer_parts.straps import band

from .finish import broaden, overlay, stacked, welt


def blucher(s):
    """Two short open eye stays leave most of this elongated vamp unbroken."""
    stacked(s, 7, 11, 0.94, 17)
    s.upper(collar=94, throat=123, toe=34)
    binding(s, SHADE, 2)
    tongue(s, MAIN, [(123, 19, 6), (137, 21, 3), (155, 16, 1)])
    for side in (-1, 1):
        stays = [(123, 10, 52), (130, 9, 55), (145, 7, 58), (153, 9, 53),
                 (158, 19, 46), (161, 30, 40)]
        edge = overlay(s, ACCENT, [(z, a * side, b * side) for z, a, b in stays])
        s.tube(SHADE, edge[:, -1], 1.25, 5)
        line = [(14, 76), (26, 68), (48, 54), (70, 43), (87, 38), (101, 37),
                (109, 40), (115, 47), (119, 56)]
        s.tube(SHADE, [flank(s, side, z, y, 1) for z, y in line] + [edge[0, -1]], 1.3, 5)
    lace(s, [(131, 18), (146, 16)], LINING, 1.8, METAL, rise=4, lift=1.6)
    s.tube(LINING, [instep(s, 146, x, 5) for x in (-16, -8, 0, 8, 16)], 1.75)
    broaden(s, -0.22)


def haferl(s):
    """Shift the opening down the outside and scallop the projecting dust tongue."""
    stacked(s, 15, 16, 1.06, 3, GUM)
    s.upper(collar=114, throat=116, toe=46)
    binding(s, LINING, 3)
    welt(s, SHADE, 2.3)
    rows = [(116, 10, 65), (128, 12, 68), (145, 15, 69), (161, 14, 65),
            (177, 14, 58), (184, 20, 52), (189, 29, 42)]
    overlay(s, SHADE, rows)
    teeth = [arch(s, 120 + 3.8 * (i % 2), 13 + 3.6 * i, 3.1) for i in range(15)]
    s.tube(ACCENT, teeth, 1.5)

    def eye(z, side, h):
        return arch(s, z, 41 + 12 * side - 0.09 * (z - 125), h)

    for side in (-1, 1):
        for z in (131, 146, 161, 176):
            s.tube(GOLD, [eye(z, side, 1), eye(z, side, 4)], 4.1, 8)
            if z == 176:
                continue
            path = [eye(z + 15 * t, side * (1 - 2 * t), 4 + (4 + 2 * side) * np.sin(t * np.pi))
                    for t in np.linspace(0, 1, 7)]
            s.tube(ACCENT, path, 2.2)
        cap = [(8, 31, 71), (20, 31, 83), (39, 31, 79), (65, 31, 56), (89, 29, 32)]
        panel(s, side, SHADE, cap)
    broaden(s, 0.38)


def norwegian(s):
    """Run the raised apron seam into a central ridge folded down over the toe."""
    stacked(s, 13, 17, 1.025, 12, LINING)
    s.upper(collar=106, throat=119, toe=40)
    binding(s, SHADE, 2.6)
    welt(s, GUM, 1.7)
    plug = [(144, 23), (152, 28), (162, 34), (175, 39), (193, 42), (211, 42),
            (227, 39), (241, 32), (251, 22), (256, 12), (258, 3)]
    apron = overlay(s, MAIN, [(z, -a, a) for z, a in plug], 3.4)
    edge = np.vstack((apron[:, 0], apron[::-1, -1]))
    s.tube(ACCENT, edge, 2.55)
    for side in (-1, 1):
        seam = [arch(s, z, side * (a + 5), 1.4) for z, a in plug]
        s.tube(SHADE, seam, 1.3, 5)
    fold = [arch(s, z, 0, h) for z, h in ((257, 3.4), (262, 2), (270, 2), (277, 1.9), (280, 1))]
    x, y, _ = fold[-1]
    s.tube(ACCENT, [*fold, (x, y - 4, 281.6), (x, s.bed(281), 281.5)], 2.1, 7)
    tongue(s, SHADE, [(119, 26, 6), (135, 23, 3), (158, 23, 2), (166, 20, 1)])
    lace(s, [(128, 21), (140, 19), (152, 18), (164, 17)], LINING, 2, ACCENT, rise=4, lift=1.9)
    broaden(s, 0.12)


def saddle(s):
    """Flare a two-tone instep saddle down both sides to a crepe sole."""
    s.sole(height=15, heel=7, width=0.975, toe=5, style="wedge", role=GUM, rim=LIGHT)
    s.upper(collar=97, throat=113, toe=37)
    binding(s, ACCENT, 3.1)

    def cover(a, d, h):
        curve = np.sin(np.radians(a)) ** 2
        z = 151 - 12 * curve + d * (1 - 0.29 * curve)
        return np.array(arch(s, z, a, h - 0.8))

    angles = np.linspace(-90, 90, 21)
    band(s, ACCENT, cover, angles, 74, 3.4, 8)
    for d in (-33, 33):
        s.tube(THREAD, [cover(a, d, 3.6) for a in angles], 1.1, 5)
    lace(s, [(123, 17), (137, 17), (151, 16), (165, 14), (178, 12)], LIGHT, 2.2, LINING, rise=3, lift=2)
    for side in (-1, 1):
        cap = [(8, 22, 62), (10, 22, 71), (13, 22, 80), (16, 22, 85), (21, 22, 87),
               (26, 22, 86), (31, 22, 79), (37, 22, 63), (43, 22, 45), (50, 22, 32), (57, 22, 24)]
        panel(s, side, ACCENT, cap, 2.8)

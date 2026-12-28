"""Closed Oxford lacing and a broad, punched wingtip brogue."""

import numpy as np

from footwear import ACCENT, GUM, LINING, MAIN, SHADE, THREAD

from .trim import arch, binding, flank, inset, instep, lace, panel, patch, stud, toecap


def facings(s, role, gap):
    """Set the distance between the two leather eye stays at the throat."""
    for sign in (-1, 1):
        stays = [(s.throat, gap, 25), (137, gap, 26), (154, gap * 0.8, 24),
                 (172, gap * 0.6, 21), (183, 1, 18)]
        rows = [[instep(s, z, sign * x, 1.7) for x in np.linspace(a, b, 3)] for z, a, b in stays]
        patch(s, role, rows, [0, -3, 0])


def oxford(s):
    s.sole(height=9, heel=18, width=0.93, toe=18, style="block", rim=GUM)
    s.upper(collar=110, throat=120, toe=35)
    binding(s, ACCENT, 2)
    facings(s, MAIN, 1.5)
    lace(s, [(129, 14), (140, 14), (151, 13), (162, 12), (173, 11)],
         LINING, 1.6, SHADE, crossed=False, rise=1.5)
    seam = [(a, 218 - 9 * (a / 90) ** 2) for a in range(-90, 91, 15)]
    toecap(s, SHADE, seam)
    for d, role in ((1, LINING), (6, ACCENT)):
        s.tube(role, [arch(s, z + d, a, 2.5) for a, z in seam], 1.1, sides=4)
    for side in (-1, 1):
        edge = [(16, 86), (34, 79), (56, 76), (77, 74), (98, 70), (114, 59),
                (123, 43), (134, 31), (152, 20), (162, 14)]
        s.tube(SHADE, [flank(s, side, z, y, 1) for z, y in edge], 1.6, sides=4)
        s.tube(SHADE, [flank(s, side, z, y, 1) for z, y in
                       ((29, 104), (34, 79), (39, 58), (52, 29))], 1.3, sides=4)


def wing(s):
    """Sweep both wings back to the waist, then punch the edge and the toe medallion."""
    curve = [(0, 194), (8, 205), (17, 214), (26, 217), (35, 213), (44, 199),
             (53, 181), (62, 165), (72, 152), (82, 142), (90, 136)]
    seam = [(-a, z) for a, z in reversed(curve[1:])] + curve
    toecap(s, ACCENT, seam)
    s.tube(THREAD, [arch(s, z + 2, a, 3) for a, z in seam], 1.15, sides=4)
    for a, z in seam[1:-1]:
        rim = [arch(s, z + 9 - 2.4 * np.sin(t), a + 3 * np.cos(t), 3.2)
               for t in np.arange(6) * (np.pi / 3)]
        inset(s, LINING, rim, arch(s, z + 9, a, -1))
    for t in np.arange(12) * (np.pi / 6):
        stud(s, LINING, 235 + 10 * np.cos(t), 19 * np.sin(t), 2.1, 3.6)
    for x in (-7, 0, 7):
        stud(s, LINING, 235, x, 2.5, 3.6)


def budapest(s):
    s.sole(height=14, heel=19, width=1.04, toe=9, style="block", rim=GUM)
    s.upper(collar=112, throat=119, toe=41)
    binding(s, SHADE, 3)
    facings(s, SHADE, 8)
    lace(s, [(129, 18), (144, 17), (159, 16), (174, 14)], LINING, 2, ACCENT, rise=3)
    wing(s)
    for side in (-1, 1):
        edge = [(11, 33, 75), (23, 33, 86), (40, 33, 81), (57, 33, 68),
                (70, 32, 49), (83, 31, 40), (99, 29, 33)]
        panel(s, side, ACCENT, edge)
        s.tube(THREAD, [flank(s, side, z, y - 3, 3) for z, _, y in edge], 1.2, sides=4)

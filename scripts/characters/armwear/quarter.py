"""Work leather, salvage denim, street padding and evening cuffs for both adult rigs."""

import numpy as np

from armwear.mesh import WRIST, ease, ring
from underwear.panels import BAND, CLOTH, SKIN, STITCH


def welder(s):
    """Flare the split leather towards the elbow and rivet a sloping shield over the outside."""
    a = ring()
    h = np.linspace(1.13 + 0.045 * np.sin(a), WRIST, 17)
    bell = 13 * ((WRIST - h) / 0.86) ** 2
    bell[:2] += 3
    role = np.full((16, len(a)), CLOTH)
    role[[0, -2]] = BAND
    role[:, 4:6] = STITCH
    s.panel(h, a, ease(h) + bell, role)
    a = np.linspace(-0.67, 1.49, 11)
    h = np.linspace(1.28 + 0.05 * a, 1.80 - 0.06 * (a - 0.41) ** 2, 10)
    relief = 13 * ((WRIST - h) / 0.86) ** 2 + 3.5
    s.panel(h, a, ease(h) + relief, BAND, closed=False, thickness=4)
    for angle in (-0.5, 1.32):
        s.stud(1.316 + 0.05 * angle, angle, 4, 14)
        s.stud(1.71, angle, 4, 7)


def spiked(s):
    """Bridge two leather collars with keepers and stagger the two rows of metal studs."""
    for a in (0.25, 2.45, -1.96):
        h = np.linspace(1.57, 1.89, 8)[:, None]
        s.panel(h, a + np.linspace(-0.22, 0.22, 4), ease(h), BAND, closed=False)
    for level, shift in ((1.61, 0.0), (1.85, 0.27)):
        s.band(level - 0.079, level + 0.079, rise=2.5, rows=5)
        for angle in np.linspace(-1.59, 2.01, 7):
            s.stud(level, angle + shift, 6, 18)


def scrap(s, level, angle, slope, rise):
    """Catch the edges of a slanted patch with short individual running stitches."""
    a = np.linspace(-0.78, 0.78, 9)
    h = np.linspace(-0.115, 0.115, 6)[:, None] + level + slope * a
    s.panel(h, a + angle, ease(h) + rise, BAND, closed=False, thickness=rise + 1)
    for end in (-0.088, 0.088):
        for x in np.linspace(-0.61, 0.61, 5):
            thread = x + np.array([-0.10, 0.10])
            h = np.array([[-0.006], [0.006]]) + level + end + slope * thread
            s.panel(h, angle + thread, ease(h) + rise + 1.5, STITCH, closed=False, thickness=2)


def mended(s):
    """Leave a few tears between the two overlapping scraps and cut the hem unevenly."""
    a = ring()
    h = np.linspace(0.91 + 0.08 * np.sin(3 * a) + 0.025 * np.cos(10 * a), WRIST, 22)
    role = np.full((21, len(a)), CLOTH)
    role[0, ::3] = SKIN
    role[3, 10:15] = role[8, 17:20] = role[17, 12:16] = SKIN
    role[-2:] = BAND
    s.panel(h, a + 0.26 * np.sin(5 * h), ease(h), role)
    scrap(s, 1.29, 0.12, -0.07, 3)
    scrap(s, 1.56, 0.74, 0.08, 5)


def pads(s):
    """Space domed impact pads down a compression sleeve, leaving the elbow free to bend."""
    s.band(0.61, WRIST, rows=30)
    s.band(0.59, 0.66, BAND, rise=2, rows=3)
    s.band(1.83, 1.91, BAND, rise=2, rows=3)
    u = np.linspace(-1, 1, 11)
    v = np.linspace(-1, 1, 5)[:, None]
    for i, level in enumerate((1.22, 1.38, 1.54, 1.70)):
        a = 0.38 + (1.32 - 0.06 * i) * u * (1 - 0.10 * v**4)
        h = level + 0.071 * v * (1 - 0.19 * u**4) + 0.032 * (1 - u**2)
        pad = (1 - u**4) * (1 - v**4)
        s.panel(h, a, ease(h) + 2 + 10 * pad, BAND, closed=False, thickness=3)


def cuff(s):
    """Turn a double cuff back from the wrist and close its two leaves with a raised link."""
    s.band(1.60, WRIST, rows=8)
    a = np.linspace(0.51, 2 * np.pi + 0.38, 32)
    h = np.linspace(1.65 + 0.064 * np.maximum(0, np.cos(a - 0.45))**8, WRIST, 7)
    lift = np.linspace(7.5, 2, 7)[:, None] + 8 * np.maximum(0, np.cos(a - 0.45))**12
    role = np.full((6, 31), CLOTH)
    role[:, [0, -1]] = BAND
    role[-1] = STITCH
    s.panel(h, a, ease(h) + lift, role, closed=False, thickness=4)
    s.stud(1.82, 0.45, 10, 18)


CUTS = (welder, spiked, mended, pads, cuff)

"""Open cut-outs, mesh and ribbon ties reveal the tattooed skin through actual gaps."""

import numpy as np

from armwear.mesh import WRIST, ease, ring
from underwear.panels import BAND, CLOTH, SKIN, STITCH


def slashes(s):
    """Alternate narrow vent slits with wider panels, leaving the inside seam uncut."""
    a = ring()
    h = np.linspace(0.77 - 0.08 * np.cos(a), WRIST, 25)
    h += 0.12 * np.sin(a) * np.sin(np.linspace(0, np.pi, 25))[:, None]
    role = np.zeros((24, len(a)), int)
    for i in range(3, 22, 3):
        role[i, 7 + i % 2:20 - i % 2] = SKIN
    role[[0, -1]] = BAND
    s.panel(h, a, ease(h), role)


def diamond(s):
    """Knit two families of diagonal ribbons between solid cuffs."""
    s.band(1.04, 1.16, BAND, rows=4, rise=2)
    s.band(1.80, WRIST, rows=4, rise=2)
    h = np.linspace(1.135, 1.83, 21)[:, None]
    for start in ring(6):
        for direction in (-1, 1):
            angle = start + direction * (h - 1.135) * 7.5
            s.panel(h, angle + [-0.102, 0.102], ease(h) + direction * 0.82, closed=False, thickness=1.6)


def corset(s):
    """Cross contrasting tapes over a long open channel between two stitched plackets."""
    h = np.linspace(0.78, WRIST, 25)[:, None]
    a = ring() + 0.44
    role = np.zeros((24, len(a)), int)
    role[[0, -1]] = BAND
    role[6:21, 10:14] = SKIN
    role[5:22, [9, 14]] = STITCH
    s.panel(h, a, ease(h), role)
    levels = np.linspace(1.068, 1.796, 7)
    for sign in (-1, 1):
        for level in levels:
            s.stud(level, 0.44 + sign * 0.64, 4.7, 4)
        for i, (start, end) in enumerate(zip(levels, levels[1:])):
            a = 0.44 + np.linspace(-0.64, 0.64, 7)
            path = np.linspace(start + 0.005, end - 0.005, 7)[::sign * (-1)**i]
            h = path + np.array([[-0.014], [0.014]])
            s.panel(h, a, ease(h) + 2.2 + sign * 1.3, BAND, closed=False, thickness=1.8)


def spiral(s):
    """Two long bias-cut wraps wind around bare skin from the biceps to a ribbed wrist."""
    s.band(0.51, 0.65, rows=4)
    s.band(1.78, WRIST, BAND, rows=4)
    for direction in (-1, 1):
        h = np.linspace(0.61, 1.81, 53)[:, None]
        a = 0.54 + direction * (h - 0.61) * (2 * np.pi / 0.73)
        angle = a + np.linspace(-0.46, 0.46, 5)
        roles = [STITCH, CLOTH, CLOTH, STITCH] if direction > 0 else [CLOTH] * 4
        s.panel(h, angle, ease(h) + direction * 1.2, roles, closed=False, thickness=2)

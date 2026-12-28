"""Short athletic cuffs, racing panels, overlapping boxing wraps and studded leather."""

import numpy as np

from armwear.mesh import WRIST, ease, ring
from underwear.panels import BAND, CLOTH, STITCH


def pulse(s):
    """Two narrow stripes frame a low terry wristband."""
    h = np.array([1.62, 1.636, 1.658, 1.686, 1.71, 1.82, 1.85, 1.88, 1.918, WRIST])[:, None]
    roles = [STITCH, CLOTH, BAND, CLOTH, CLOTH, CLOTH, BAND, CLOTH, STITCH]
    relief = np.array([0, 3, 3, 3, 2, 2, 3, 3, 3, 0])[:, None]
    s.panel(h, ring(), ease(h) + relief, np.array(roles)[:, None])


def sprint(s):
    """Sweep a forked stripe around the triceps and back along the forearm."""
    angle = ring()
    h = np.linspace(0.47 - 0.045 * np.cos(angle), WRIST, 27)
    a = angle + 0.48 + 0.73 * np.sin(4.5 * (h - 0.54))
    role = np.zeros((26, len(angle)), int)
    role[:, [10, 14]] = STITCH
    role[:, 11:13] = BAND
    role[[0, -1]] = BAND
    role[[2, -3]] = STITCH
    s.panel(h, a, ease(h), role)


def boxing(s):
    """Roll overlapping diagonal wraps towards a broad fastening tab."""
    a = ring()
    h = np.linspace(1.13 + 0.09 * np.sin(a), WRIST, 25)
    row = np.arange(len(h))[:, None]
    h += 0.076 * np.sin(a - 0.8) * np.sin(row * np.pi / 12)
    tuck = np.array([0, 1, 2.8, 3])[row % 4]
    role = np.where(row[:-1] % 4 == 3, STITCH, CLOTH)
    role[-4:-1] = BAND
    s.panel(h, a, ease(h) + tuck, role)
    s.panel(np.linspace(1.82, 1.912, 3)[:, None], np.linspace(-0.2, 1.25, 7), 12, CLOTH, closed=False)


def bracer(s):
    """Peak the leather towards the elbow and fasten three raised straps with pairs of studs."""
    a = ring()
    h = np.linspace(1.21 - 0.19 * np.cos(a - 0.45), WRIST, 19)
    role = np.zeros((18, len(a)), int)
    role[:, [10, 16]] = STITCH
    role[[0, -1]] = BAND
    s.panel(h, a, ease(h) + 1.7 * np.cos(a - 0.45)**4, role)
    for level in (1.33, 1.56, 1.81):
        s.band(level - 0.042, level + 0.042, STITCH, rise=4, rows=3)
        for angle in (0.03, 0.85):
            s.stud(level, angle, 6, 8)


def harness(s):
    """Join four separated belts to a narrow spine at the outside and inside of the arm."""
    for angle in (0.45, 0.45 + np.pi):
        h = np.linspace(1.095, 1.91, 16)[:, None]
        s.panel(h, angle + np.linspace(-0.36, 0.36, 4), ease(h), [STITCH, CLOTH, STITCH], closed=False)
    for level in (1.13, 1.38, 1.63, 1.89):
        s.band(level - 0.05, level + 0.05, rise=2.8, rows=3)
        s.stud(level, 0.45, 6, 7)

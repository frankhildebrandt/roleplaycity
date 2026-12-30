"""Long opera styles, scalloped lace, gathered and fluted silhouettes."""

import numpy as np

from armwear.mesh import WRIST, ease, ring
from complexion import fade
from underwear.panels import BAND, BUTTON, CLOTH, LACE, SKIN, STITCH


def gothic(s):
    """Point the upper edge into four arches and echo them in a deep contrasting gauntlet."""
    a = ring(32)
    wave = abs(np.sin(2 * a))
    h = np.linspace(0.55 + 0.21 * wave, WRIST, 24)
    h[-7:] = np.linspace(1.53 + 0.14 * wave, WRIST, 7)
    role = np.zeros((23, len(a)), int)
    role[0] = BAND
    role[1] = STITCH
    role[-6] = BAND
    role[-5:-1, ::8] = BUTTON
    role[-1] = STITCH
    opening = fade(1.50, 1.92, h)
    flare = opening * (9 + 6 * np.cos(4 * a))
    s.panel(h, a, ease(h) + flare, role, thickness=3, fall=3 * opening)


def opera(s):
    """Slant a smooth satin top high over the outside of the arm and set a row of pearl buttons."""
    a = ring()
    h = np.linspace(0.39 - 0.145 * np.cos(a - 0.15), WRIST, 30)
    role = np.zeros((29, len(a)), int)
    role[[0, -1]] = STITCH
    role[1] = BAND
    s.panel(h, a, ease(h), role)
    for t in np.linspace(1.41, 1.83, 6):
        s.stud(t, 0.24, 4.6)


def petal(s):
    """Scalloped lace with a row of eyelets below the upper edge and a second wrist border."""
    a = ring(32)
    h = np.linspace(0.63 - 0.054 * np.cos(8 * a), WRIST, 25)
    role = np.zeros((24, len(a)), int)
    role[:5] = LACE
    role[1:3, 1::4] = SKIN
    role[-4:] = LACE
    role[[5, -5]] = STITCH
    across = np.maximum(1 - np.arange(25) / 5, 1 - np.arange(24, -1, -1) / 4)[:, None]
    s.panel(h, a, ease(h) + 4 * np.maximum(0, across), role, lace=1 - np.clip(across, 0, 1))


def ruche(s):
    """Gather the silk in deep travelling folds along two opposed seams."""
    a = ring()
    h = np.linspace(0.85 + 0.07 * np.sin(a), WRIST, 42)
    phase = np.linspace(0, 2 * np.pi, len(h))[:, None]
    roll = 0.5 + 0.5 * np.cos(phase * 9 + 1.7 * np.sin(a) + 0.6 * np.sin(3 * a))
    loose = np.sin(phase / 2)**0.7
    fullness = (4 + 11 * roll) * loose
    role = np.zeros((41, len(a)), int)
    role[:2] = role[-3:] = BAND
    s.panel(h, a, ease(h) + fullness, role, fall=2 * loose)


def bell(s):
    """Fan the lower arm into a pleated bell, with the longer lobe on the outside."""
    a = ring(32)
    h = np.linspace(1.06, WRIST - 0.105 * (1 - np.cos(a)), 20)
    opening = np.linspace(0, 1, len(h))[:, None]
    flare = opening**2.5 * (31 + 9 * np.cos(8 * a) + 7 * np.cos(a))
    role = np.zeros((19, len(a)), int)
    role[0] = role[-2] = BAND
    role[-1] = STITCH
    fall = opening**2.5 * (12 + 3 * np.cos(a))
    s.panel(h, a, ease(h) + flare, role, thickness=3, fall=fall)


def balloon(s):
    """A loose sleeve with a fitted elbow, bloused above a tightly gathered wristband."""
    a = ring(28)
    h = np.linspace(0.57, WRIST, 28)[:, None]
    puff = fade(1.04, 1.70, h) * fade(1.84, 1.73, h)
    upper = np.exp(-((h - 0.77) / 0.13)**2)
    fold = 1 + 0.19 * np.cos(7 * a + 1.3 * h) + 0.11 * np.sin(3 * a)
    role = np.zeros((27, len(a)), int)
    role[:2] = role[-2:] = BAND
    role[8] = STITCH
    s.panel(h, a, ease(h) + (27 * puff + 11 * upper) * fold, role, fall=8 * puff)


def flounces(s):
    """Three separate flounces increase in sweep towards the hand."""
    a = ring(32)
    for i in range(3):
        t = np.linspace(0, 1, 8)[:, None]
        wave = np.cos(8 * a + i * 0.86)
        start = 1.00 + i * 0.29
        h = start + t * (0.33 + 0.027 * wave)
        opening = t**1.5
        rise = (16 + 5 * i + 6 * wave) * opening
        role = np.array([BAND, CLOTH, CLOTH, CLOTH, CLOTH, LACE, LACE])
        s.panel(h, a, ease(h) + rise, role[:, None], lace=np.clip(3.5 * (1 - t), 0, 1),
                thickness=2, fall=(5 + 2 * i) * opening)

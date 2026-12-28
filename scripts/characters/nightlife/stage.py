"""Layered flapper fringe and paired faceted shoulder pieces for the stage."""

import numpy as np

from dresses.bindings import shifted
from underwear.panels import BAND, BUTTON, STITCH

from .hardware import stud
from .skirt import silhouette


def fan(front, shoulder):
    """Grow a stepped Art Deco fan from the diamond at the centre of the bodice."""
    for side in (-1, 1):
        for i in range(4):
            root = [side * (0.004 + 0.005 * i), shoulder - 0.241 + 0.013 * i]
            tip = [side * (0.023 + 0.030 * i), shoulder - 0.130 - 0.006 * i]
            front.tape(np.linspace(root, tip, 10), 0.010, STITCH if i % 2 else BAND)
            front.button(*tip, 0.006, 0.010)
    stud(front, 0, shoulder - 0.249, 0.014)


def fringe(shell, skirt):
    """Rig the root and tip of each tapered tassel to two different levels of the skirt."""
    angle = skirt.angle
    along = np.column_stack((np.cos(angle), np.zeros_like(angle), np.sin(angle)))
    outward = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    profile = (-along, along, -0.55 * outward)
    for i, t in enumerate((0.36, 0.57, 0.79)):
        upper = skirt.ring(t * skirt.length)
        lower = skirt.ring(min(1, t + 0.24) * skirt.length)
        silhouette(skirt, upper, t)
        silhouette(skirt, lower, min(1, t + 0.24))
        upper = shifted(upper, 0.004 * outward + (i % 2) * 0.010 * along)
        swing = (0.013 * np.cos(angle * 4 + i))[:, None] * along
        lower = shifted(lower, 0.034 * outward + swing)
        lower[:, 1] -= 0.008 + 0.011 * np.sin(angle * 5 + i) + 0.062 * (i == 2)
        top = np.column_stack([shell.add(shifted(upper, 0.010 * p)) for p in profile])
        end = np.column_stack([shell.add(shifted(lower, 0.005 * p)) for p in profile])
        ink = np.where(np.arange(len(top)) % 3 == i, BUTTON, BAND)
        tips = shell.add(shifted(lower, [0, -0.014, 0]))
        shell.panel(top[:, ::-1], ink[:, None])
        for side in range(3):
            a, b = top[:, side], top[:, (side + 1) % 3]
            c, d = end[:, side], end[:, (side + 1) % 3]
            shell.panel(np.column_stack((a, b, c)), ink[:, None])
            shell.panel(np.column_stack((b, d, c)), ink[:, None])
            shell.panel(np.column_stack((c, d, tips)), BUTTON)


def prism(front, shoulder, width, waist):
    """Crease a mirrored pair of wing caps and pin the central chevrons to the waist."""
    for side in (-1, 1):
        root = front.pin([[side * 0.57 * width, shoulder - 0.012]], 0.007)
        anchor = np.repeat(root, 5, axis=0)
        for i in range(2):
            x = side * np.array([0.001, 0.064, 0.127, 0.185, 0.145])
            y = np.array([0.014, 0.072, 0.102, 0.151, 0.003]) - 0.042 * i
            z = np.array([0.002, 0.015, 0.028, 0.073, 0.034])
            edge = np.column_stack((x, y, z))
            ridge = shifted(anchor, edge * [1, 0.91, 1] + [0, -0.025, -0.022])
            back = shifted(anchor, edge + [0, -0.016, 0.064])
            inside = shifted(anchor, edge * [0.85, 0.63, 1] + [0, -0.030, 0.022])
            rows = [row[::-side] for row in (ridge, shifted(anchor, edge), back)]
            front.shell.facing(rows, [5, STITCH], inside[::-side], False)
        for i in range(2):
            path = np.linspace([side * 0.114, waist + 0.148 - 0.056 * i], [0, waist + 0.040 - 0.040 * i], 16)
            front.tape(path, 0.012, BUTTON if i else BAND, 0.006)
    stud(front, 0, waist + 0.025, 0.017)

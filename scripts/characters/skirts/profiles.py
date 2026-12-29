"""Fit each side seam and style the skirt below the shared waist."""

import numpy as np

from complexion import fade
from underwear.panels import CLOTH, LACE


def point_phase(angle):
    """Keep the four long corners and the folds that run towards them on the same bias."""
    return 2 * angle + 0.42


def tucks(t, fold):
    """Trace one of the three seams that gather the front panel into the tulip pin."""
    return 0.058 + (0.044 * fold - 0.036) * t + (0.027 + 0.009 * fold) * np.sin(np.pi * t)


def petal(skirt, row, edge):
    """Let the fabric rise at each stitched tuck and drape around the raised knee opening."""
    a = skirt.angle
    front = np.maximum(0, np.cos(a + 0.43))**7
    row[:, 1] += 0.104 * front * edge
    t = np.clip((0.104 - row[:, 0]) / 0.221, 0, 1)
    span = fade(0, 0.35, t) * fade(1, 0.77, t) * fade(0, -0.10, row[:, 2])
    drop = skirt.hip - row[:, 1]
    for fold in range(3):
        rise = (drop - tucks(t, fold)) / 0.014
        row[:, 2] -= 0.010 * span * np.exp(-rise**2)
    row[:, 2] -= 0.014 * front * edge


def shape(skirt, row, t):
    """Draw up the side seams and cut the petal and handkerchief hems."""
    cut, a = skirt.cut, skirt.angle
    style = cut.style
    edge = fade(0.28, 1, t)
    if style == "club":
        row[:, 1] += 0.026 * np.sin(a)**8 * edge
        row[:, 2] -= 0.008 * np.maximum(0, np.cos(a)) * edge
    elif style == "circle":
        row[:, 1] += 0.015 * np.cos(5 * a + 0.4) * edge
    elif style == "voltage":
        apron = fade(0.52, 0.80, np.cos(a - 0.12))
        row[:, 1] -= 0.028 * apron * (1 + np.sin(a)) * edge
        row[:, 2] -= 0.018 * apron * fade(0.06, 0.49, t)
    elif style in ("counter", "swing"):
        drop = skirt.hip - row[:, 1]
        front = fade(-0.02, -0.13, row[:, 2])
        ridge = fade(0.0, 0.14, drop) * fade(0.44, 0.29, drop)
        row[:, 2] -= (0.020 if style == "counter" else 0.012) * ridge * front
    elif style == "lace":
        row[:, 1] += (0.094 * np.cos(a) + 0.009 * np.cos(12 * a)) * edge
    elif style == "tulip":
        petal(skirt, row, edge)
    elif style == "slit":
        row[:, 1] += 0.057 * np.cos(a - 0.68) * edge
    elif style == "points":
        tips = np.cos(point_phase(a))**2
        row[:, 1] += edge * (0.105 - 0.244 * tips)
        overhang = np.maximum(0, abs(row[:, 0]) - 0.19)
        row[:, 0] -= 0.6 * overhang * np.sin(a) * tips * edge**2


def flounce(skirt, shell, previous, row, phase):
    """Hang the lace below its seam and turn the free edge back under the flounce."""
    angle = skirt.angle
    fold = 1 + 0.26 * np.cos(12 * angle + phase)
    for puff, drop, role in ((0.018, 0.015, CLOTH), (0.025, 0.051, LACE), (0.022, 0.049, 7)):
        lip = row.copy()
        lip[:, 0] += puff * fold * np.sin(angle)
        lip[:, 1] -= drop * fold
        lip[:, 2] -= puff * fold * np.cos(angle)
        rim = shell.add(lip)
        shell.band(previous, rim, role)
        previous = rim
    return previous

"""Fit each side seam and style the skirt below the shared waist."""

import numpy as np

from complexion import fade
from underwear.panels import CLOTH, LACE


# Half-width at the upper thigh and the hem, in metres.
FITTED = {
    "club": (0.201, 0.192),
    "zip": (0.201, 0.204),
    "denim": (0.206, 0.228),
    "sheath": (0.205, 0.197),
    "tulip": (0.239, 0.212),
}


def shape(skirt, row, t):
    """Press knife pleats, draw up the side seams and cut the petal and handkerchief hems."""
    cut, a = skirt.cut, skirt.angle
    style = cut.style
    edge = fade(0.28, 1, t)
    if style in ("kilt", "pleats"):
        phase = a * cut.folds
        wave = np.sin(phase) if style == "kilt" else -np.cos(2 * phase)
        amount = cut.ripple * fade(0.25, 0.84, t) * (0.92 * wave + 0.32 * np.sin(2 * phase))
        row[:, 0] += amount * np.sin(a)
        row[:, 2] -= amount * np.cos(a)
    if style == "club":
        row[:, 1] += 0.026 * np.sin(a)**8 * edge
        row[:, 2] -= 0.008 * np.maximum(0, np.cos(a)) * edge
    elif style == "circle":
        row[:, 1] += 0.015 * np.cos(5 * a + 0.4) * edge
    elif style == "lace":
        row[:, 1] += (0.094 * np.cos(a) + 0.009 * np.cos(12 * a)) * edge
    elif style == "cargo":
        room = 0.019 * fade(0.13, 0.43, t) * fade(0.89, 0.62, t)
        row[:, 2] -= room * np.maximum(0, np.cos(a))
    elif style == "tulip":
        row[:, 1] += 0.104 * np.maximum(0, np.cos(a + 0.43))**7 * edge
    elif style == "slit":
        row[:, 1] += 0.057 * np.cos(a - 0.68) * edge
    elif style == "evening":
        below = skirt.model.joints["calf_r"][1] - row[:, 1]
        room = 0.031 * fade(-0.02, 0.100, below) * fade(0.275, 0.148, below)
        row[:, 0] += room * np.sin(a)**5
    elif style == "points":
        row[:, 1] += edge * (0.105 - 0.244 * abs(np.cos(a * 2 + 0.42))**2)


def ease(skirt, row):
    """Keep a rounded section over each thigh, easing into the side seams below the palms."""
    x, _, z = row[:, :3].T
    drop = skirt.hip - row[:, 1].mean()
    style = skirt.cut.style
    if style in FITTED:
        hip, hem = FITTED[style]
        width = hip + (hem - hip) * fade(0.154, skirt.length - 0.052, drop)
        x *= 1 + (width / abs(x).max() - 1) * fade(0.055, 0.186, drop)
    span = 0.219 if skirt.model.gender == "male" else 0.205
    if skirt.model.gender == "female":
        lift = fade(0.050, 0.114, drop) * fade(0.224, 0.154, drop)
        z -= 0.007 * lift * fade(-0.070, -0.146, z)
    knee = fade(0.310, 0.468, drop)
    room = span + 0.019 * knee - 4.4 * (z + 0.057 - 0.032 * knee)**2 - abs(x)
    thigh = fade(0.061, 0.176, drop) * fade(0.675, 0.493, drop)
    x += 0.85 * np.maximum(0, room) * np.sign(x) * fade(0.100, 0.157, abs(x)) * thigh


def flounce(skirt, shell, previous, row, phase):
    """Roll a gathered flounce out, over a lace edge and back up to its inset seam."""
    angle = skirt.angle
    fold = 1 + 0.26 * np.cos(12 * angle + phase)
    for puff, drop, role in ((0.031, 0.010, CLOTH), (0.047, 0.040, LACE), (0.044, 0.038, 7)):
        lip = row.copy()
        lip[:, 0] += puff * fold * np.sin(angle)
        lip[:, 1] -= drop * fold
        lip[:, 2] -= puff * fold * np.cos(angle)
        rim = shell.add(lip)
        shell.band(previous, rim, role)
        previous = rim
    return previous

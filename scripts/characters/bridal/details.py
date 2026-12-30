"""Bridal appliqués fitted after the skirt and its bodice have been joined."""

import numpy as np

from dresses.applique import Surface
from dresses.couture import lacing
from dresses.details import line

from . import couture, fans
from .trims import bow, flower


def corset(front, back, shoulder, waist):
    """Curve the stays into a low V and cross the back ribbon between two rails."""
    for sign in (-1, 1):
        for start, stop, drop in ((0.057, 0.032, 0.074), (0.108, 0.083, 0.090)):
            path = line([sign * start, shoulder - drop], [sign * stop, waist - 0.043 + stop * 0.4], 20)
            path[:, 0] += sign * 0.009 * np.sin(np.linspace(0, 2 * np.pi, len(path)))
            front.tape(path, 0.006, 2, 0.005)
        front.tape(line([sign * 0.118, waist + 0.021], [0, waist - 0.052]), 0.014, 1, 0.008)
    lacing(back, shoulder - 0.176, waist - 0.025, 0.043, 6)
    front.button(0, waist - 0.052, 0.012, 0.013)


def swan(front, back, shoulder, waist):
    """Overlap two curved shoulder panels above a row of covered back buttons."""
    for side in (-1, 1):
        t = np.linspace(0, 1, 17)
        x = side * (0.004 + t * 0.138)
        seam = np.column_stack((x, shoulder - 0.129 + 0.129 * t**0.72))
        edge = np.column_stack((x, shoulder - 0.088 + 0.107 * t**0.70))
        front.patch(seam, edge, 3, 0.006, 2)
        front.tape(seam, 0.004, 2, 0.009)
    front.button(0, shoulder - 0.131, 0.013, 0.013)
    for y in np.linspace(shoulder - 0.009, waist + 0.011, 11):
        back.button(0, y, 0.006)


def sweep(front, shoulder, waist, style):
    """Gather the silk diagonally from the opposite side into a floral clasp."""
    start = [0.104, waist + 0.024] if style == "flame" else [-0.099, shoulder - 0.056]
    for i in range(4):
        end = [-0.114, waist + 0.115 - 0.052 * i] if style == "flame" else [0.109, waist + 0.134 - i * 0.058]
        path = line(start, end, 19)
        path[:, 1] -= (0.019 + 0.005 * i) * np.sin(np.linspace(0, np.pi, len(path)))
        front.tape(path, 0.014 if i == 1 else 0.008, 1 if i == 1 else 2, 0.005 + i * 0.001)
    flower(front, *start, 0.033)


def pearl(front, back, shoulder, waist):
    """Curve the waist in two beaded arcs, each suspended from a narrow side stay."""
    for side in (-1, 1):
        edge = line([side * 0.107, shoulder - 0.083], [side * 0.081, waist + 0.023], 16)
        front.tape(edge, 0.012, 1)
    for drop in (0.022, 0.068):
        x = np.linspace(-0.114, 0.114, 19)
        y = waist + 0.043 - (0.043 + drop) * (1 - (x / 0.114)**2)
        front.tape(np.column_stack((x, y)), 0.007, 2)
        for u, v in zip(x[1::2], y[1::2]):
            front.button(u, v, 0.009, 0.009)
    bow(back, 0, waist, 0.133, 0.225)


def decorate(shell, model, cut):
    """Pin the trim of a gown to its bodice. Return a sculpted collar that cannot fit under a jacket."""
    front, back = Surface(shell), Surface(shell, back=True)
    shoulder, waist = model.joints["upperarm_r"][1], model.joints["spine_02"][1]
    style = cut.style
    if style == "dawn":
        bow(back, 0, shoulder - 0.184, 0.059, 0.142)
    elif style == "registry":
        for i in range(3):
            front.button(0.080, waist + 0.088 - i * 0.036, 0.008)
        front.tape(line([0.065, waist - 0.009], [0.065, waist - 0.049], 4), 0.010, 4)
    elif style == "swan":
        swan(front, back, shoulder, waist)
    elif style in ("pleats", "flame"):
        sweep(front, shoulder, waist, style)
        if style == "flame":
            flower(back, 0, waist + 0.013, 0.029)
    elif style == "siren":
        corset(front, back, shoulder, waist)
    elif style == "garden":
        for x in (-0.098, -0.051, 0, 0.051, 0.098):
            flower(front, x, waist - 0.053 + 0.44 * abs(x), 0.039 - 0.135 * abs(x))
        bow(back, 0, waist - 0.024, 0.109, 0.15)
    elif style == "pearl":
        pearl(front, back, shoulder, waist)
    elif style == "cloud":
        lacing(front, shoulder - 0.096, waist, 0.055, 6)
        bow(back, 0, waist, 0.167, 0.26)
    elif style == "plume":
        for side in (-1, 1):
            front.tape(line([0, waist - 0.057], [side * 0.115, shoulder - 0.014], 22), 0.014, 1)
        flower(front, 0, waist - 0.052, 0.034)
    elif style == "confetti":
        bow(front, 0, waist - 0.021, 0.092, 0.115)
        for y in np.linspace(shoulder - 0.114, waist + 0.021, 5):
            back.button(0, y, 0.008)
    elif style == "midnight":
        for i in range(3):
            path = line([0.08, waist - 0.042], [-0.114, waist + 0.103 - i * 0.056], 17)
            front.tape(path, 0.009, (2, 1, 2)[i], 0.007)
        flower(front, 0.085, waist - 0.042, 0.039)
        lacing(back, shoulder - 0.165, waist + 0.007, 0.034, 4)
    elif style == "shards":
        for x in (-0.111, -0.052, 0.052, 0.111):
            front.tape(line([0, waist - 0.043], [x, shoulder - 0.083], 19), 0.011, 2)
        front.button(0, waist - 0.044, 0.019)
    elif style == "storm":
        for offset in (0, 0.069, 0.138):
            path = line([0.114, shoulder - 0.008 - offset], [-0.108, waist + 0.078 - offset], 20)
            path[:, 1] -= 0.04 * np.sin(np.linspace(0, np.pi, len(path)))
            front.tape(path, 0.028, 1, 0.005)
    elif style == "lily":
        for x, y, r in ((-0.085, 0.119, 0.035), (0.081, 0.140, 0.032), (0, 0.106, 0.054)):
            flower(front, x, shoulder - y, r)
        for sign in (-1, 1):
            front.tape(line([sign * 0.083, shoulder - 0.118], [0, waist], 17), 0.012, 2)
    elif style == "eclipse":
        for side in (-1, 1):
            t = np.linspace(0, 1, 22)
            seam = np.column_stack((side * (0.012 + 0.124 * t), shoulder - 0.218 + 0.220 * t**2))
            front.patch(seam, seam + [0, 0.041], 1, 0.007)
            front.tape(seam, 0.012, 4, 0.009)
        front.button(0, shoulder - 0.198, 0.025, 0.012)
    elif style == "ruff":
        couture.placket(front, back, shoulder, waist)
    elif style == "blossom":
        couture.blossom(front, back, shoulder, waist)
    elif style == "weave":
        couture.weave(front, back, shoulder, waist)
    elif style == "wings":
        for sign in (-1, 1):
            for i in range(3):
                path = line([0, waist + 0.091 - i * 0.054], [sign * 0.112, shoulder - 0.061 - i * 0.056], 17)
                front.tape(path, 0.022, 1 if i == 1 else 2, 0.007)
        flower(front, 0, waist + 0.042, 0.033)
    return collar(front, back, shoulder, waist, style)


def collar(front, back, shoulder, waist, style):
    """Raise the sculpted piece of a gown as a separate part."""
    start = len(back.shell.faces)
    if style in fans.COLLARS:
        fans.COLLARS[style](back, shoulder, waist)
    elif style == "ruff":
        couture.ruff(front, shoulder)
    else:
        return None
    return back.shell.detach(start)

"""Project each design onto its own finished cloth so seams retain the local rig weights."""

import numpy as np

from bottoms.applique import panel
from bottoms.sport import cord, openings
from bottoms.street import denim
from dresses.details import bow, pocket
from dresses.sweep import hem_at
from underwear.panels import BAND, STITCH

from . import night


def jeans(shell, waist):
    """Add a curved fly, deep front openings and two pointed, double-stitched back pockets."""
    hip = waist.hip
    with panel(shell, waist.pattern) as front:
        openings(front, hip, STITCH, 0.007)
        t = np.linspace(0, 1, 13)
        y = hip - 0.021 - 0.110 * t
        for width in (0, 0.026):
            front.tape(np.column_stack((width * (1 - t**5), y)), 0.0045, STITCH)
        front.button(0, hip - 0.024, 0.009, 0.008)
    with panel(shell, waist.pattern, 180) as back:
        for side in (-1, 1):
            denim(back, side, hip, False)
            back.tape(np.linspace([0, hip - 0.054], [0.130 * side, hip - 0.022], 10), 0.005)


def cargo(shell, waist):
    """Mount the flap pockets clear of the fingertips on opposite sides."""
    for side in (-1, 1):
        with panel(shell, waist.pattern, 48 * side) as view:
            at = np.array([0.030 * side, waist.hip - 0.251])
            view.pocket(at, 0.139, 0.134, 0.015)
            view.tape(np.linspace(at + [0, 0.032], at - [0, 0.047], 7), 0.019, BAND, 0.020)
            seam = np.linspace(at + [-0.078 * side, 0.146], at + [-0.09 * side, -0.137], 18)
            view.tape(seam, 0.008)


def overlap(front, start, end, bend):
    """Roll a diagonal panel back onto itself and bind its curved free edge."""
    t = np.linspace(0, 1, 22)
    edge = np.linspace(start, end, len(t))
    edge[:, 0] += bend * np.sin(t * np.pi)
    depth = 0.003 + 0.009 * np.sin(t * np.pi)
    inside = edge.copy()
    inside[:, 0] -= np.sign(bend) * (0.011 + 0.041 * np.sin(t * np.pi))
    front.patch(edge, inside, 0, depth, 5)
    front.tape(edge, 0.011, BAND, depth + 0.002)


def pleats(front, knot, start):
    """Gather three curved tucks into one pin."""
    for i in range(3):
        t = np.linspace(0, 1, 20)
        line = np.linspace(start + [0, -0.043 * i], knot, len(t))
        line[:, 1] -= 0.034 * np.sin(np.pi * t)
        front.tape(line, 0.011 - 0.002 * i, BAND, 0.005)
    front.button(*knot, 0.013, 0.012)


def tulip(front, hip, hem):
    """Gather a single petal at one hip and roll it away from the raised hem."""
    at = np.array([0.104, hip - 0.058])
    overlap(front, at, [-0.090, hem_at(hem, -0.090) + 0.011], 0.085)
    for i in range(3):
        fold = np.linspace([-0.117, hip - 0.022 - 0.044 * i], at, 17)
        fold[:, 1] -= (0.027 + 0.009 * i) * np.sin(np.linspace(0, np.pi, len(fold)))
        front.tape(fold, 0.010, STITCH, 0.006)
    front.button(*at, 0.014, 0.012)


def buttons(front, hip, tip):
    """Bind the stepped opening between two square pockets."""
    for side in (-1, 1):
        pocket(front, 0.100 * side, hip - 0.069, 0.080)
    front.tape(np.linspace([0, hip - 0.018], [0, tip], 27), 0.036, BAND, 0.006)
    for y in np.linspace(hip - 0.038, tip + 0.020, 7):
        front.button(0, y, 0.0115, 0.013)


def decorate(shell, waist, cut):
    """Use one unadorned projection surface for all the angled views of a skirt."""
    style, hip = cut.style, waist.hip
    hem = shell.rows[-1]
    shell.rows = [np.vstack(shell.rows)]
    shell.faces = [np.vstack(shell.faces)]
    shell.trim = [np.vstack(shell.trim)]
    if style == "denim":
        return jeans(shell, waist)
    if style == "cargo":
        return cargo(shell, waist)
    with panel(shell, waist.pattern) as front:
        if style == "club":
            night.club(front, hip)
        elif style == "kilt":
            night.kilt(front, hip)
        elif style == "zip":
            night.zip_mini(front, hip, hem_at(hem, -0.032))
        elif style == "wrap":
            knot = [0.087, hip - 0.048]
            overlap(front, knot, [-0.112, hem_at(hem, -0.112) + 0.012], 0.048)
            bow(front, *knot, 0.84)
        elif style == "circle":
            bow(front, -0.066, hip - 0.051)
        elif style == "lace":
            night.corset(front, hip)
        elif style == "sheath":
            for side in (-1, 1):
                front.tape(np.linspace([0.108 * side, hip - 0.016], [0.081 * side, hip - 0.210], 14), 0.004)
        elif style == "tennis":
            for side in (-1, 1):
                front.tape(np.linspace([0, hip - 0.081], [0.137 * side, hip - 0.036], 11), 0.012, BAND)
        elif style == "tulip":
            tulip(front, hip, hem)
        elif style == "buttons":
            buttons(front, hip, hem[:, 1].max())
        elif style == "fan":
            pleats(front, [-0.096, hip - 0.176], np.array([0.118, hip - 0.028]))
        elif style == "slit":
            pleats(front, [0.105, hip - 0.200], np.array([-0.128, hip - 0.026]))
        elif style == "tiered":
            cord(front, hip - 0.032, 0.159)
    if style in ("evening", "pleats"):
        with panel(shell, waist.pattern, 180) as back:
            if style == "evening":
                for y in np.linspace(hip - 0.019, hip - 0.222, 11):
                    back.button(0, y, 0.005)
            else:
                bow(back, 0, hip - 0.035, 0.94)

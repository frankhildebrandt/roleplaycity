"""Cropped dance jackets, an eyelet vest and one relaxed club blouson."""

import numpy as np

from underwear.panels import BAND, BUTTON, STITCH

from ..facings import fold
from .trim import ring


def dock(front, back):
    """Lace each side separately and suspend a mooring ring from two low-slung lines."""
    eyelets = [(82, 122), (75, 120), (69, 117), (65, 116), (63, 117)]
    for side in (-1, 1):
        x = side * 111
        front.tape([(side * 92, 0), (x, 84)], 24)
        ring(front, x, 96, 15, 7, 12)
        front.tape([(x, 113), (side * 90, 163)], 17, STITCH)
        for i, (a, b) in enumerate(eyelets):
            y = 179 + i * 36
            for col in (a, b):
                front.stud(side * col, y, 6, 14)
            if i:
                left, right = eyelets[i - 1]
                front.tape([(side * left, y - 36), (side * b, y)], 8, BAND, 9)
                front.tape([(side * right, y - 36), (side * a, y)], 8, STITCH, 12)
        t = np.linspace(0, 1, 10)
        x = side * (114 - 83 * t)
        for start, depth in ((28, 102), (98, 63)):
            path = np.column_stack((x, start + depth * np.sin(t * np.pi / 2)))
            back.tape(path, 15, BAND)
            back.stud(side * 113, start + 3, 8, 12)
        back.tape([(side * 118, 175), (side * 88, 247), (side * 77, 322)], 6, STITCH)
    ring(back, 0, 147, 36, 11)
    back.tape([(0, 188), (0, 247)], 22)
    back.stud(0, 235, 8, 13)


def rotunda(front, back):
    """Roll two curved lapels and pleat eight blades around a polished hub."""
    for side in (-1, 1):
        edge = fold(front, side, [(-52, 94, 105), (-14, 81, 123), (23, 85, 140),
                                  (64, 91, 147), (100, 96, 143), (143, 95, 131),
                                  (180, 93, 112), (217, 91, 96)])
        front.tape(edge, 5, BUTTON, 13)
        front.tape([(side * 95, 247), (side * 129, 239)], 18)
        ring(front, side * 99, 247, 13)
    t = np.linspace(0, 1, 7)
    radius = 27 + t * 80
    spread = 0.06 + 0.23 * np.sin(t * np.pi)

    def fan(a):
        return np.column_stack((radius * np.cos(a), 128 + radius * np.sin(a)))

    for phase in np.arange(8) * np.pi / 4:
        angle = phase + 1.15 * t
        back.patch(fan(angle - spread), fan(angle + spread), BAND, 9, 3)
        back.tape(fan(angle + spread), 4, BUTTON, 13)
    ring(back, 0, 128, 22, 9)
    back.stud(0, 128, 10)


def bass(front, back):
    """Break the broad sound trace into two shorter pulses on the front panels."""
    for side in (-1, 1):
        front.tape([(side * 89, 113), (side * 111, 113), (side * 124, 69),
                    (side * 138, 139), (side * 149, 113), (side * 165, 113)], 9)
        front.tape([(side * 145, 251), (side * 97, 349)], 31, STITCH)
        front.stud(side * 139, 263, 8, 12)
    for x, y in ((86, 28), (91, 123), (87, 206), (83, 301), (80, 396)):
        front.stud(x, y, 8)
    line = [(-147, 161), (-94, 161), (-68, 105), (-37, 221), (-3, 54),
            (30, 267), (67, 123), (82, 161), (147, 161)]
    back.tape(line, 22, BAND)
    back.tape(line, 5, BUTTON, 11)
    for y in (72, 299):
        back.tape([(-134, y), (-96, y)], 8, STITCH)
        back.tape([(96, y), (134, y)], 8, STITCH)


def crescent(front, back):
    """Suspend a crescent and three falling beads above a swept bolero hem."""
    angle = np.linspace(-1.68, -5.64, 19)
    radial = np.column_stack((np.cos(angle), np.sin(angle)))
    width = 4 + 19 * np.sin(np.linspace(0, np.pi, len(angle)))
    middle = [2, 103] + 81 * radial
    half = width[:, None] * radial
    back.patch(middle - half, middle + half, BAND, 9, 4)
    for x, y, radius in ((31, 72, 11), (60, 106, 8), (82, 136, 5)):
        back.stud(x, y, radius)
    for side in (-1, 1):
        line = [(side * 96, -8), (side * 138, 22), (side * 149, 61),
                (side * 137, 108), (side * 114, 152)]
        front.tape(line, 21, BAND)
        for x, y in line[1:]:
            front.stud(x, y, 6, 12)

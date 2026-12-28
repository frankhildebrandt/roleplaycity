"""Functional-looking trims, busks, draped folds and belts on the club dresses."""

import numpy as np

from dresses.bindings import shifted
from dresses.couture import lacing
from dresses.sweep import hem_at
from tops.hardware import eyelet
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .hardware import buckle, link, stud


def zipper(front, shoulder, hem):
    """Set a toothed zip into a wide facing down to the turned lower edge."""
    top, end = shoulder - 0.083, hem_at(hem, 0) + 0.017
    front.tape(np.linspace([0, top], [0, end], 42), 0.026, STITCH, 0.004)
    y = np.linspace(top, end, 76)
    front.tape(np.column_stack(((-1.0)**np.arange(len(y)) * 0.003, y)), 0.008, BUTTON, 0.008)
    front.button(0, top - 0.008, 0.010, 0.012)
    eyelet(front, 0, top - 0.030, 0.013, 0.014)


def orbit(front, support, shoulder, waist, width):
    """Lock a metal ring between both lips of the waist window, above the hip tapes."""
    x, y = -0.42 * width, shoulder - 0.221
    centre = support.pin([[x, y]], 0.016)[0]
    link(front.shell, centre, [0.036, 0.006, -0.017], [0, 0.049, 0.003], 0.005, 22)
    for level in (y - 0.049, y + 0.049):
        support.button(x, level, 0.008, 0.018)
    for i in range(2):
        t = np.linspace(0, 1, 21)
        path = np.column_stack((-0.114 + 0.232 * t, waist + 0.005 - (0.117 + 0.043 * i) * t**1.5))
        front.tape(path, 0.012 - 0.006 * i, BAND if not i else BUTTON)


def corset(front, back, shoulder, waist):
    """Taper six raised stays into the basque, with a front busk and a laced back."""
    lacing(back, shoulder - 0.143, waist - 0.017, 0.042, 6)
    for side in (-1, 1):
        for i, width in enumerate((0.031, 0.071, 0.101)):
            t = np.linspace(0, 1, 19)
            x = side * width * (1 + 0.13 * np.sin(2 * np.pi * t) - 0.21 * t)
            y = np.linspace(shoulder - 0.112, waist - 0.064 + i * 0.023, len(x))
            front.tape(np.column_stack((x, y)), 0.008, BAND, 0.005)
        front.tape(np.linspace([side * 0.107, waist + 0.002], [0, waist - 0.081], 13), 0.015, BAND)
    front.tape(np.linspace([0, shoulder - 0.120], [0, waist - 0.076], 21), 0.018, STITCH, 0.006)
    for y in np.linspace(shoulder - 0.133, waist - 0.056, 6):
        front.button(0, y, 0.006, 0.010)


def cowl(front, shoulder):
    """Roll three graduated folds into the centre of a low, curved neckline."""
    t = np.linspace(-1, 1, 31)
    rows = []
    for depth, lift in ((0, 0), (6, 14), (22, 27), (32, 7), (44, 18), (60, 23), (69, 5),
                        (89, 15), (103, 16), (117, 0)):
        drape = 1 - t**2
        x = 0.121 * t
        y = shoulder - 0.075 - 0.071 * drape - depth * (0.00041 + 0.00061 * drape)
        rows.append(front.pin(np.column_stack((x, y)), 0.004 + drape * lift / 1000))
    inside = front.raise_by((rows[0] + rows[-1]) / 2, -0.015)
    front.shell.facing(rows, [BAND, CLOTH, STITCH, CLOTH, CLOTH, STITCH, CLOTH, CLOTH, CLOTH], inside, False)


def tails(front, back, support, shoulder, waist):
    """Fold two pointed lapels below a tied butterfly collar and a twin button stand."""
    for sign in (-1, 1):
        inner = np.linspace([sign * 0.084, shoulder - 0.002], [sign * 0.014, shoulder - 0.193], 18)
        outer = np.linspace([sign * 0.126, shoulder - 0.023], [sign * 0.019, shoulder - 0.193], 18)
        outer[:, 0] += sign * np.interp(np.arange(18), [0, 3, 5, 6, 17], [0, 0, -0.016, 0.012, 0])
        front.patch(inner, outer, BAND, 0.007, 4)
        reach = np.linspace(0.005, 0.053, 6)
        base = np.column_stack((sign * reach, shoulder - 0.019 + 0.05 * reach))
        curve = np.column_stack((np.zeros_like(reach), 0.006 + 0.32 * reach))
        tie = np.linspace([0.025 * sign, shoulder - 0.020], [0.086 * sign, shoulder - 0.008], 8)
        support.tape(tie, 0.012, STITCH, 0.008)
        support.patch(base - curve, base + curve, STITCH, 0.013)
        for y in np.linspace(shoulder - 0.204, waist + 0.018, 3):
            front.button(0.037 * sign, y)
        back.button(0.041 * sign, waist - 0.029, 0.009)
        support.button(0.008 * sign, shoulder - 0.019, 0.007, 0.020)


def strap(shell, skirt, side):
    """Sample a diagonal belt around the full skirt, interpolating all rig channels."""
    angle = skirt.angle
    outward = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    fabric = np.array([skirt.ring(d) for d in np.arange(0, 0.226, 0.025)])
    column = np.arange(len(angle))
    rows = []
    for offset in (-0.019, 0.019):
        x = fabric[4, :, 0]
        for _ in range(2):
            position = (0.100 + offset - side * (0.020 + 0.36 * x)) / 0.025
            i = position.astype(int)
            a, b = fabric[i, column], fabric[i + 1, column]
            row = a + (b - a) * (position - i)[:, None]
            x = row[:, 0]
        rows.append(shifted(row, (0.008 + side * 0.003) * outward))
    inside = shifted((rows[0] + rows[1]) / 2, -0.013 * outward)
    shell.facing(rows, [STITCH], inside)


def belts(front, skirt, shoulder, width, waist):
    """Cross two wide belts with offset buckles and set pointed rivets along both straps."""
    for side in (-1, 1):
        for y in np.linspace(shoulder - 0.090, shoulder + 0.006, 5):
            stud(front, side * 0.65 * width, y, 0.006)
        strap(front.shell, skirt, side)
        for u in (-0.127, -0.100, -0.021, 0.006, 0.032, 0.112, 0.133):
            stud(front, u, waist - 0.100 + side * (0.020 + 0.36 * u), 0.006, 0.016)
        buckle(front, 0.066 * side, waist - 0.076 + 0.020 * side, 0.36 * side)


def gathered(front, waist):
    """Gather the hip into a jewelled clasp on the same side as the walking slit."""
    for i in range(4):
        t = np.linspace(0, 1, 24)
        x = 0.108 - 0.228 * t
        y = waist - 0.122 + t * (0.117 - 0.041 * i) - 0.063 * np.sin(np.pi * t)
        front.tape(np.column_stack((x, y)), 0.013, BAND if i == 0 else CLOTH, 0.005 + i * 0.002)
    eyelet(front, 0.108, waist - 0.122, 0.025, 0.017)
    stud(front, 0.108, waist - 0.122, 0.014, 0.016)

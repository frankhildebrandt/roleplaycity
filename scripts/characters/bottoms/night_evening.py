"""Fanned side pleats, a dinner suit sash and overlapping flounces around each calf."""

import numpy as np

from complexion import fade
from dresses.shell import strip
from underwear.panels import BAND, CLOTH, STITCH

from . import tailoring
from .applique import panel
from .drapery import lined
from .hardware import Mount
from .night_trim import soften


def fans(shell, pattern, cut):
    """Expand a narrow hip tab into two pleated side panels that swing wide at the ankle."""
    with panel(shell, pattern) as front:
        t = np.linspace(0, 1, 21)
        clasp = [0.102, pattern.hip + 0.011]
        for j in (0, 1):
            x = -0.138 + 0.240 * t
            y = clasp[1] + (0.035 - 0.040 * j) * (1 - t) - (0.043 + 0.022 * j) * np.sin(np.pi * t)
            front.tape(np.column_stack((x, y)), 0.024, STITCH if j else BAND, 0.012)
        Mount(front, clasp, 0.021).ring((1, 1), 27, 16, 5)
    u = np.linspace(-1, 1, 31)
    for side in (-1, 1):
        with panel(shell, pattern, side * 67) as view:
            rows = []
            for t in (*np.linspace(0, 0.91, 13), 0.956, 0.974, 1):
                d = 72 + 791 * t - 57 * u**2 * t
                across = (12 + 87 * t**1.3) * u
                row = view.pin(view.leg(side, d, across).T, 0.010)
                row[:, 2] -= t**1.6 * (0.039 + 0.027 * np.cos(5 * np.pi * u))
                rows.append(row)
            rows = np.stack(rows)
            soften(rows[:, :, 2], 3)
            channels = np.where(np.arange(30) % 6 < 3, BAND, CLOTH)
            if side < 0:
                channels = channels[::-1]
            lined(view.shell, rows, [channels] * 13 + [STITCH, BAND])
            view.button(*view.leg(side, 72), 0.012, 0.014)


def tuxedo(shell, pattern, cut):
    """Wrap three overlapping folds into the side fastening of a high cummerbund."""
    with panel(shell, pattern) as front:
        t = np.linspace(-1, 1, 25)
        for i in range(3):
            y = pattern.hip + (0.069 - 0.021 * i) - 0.025 * (1 - t**2)
            line = np.column_stack((0.139 * t, y))
            front.tape(line, 0.023, BAND, 0.007 + 0.003 * i)
        for side in (-1, 1):
            front.tape(front.leg(side, 87 + t * 70, side * (21 - 20 * t)).T, 0.008, STITCH)
    with panel(shell, pattern, 180) as back:
        tailoring.welts(back, cut.style)
    for side in (-1, 1):
        with panel(shell, pattern, side * 72) as view:
            if side > 0:
                at = view.leg(1, -48)
                view.pad(at, 0.065, 0.043, 0.009, BAND)
                for dx in (-0.017, 0.017):
                    view.button(*(at + [dx, 0]), 0.008, 0.012)
            for d in (742, 777, 812):
                view.button(*view.leg(side, d), 0.005)


def ring(shell, pattern, side, depth, angles):
    """Interpolate all morphs and weights along the actual leg section, wrapping at the back."""
    rows = shell.rows[0]
    y = pattern.hip - depth * pattern.scale
    a = shell.faces[0]
    b = np.roll(a, -1, axis=1)
    cross = (rows[a, 1] <= y) & (rows[b, 1] > y) & (rows[a, 0] * side > 0)
    low, high = rows[a[cross]], rows[b[cross]]
    row = low + (high - low) * ((y - low[:, 1]) / (high[:, 1] - low[:, 1]))[:, None]
    cx, cz = pattern.axis(depth)
    arc = np.arctan2(row[:, 0] - side * cx, cz - row[:, 2])
    return np.column_stack([np.interp(angles, arc, values, period=2 * np.pi) for values in row.T])


def tier(shell, rows, radial):
    """Keep both plies on the same quad diagonal so no fold cuts through the front."""
    outer, lining = [], []
    for row in rows:
        outer.append(shell.add(row))
        inside = row.copy()
        inside[:, [0, 2]] -= 0.002 * radial
        lining.append(shell.add(inside))
    for i, trim in enumerate((CLOTH, CLOTH, CLOTH, CLOTH, STITCH, BAND)):
        shell.band(outer[i], outer[i + 1], trim)
        shell.panel(strip(lining[i], lining[i + 1])[:, ::-1], 6)
    shell.band(lining[0], outer[0], BAND)
    shell.band(outer[-1], lining[-1], STITCH)
    shell.flounces.append((np.stack(outer), np.stack(lining)))


def flounces(shell, pattern, cut):
    """Gather three overlapping flounces, letting the loose edges fall vertically."""
    with panel(shell, pattern, fitted=True) as front:
        for i in (-1, 1):
            edge = np.linspace([0.120 * i, pattern.hip + 0.053], [0.013 * i, pattern.hip - 0.034], 21)
            front.tape(edge, 0.024, BAND, 0.003)
        Mount(front, [0, pattern.hip - 0.046], 0.012).ring((0, 1), 26, 19, 4)
    angles = np.linspace(-np.pi, np.pi, 48, endpoint=False)
    radial = np.column_stack((np.sin(angles), -np.cos(angles)))
    for side in (-1, 1):
        spread = radial.copy()
        spread[:, 0] *= 0.20 + 0.80 * fade(-0.80, 0.15, side * radial[:, 0])
        for i, (start, end) in enumerate(((491, 632), (599, 751), (712, 873))):
            allowance = (0.034 + i * 0.005) * min(1, 76 / cut.ease[-1])
            phase = 7 * angles + 0.6 * np.sin(3 * angles + i) + 1.15 * i + 0.35 * side
            rows = []
            for t in (0, 0.20, 0.46, 0.73, 0.91, 0.96, 1):
                row = ring(shell, pattern, side, start + t * (end - start), angles)
                wave = 0.85 * np.cos(phase - 0.65 * side * t) + 0.15 * np.sin(4 * angles - i)
                lift = 0.003 + fade(0.18, 0.98, t) * (allowance + 0.019 * wave)
                row[:, [0, 2]] += lift[:, None] * spread
                row[:, 1] += t * (0.010 * wave - 0.004 * np.cos(3 * angles + 0.35 * i))
                rows.append(row)
            tier(shell, rows, radial)

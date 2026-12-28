"""Drape raised fabric, torn bands and metal chains over the weighted tailoring block."""

from types import SimpleNamespace

import numpy as np

from dresses.applique import Surface
from dresses.bindings import shifted
from dresses.details import line
from dresses.shell import unit
from underwear.panels import BAND, BUTTON, CLOTH, STITCH


def support(shell, piece, back=False):
    """Interpolate the same joint weights across open areas at the back, shoulder or waist."""
    guide = SimpleNamespace(rows=[shell.rows[0]], faces=[piece.faces])
    surface = Surface(guide, back)
    surface.shell = shell
    return surface


def chain(surface, path):
    """Alternate the tilt of solid elliptical links along the curve between the clasps."""
    pins = surface.pin(path, 0.006)
    angle = np.linspace(0, 2 * np.pi, 8, endpoint=False)[:, None]
    for i, (a, b) in enumerate(zip(pins, pins[1:])):
        centre = np.tile((a + b) / 2, (len(angle), 1))
        along = b[:3] - a[:3]
        across = unit(np.cross([0, 0, 1], along))
        across = 0.76 * across + (-1)**i * 0.65 * unit(np.cross(along, across))
        up = unit(np.cross(along, across))
        link = 0.63 * np.cos(angle) * along + 0.0048 * np.sin(angle) * across
        outward = np.cos(angle) * unit(along) + np.sin(angle) * across
        rows = [surface.shell.add(shifted(centre, link + 0.0016 * offset))
                for offset in (outward, up, -outward, -up)]
        for start, end in zip(rows, rows[1:] + rows[:1]):
            surface.shell.band(start, end, BUTTON)


def chains(shell, piece, y, scale):
    """Let two necklaces hang between the rear shoulder straps and meet at the same two studs."""
    back = support(shell, piece, back=True)
    width = 0.117 * scale
    for count, sag in ((15, 0.079), (21, 0.161)):
        t = np.linspace(-1, 1, count + 1)
        path = np.column_stack((width * t, y - 0.010 - sag * (1 - t**2)))
        chain(back, path)
    for side in (-1, 1):
        back.button(side * width, y - 0.010, 0.009, 0.009)


def shoulder(shell, piece, pivot, x, swing, width, lift):
    """Project a strap around the shoulder from front to back without a break at the top."""
    rows = []
    for angle in np.linspace(0, np.pi, 19):
        c, s = np.cos(angle), np.sin(angle)
        rotation = np.array([[c, -s], [s, c]])
        local = shell.rows[0].copy()
        local[:, 1:3] = (local[:, 1:3] - pivot) @ rotation
        surface = Surface(SimpleNamespace(rows=[local], faces=[piece.faces]))
        centre = x + s * swing
        row = surface.pin([[centre - width, 0], [centre + width, 0]], lift(s))
        row[:, 1:3] = row[:, 1:3] @ rotation.T + pivot
        inner = shifted(row.mean(axis=0, keepdims=True), [0, -0.005 * s, 0.005 * c])
        rows.append(np.vstack((row, inner)))
    left, right, lining = np.array(rows).transpose(1, 0, 2)
    shell.facing([left, right], [BAND], lining, closed=False)


def fold(front, high, low, lift, trim=BAND):
    """Roll the lower lip over a recessed lining, projecting each row onto the bust."""
    rows = [front.pin(high, 0.002), front.pin(0.28 * high + 0.72 * low, lift),
            front.pin(low, lift - 0.004)]
    lining = front.pin(0.5 * (high + low), -0.003)
    front.shell.facing(rows, [CLOTH, trim], lining, closed=False)


def cowl(front, y, scale):
    """Widen the three soft folds toward the middle of the low neckline."""
    t = np.linspace(-1, 1, 23)
    for i in range(3):
        edge = np.column_stack((0.115 * scale * t, y - 0.012 - 0.013 * i - (0.109 + 0.026 * i) * (1 - t*t)))
        lower = edge.copy()
        lower[:, 1] -= 0.010 + (0.023 + i * 0.006) * (1 - t*t)
        fold(front, edge, lower, 0.021 + i * 0.005, BAND if i == 2 else CLOTH)


def cape(front, y, scale):
    """Gather a fluted half-cape into a clasp above the wide sleeve."""
    t = np.linspace(0, 1, 21)
    for i in range(3):
        edge = line([0.110 * scale, y - 0.027 - 0.003 * i],
                    [-0.121 * scale, y - 0.135 - 0.037 * i], len(t))
        edge[:, 1] -= (0.037 + 0.026 * i) * np.sin(np.pi * t)
        fold(front, edge, edge - np.column_stack((0.002 * t, 0.009 + 0.028 * t)), 0.014 + i * 0.005)
    front.button(0.107 * scale, y - 0.032, 0.016, 0.021)


def knot(shell, piece, y):
    """Gather the short blouse into a folded knot with two flyaway ends over the midriff."""
    guide = support(shell, piece)
    t = np.linspace(0, 1, 13)
    for side in (-1, 1):
        path = line([side * 0.113, y - 0.206], [0.026, y - 0.221], 12)
        path[:, 1] -= 0.012 * np.sin(np.linspace(0, np.pi, len(path)))
        guide.tape(path, 0.020, BAND, 0.008)
        edge = np.column_stack((0.026 + side * (0.043 * t + 0.009 * np.sin(6 * t)),
                                y - 0.222 - (0.113 - 0.022 * side) * t))
        width = np.column_stack((side * (0.014 + 0.026 * np.sin(np.pi * t)), 0.027 * t))
        guide.patch(edge, edge + width, CLOTH, 0.014)
        guide.tape(edge + width, 0.005, STITCH, 0.017)
    guide.tape(line([0.021, y - 0.201], [0.031, y - 0.247], 6), 0.038, BAND, 0.024)

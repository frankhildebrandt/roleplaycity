"""Cross the shoulder straps over the shirt and tie a folded cloth bow at the back."""

from types import SimpleNamespace

import numpy as np

from dresses.shell import unit
from needlework import applique, piping
from tops.facings import knot, ribbon
from tops.night_folds import shoulder
from underwear.panels import BAND, STITCH

from .trim import snap


def braces(front, back, waist):
    """Sweep both straps over the shoulder and grade their crossing with the waist height."""
    shell, height = front.shell, front.shoulder
    guide = SimpleNamespace(faces=shell.faces[0])
    for side in (-1, 1):
        shoulder(shell, guide, [height - 0.076, -0.024], 0.078 * side, 0.029 * side, 0.013, 0.0015, 28)
        start = np.array([78 * side, 74])
        piping(front, [start, start + [0, 40]], 26, BAND, 4)
        snap(front, side * 78, 105, 6, 6)
        t = np.linspace(0, 1, 36)
        end = 1000 * (height - waist) + 22
        line = np.column_stack((side * (78 - 181 * t**1.25), 75 + (end - 75) * t))
        normal = unit(np.gradient(line, axis=0))[:, ::-1] * [-1, 1]
        left, right = line - 13 * normal, line + 13 * normal
        lift = 4.5 + 1.65 * side
        applique(back, left, right, BAND, lift, 5)
        for edge in (left, right):
            piping(back, edge, 1.8, STITCH, lift + 1.2)


def loop(surface, centre, side):
    """Roll the near half of a fabric loop over its return without flattening the fold."""
    t = np.linspace(0, 1, 27)
    reach = np.sin(np.pi * t)
    span = 0.075 if side < 0 else 0.060
    x = side * (0.008 + span * reach)
    y = (0.032 - 0.009 * side) * reach - 0.008 * (2 * t - 1)
    path = centre + np.column_stack((x, y))
    width = np.column_stack((-side * 0.004 * reach, 0.005 + 0.010 * reach))
    height = 0.020 + 0.009 * np.cos(np.pi * t) + 0.010 * reach
    first = surface.pin(path - width, height)
    last = surface.pin(path + width, height)
    ribbon(surface.shell, first, last, 0.0012, ridge=0.0016)


def bow(surface, waist):
    """Let two unequal tails fall over the hips with a small twist and a turned edge."""
    centre = np.array([0, waist - 0.028])
    for side in (-1, 1):
        t = np.linspace(0, 1, 23)
        length = 0.208 if side < 0 else 0.157
        x = side * (0.009 + 0.055 * t + 0.015 * np.sin(np.pi * t))
        path = centre + np.column_stack((x, -length * t))
        edge = np.column_stack((0.006 + 0.006 * np.sin(2.4 * t), 0.006 * side * np.cos(3.1 * t)))
        lift = 0.008 + 0.003 * np.sin(7 * t + side)
        ribbon(surface.shell, surface.pin(path - edge, lift), surface.pin(path + edge, lift), 0.0011, ridge=0.0014)
        loop(surface, centre, side)
    knot(surface, centre, 1.75, 0.027)

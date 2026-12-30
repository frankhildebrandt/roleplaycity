"""Trimmings shared by pyjama tops and robes, in millimetres below the shoulder."""

import numpy as np

from hansekontor.collars import leaf
from needlework import applique, piping
from nordsteg.trim import fold
from tops.facings import ribbon
from underwear.panels import BAND, CLOTH, STITCH


def revers(front, back, depth, *, slope=1.39, notch=46, width=99, role=CLOTH):
    """Turn a soft notched lapel back from the V and pipe its edge together with the collar above."""
    levels = np.array([notch + 4, notch + 15, 0.55 * notch + 0.45 * depth, depth, depth + 13])
    inner = np.maximum((depth - levels) / slope, 0) + [4, 3, 3, 3, 2]
    outer = np.array([width - 3, width, 0.70 * width, 21, 5])
    for side in (-1, 1):
        edge = fold(front, side, np.column_stack((levels, inner, outer)), role, 4.2)
        piping(front, edge, 3.4, BAND, 6)
    tips = leaf(front, back, 0.62 * notch, notch, 0.86 * width, rise=17, role=role)
    return tips


def pocket(panel, x, y, width, depth, *, role=CLOTH, welt=9, slope=0, point=0):
    """Sew on a flat pocket with a contrast welt. A point turns the lower edge into a shield."""
    u = np.linspace(-1, 1, 9)
    top = np.column_stack((x + u * width / 2, y + slope * u))
    low = top + [0, depth]
    low[:, 1] += point * (1 - abs(u)) - 7 * abs(u)**8
    applique(panel, top, low, role, 2.6, 6)
    piping(panel, [top[0], *low, top[-1]], 2, STITCH, 4)
    if welt:
        piping(panel, [top[0] + [0, welt / 2], top[-1] + [0, welt / 2]], welt, BAND, 4.2)


def moon(panel, x, y, size, role=BAND, lift=2.6):
    """Embroider the Corvane crescent with one small star in its opening."""
    turn = np.linspace(-0.44 * np.pi, 0.44 * np.pi, 15)
    outer = np.column_stack((np.cos(turn), np.sin(turn))) * [-size, size]
    inner = np.column_stack((0.42 * np.cos(turn), 0.98 * np.sin(turn))) * [-size, size]
    applique(panel, outer + [x, y], inner + [x, y], role, lift, 4)
    panel.stud(x + 0.34 * size, y - 0.12 * size, 0.17 * size, 2.5)


def frog(panel, x, y, span, *, tilt=0):
    """Loop a corded braid to both sides of a knot button."""
    for side in (-1, 1):
        end = np.array([x + side * span, y + side * tilt])
        base = np.array([x + side * 5, y + side * tilt * 0.1])
        piping(panel, [base, end], 4.6, BAND, 4.4)
        turn = np.linspace(0, 2 * np.pi, 11)
        ring = np.column_stack((1 - np.cos(turn), np.sin(turn))) * [side * 6, 6]
        piping(panel, end + ring, 3.4, BAND, 4.8)
    panel.stud(x, y, 6, 6)


def ruffle(panel, path, width, waves, *, role=CLOTH, lift=6, sway=0.25, gauge=0.0012):
    """Gather a double-faced strip along a path. Its free edge stands away in even folds."""
    path = np.asarray(path, dtype=float)
    length = np.r_[0, np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))]
    t = np.linspace(0, 1, 8 * waves + 1)
    line = np.column_stack([np.interp(t * length[-1], length, values) for values in path.T])
    normal = np.gradient(line, axis=0)[:, ::-1] * [-1, 1]
    normal /= np.linalg.norm(normal, axis=1, keepdims=True)
    tooth = np.sin(2 * np.pi * waves * t)
    reach = width * np.sin(np.clip(8 * t * (1 - t), 0, 1) * np.pi / 2)[:, None]
    seam, edge = panel.xy(line), panel.xy(line + normal * reach * (1 + 0.08 * tooth[:, None]))
    a = panel.surface.pin(seam, 0.001 * (lift - 3 + tooth))
    b = panel.surface.pin(edge, 0.001 * (lift + sway * width * (1 + tooth) / 2))
    if (line[-1, 0] - line[0, 0]) * panel.surface.outward > 0:
        a, b = b, a
    ribbon(panel.shell, a, b, gauge, role, ridge=0.002)


def bow(panel, x, y, size, *, tails=2.2, role=BAND, lift=7):
    """Tie a flat ribbon into two loops with unequal ends under a small knot."""
    t = np.linspace(0.02, 1, 7)
    for side in (-1, 1):
        loop = np.column_stack((x + side * size * t, y - 0.22 * size * t))
        half = np.column_stack((np.zeros_like(t), size * (0.10 + 0.30 * np.sin(2.3 * t))))
        applique(panel, loop - half, loop + half, role, lift, 3)
        end = np.column_stack((x + side * size * (0.06 + 0.42 * t), y + size * (tails + 0.25 * side) * t))
        half = np.column_stack((size * (0.09 + 0.05 * t), np.zeros_like(t)))
        applique(panel, end - half, end + half, role, lift - 2.5, 2)
    applique(panel, [(x - 0.13 * size, y - 0.2 * size), (x - 0.13 * size, y + 0.2 * size)],
             [(x + 0.13 * size, y - 0.2 * size), (x + 0.13 * size, y + 0.2 * size)], role, lift + 2.5, 3)


def smile(span, y, sag, count=15):
    """Sample a hanging curve between two points at the same height."""
    u = np.linspace(-1, 1, count)
    return np.column_stack((span * u, y + sag * (1 - u**2)))

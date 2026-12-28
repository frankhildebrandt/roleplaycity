"""Low-cut vamps and heel counters. The edge of the opening stays below the instep."""

from math import copysign, cos, pi, sin

import numpy as np

from footwear import LINING, MAIN
from footwear.geometry import strips
from footwear.shoe import ease


def toe(s, t, z, power):
    """Blend the forefoot into the tip of a round, square or pointed last."""
    a = t * pi / 2
    cx, radius, depth = s.skin_section(z)
    inside, outside = s.edge(z, -1), s.edge(z)
    tip = ease((z - 218) / 46)
    center = cx + tip * ((inside + outside) / 2 - cx)
    width = max(radius + 4, (outside - inside) * 0.465)
    limit = (s.length - z) / (s.length - 240)
    height = max(depth + 5, 33 * limit ** 0.45) if z > 240 else depth + 5
    x = center + copysign(abs(sin(a)) ** power * width, t)
    y = height * cos(a) ** power
    if abs(t) == 1:
        x = s.edge(z, t) * 0.91
        y = -1
    return np.array([x, s.bed(z) + y, z])


def vamp(s, start, throat, power=0.76, curve=2, bias=0, cap=MAIN, wing=0):
    """Cut the opening on a curve and share the same four vertices with each quarter."""
    phases = np.linspace(1, -1, 17)
    span = np.maximum(0, 1 - abs(phases / 0.625) ** curve)
    edge = start + span * (throat - start + bias * phases) - wing * ease((abs(phases) - 0.625) / 0.375)
    opening = np.sign(phases) * np.interp(abs(phases), [0, 0.625, 1], [0, 0.765, 1])
    seam = 236
    rows = np.array([[toe(s, t, z, power) for t, z in zip(angles, stations)]
                     for angles, stations in zip(np.linspace(opening, phases, 7), np.linspace(edge, seam, 7))])
    tips = [*np.linspace(seam, s.length - 5, 7), s.length - 1.8]
    tip = np.array([[toe(s, t, z, power) for t in phases] for z in tips])
    s.mesh(MAIN, rows, strips(*rows.shape[:2], False))
    s.mesh(cap, tip, strips(*tip.shape[:2], False))
    last = tip[-1]
    end = last[[0, -1]].mean(axis=0) + [0, 0, 0.75]
    ids = np.arange(len(last) - 1)
    s.mesh(cap, np.vstack((last, end)), np.c_[ids, ids + 1, np.full_like(ids, len(last))])
    return rows[0], rows[-1]


def quarters(s, front, heights, role=MAIN):
    """Shape the counter around the Achilles and lower the sides to the arch."""
    stops, rises = zip(*heights)
    start = front[0, 2]

    def section(side, z):
        x = s.edge(z, side)
        height = np.interp(z, stops, rises) / (1 + 0.008 * s.heel * ease((135 - z) / 55))
        row = []
        for t in np.linspace(0, 1, 4):
            y = s.bed(z) - 1 + t * (height + 1)
            back = (6 + 0.055 * s.heel) * (1 - ease(z / 33)) * t * t
            flare = 0.91 + 0.05 * sin(t * pi) + 0.035 * t
            flare += t * (0.062 * ease((z - 64) / 26) - 0.09 * ease((68 - z) / 38))
            row.append([x * flare, y, z + back])
        return np.array(row)

    depth = [3, 10, 18, 30, 45, 60, 78, 94, 110, 125, 140, 155, 170]
    steps = [z for z in depth if z < start - 10]
    back = section(1, 1.6)
    back[:, 0] = 0
    rows = [front[:4], *[section(1, z) for z in reversed(steps)], back,
            *[section(-1, z) for z in steps], front[:-5:-1]]
    panel = np.array(rows).transpose(1, 0, 2)
    s.mesh(role, panel, strips(*panel.shape[:2], False))
    return panel[-1]


def bind(s, edge, role, radius=1.6):
    """Turn the exposed leather inward and finish it with a rounded welt."""
    center = np.array([1, 0, 100])
    inner = center + (edge - center) * [0.89, 1, 0.95]
    s.grid(LINING, [edge, inner + [0, -1, 0], inner + [0, -7, 0]])
    s.tube(role, edge, radius, 5)

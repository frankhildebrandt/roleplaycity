"""Drape the lower panels, keeping a continuous, turned edge even along a slit."""

import numpy as np

from complexion import fade
from dresses.lining import hemline
from dresses.movement import settle
from dresses.shell import strip
from dresses.skirt import Skirt
from underwear.panels import BAND, BUTTON, CLOTH, STITCH


def clearance(skirt, row):
    """Keep the side seams outside the shared thigh sections as the shorts taper away."""
    x, y, z = row[:, :3].T
    drop = skirt.hip - y
    narrow = skirt.model.gender == "female"
    width = np.interp(drop, [0.02, 0.11, 0.18, 0.26, 0.36, 0.49],
                      [0.15, 0.167, 0.193, 0.230, 0.236, 0.249])
    if narrow:
        width -= 0.018 * fade(0.125, 0.205, drop)
        z -= 0.019 * fade(0.085, 0.18, drop) * fade(0.36, 0.25, drop) * fade(-0.068, -0.125, z)
    if skirt.cut.style == "concert":
        width = np.maximum(0.183 if narrow else 0.198, width)
    side = np.sin(skirt.angle)
    minimum = width * abs(side) * (1 + 0.24 * (1 - side**2))
    spread = np.maximum(0, minimum - abs(x))
    x += np.sign(side) * spread * fade(-0.09, 0.05, drop) * fade(0.66, 0.49, drop)


def silhouette(skirt, row, t):
    """Shape the tails, flutes and asymmetric hems before the final clearance pass."""
    angle, style = skirt.angle, skirt.cut.style
    x, y, z = row[:, :3].T
    side, front = np.sin(angle), np.cos(angle)
    fall = fade(0.31, 1, t)
    if style == "concert":
        extra = 0.021 * fade(0, 0.34, t) * (1 - fall)
        x += extra * side
        z -= 0.82 * extra * front
        y += fall * (0.023 * side**8 + 0.012 * front)
    elif style == "chain":
        flute = fade(0.17, 0.74, t) * (1 - fade(0.72, 1, t))
        x -= 0.038 * flute * side
        y += fall * (0.035 * front - 0.019 * np.cos(9 * angle))
    elif style == "orbit":
        y += fall * (0.102 * np.sin(angle - 0.21) + 0.022 * np.cos(3 * angle))
    elif style == "cowl":
        y += fall * (0.095 * np.sin(angle + 0.35) - 0.032 * np.cos(2 * angle))
    elif style == "tails":
        tail = np.interp(abs(angle - np.pi), [0, 0.52, 1.57], [0.23, 1, 0])
        y += fall * (0.091 - 0.336 * tail + 0.024 * front)
    elif style == "studs":
        y += fall * (0.021 * np.cos(6 * angle) + 0.018 * side)
    elif style == "fringe":
        y -= fall * 0.027 * np.cos(4 * angle)
    elif style == "prism":
        y -= fall * 0.055 * np.cos(10 * angle)
        x += fall * 0.031 * side * np.cos(10 * angle)
    settle(skirt.model, skirt.cut, row)
    clearance(skirt, row)


def stations(skirt):
    """Insert seam rows without leaving any wide band unsupported across a bending knee."""
    length = skirt.length
    seams = {
        "concert": [(length - 0.020, CLOTH), (length - 0.015, STITCH)],
        "chain": [(0.017, BAND), (0.022, BUTTON)],
        "corset": [(0.047, BAND), (0.055, STITCH)],
        "tails": [(0.017, STITCH), (0.023, BAND), (0.039, STITCH), (0.045, BAND)],
        "studs": [(length - 0.024, CLOTH), (length - 0.016, BAND)],
        "fringe": [(0.035, STITCH), (0.045, BUTTON)],
        "prism": [(0.032, STITCH), (0.041, BUTTON)],
    }
    previous = 0
    for stop, role in seams.get(skirt.cut.style, []) + [(length - 0.009, CLOTH), (length, STITCH)]:
        steps = max(1, round((stop - previous) / 0.039))
        for i in range(1, steps + 1):
            yield previous + (stop - previous) * i / steps, role
        previous = stop


def panels(skirt, t, role):
    """Run the same inset material down both sides, or alternate faceted stage panels."""
    a = skirt.angle + np.pi / len(skirt.angle)
    if role == CLOTH and skirt.cut.style == "zip":
        return np.where(abs(np.sin(a)) > 0.73, 5, CLOTH)
    if role == CLOTH and skirt.cut.style == "prism" and t > 0.30:
        return np.where(np.cos(10 * a) > 0.05, 5, CLOTH)
    return np.full(len(a), role)


def split(row, amount):
    """Keep narrow binding rows on both lips, including directly above the dart point."""
    n = len(row)
    u = np.linspace(amount, n - amount, n + 1) + round(n * 0.083)
    u[1], u[-2] = u[0] + 0.26, u[-1] - 0.26
    i = u.astype(int)
    samples = row[i % n] + (u - i)[:, None] * (row[(i + 1) % n] - row[i % n])
    return samples if amount else samples[:-1]


def sew(shell, model, cut, waist):
    """Turn only the boundary. Both legs and the opaque shorts belong to the shared rig."""
    skirt = Skirt(model, cut, shell.rows[0][waist])
    previous, left, right = None, [], []
    for drop, role in stations(skirt):
        t = drop / skirt.length
        row = skirt.ring(drop)
        silhouette(skirt, row, t)
        colors = panels(skirt, t, role)
        if cut.style == "slit":
            opened = drop > skirt.waist - skirt.hip + 0.253
            row = split(row, 0.27 + 2.85 * fade(0.43, 0.96, t) if opened else 0)
            if opened and not left:
                previous = np.append(previous, previous[0])
                left.append(previous[0])
            if opened:
                colors[[0, -1]] = BAND
        ids = shell.add(row)
        if previous is None:
            shell.sew(waist, ids[::-1])
            if cut.style == "zip":
                x = np.vstack(shell.rows)[shell.faces[-1], 0].mean(axis=1)
                roles = np.where(abs(x) > 0.73 * skirt.size[0], 5, CLOTH)
                shell.trim[-1] = np.broadcast_to(roles[:, None], shell.faces[-1].shape)
        else:
            shell.panel(strip(previous, ids, closed=not left), np.repeat(colors, 2)[:, None])
        if left:
            left.append(ids[0])
            right.append(ids[-1])
        previous = ids
    hem = np.r_[left[:-1], ids, right[-2::-1]] if left else ids
    hemline(shell, hem)
    return skirt, row

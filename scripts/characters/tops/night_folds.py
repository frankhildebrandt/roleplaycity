"""Drape raised fabric, torn bands and metal chains over the weighted tailoring block."""

from types import SimpleNamespace

import numpy as np

from dresses.applique import Surface
from dresses.bindings import shifted
from dresses.details import line
from dresses.shell import unit
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .facings import knot, ribbon, support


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


def shoulder(shell, piece, pivot, x, swing, width, thickness, steps=40):
    """Follow both sides of the shoulder, smoothing the two edges with their rig weights."""
    rows = []
    for angle in np.linspace(0, np.pi, 2 * steps + 1):
        c, s = np.cos(angle), np.sin(angle)
        rotation = np.array([[c, -s], [s, c]])
        local = shell.rows[0].copy()
        local[:, 1:3] = (local[:, 1:3] - pivot) @ rotation
        surface = Surface(SimpleNamespace(rows=[local], faces=[piece.faces]))
        centre = x + s * swing
        row = surface.pin([[centre - width, 0], [centre, 0], [centre + width, 0]], 0)
        row[:, 1:3] = row[:, 1:3] @ rotation.T + pivot
        rows.append(row)
    anchors = np.array(rows)
    edges = anchors[::2, ::2].copy()
    for _ in range(2):
        edges[1:-1] = (edges[:-2] + 2 * edges[1:-1] + edges[2:]) / 4
    clear_span(edges, anchors[:, :, :15], thickness)
    ribbon(shell, edges[:, 0], edges[:, 1], thickness)


def clear_span(edges, anchors, thickness):
    """Clear the middle of the strip in the rest pose and in each of the four body offsets."""
    guide = np.empty_like(anchors)
    guide[::2, ::2] = edges[:, :, :15]
    guide[::2, 1] = edges[:, :, :15].mean(axis=1)
    guide[1::2] = (guide[:-2:2] + guide[2::2]) / 2
    along = np.gradient(guide[:, 1, :3], axis=0)
    normal = unit(np.cross(along, guide[:, -1, :3] - guide[:, 0, :3]))
    delta = (anchors - guide).reshape(len(guide), 3, 5, 3)
    inset = np.sum(delta * normal[:, None, None], axis=3).max(axis=1)
    lift = np.maximum(0, inset[::2])
    lift[:-1] = np.maximum(lift[:-1], inset[1::2])
    lift[1:] = np.maximum(lift[1:], inset[1::2])
    lift[:, 0] += thickness + 0.0004
    edges[:, :, :15] += (lift[:, :, None] * normal[::2, None]).reshape(len(edges), 1, 15)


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


def blouse(shell, piece, y):
    """Gather the short blouse into a folded knot with two flyaway ends over the midriff."""
    guide = support(shell, piece)
    t = np.linspace(0, 1, 17)
    for side in (-1, 1):
        path = line([side * 0.113, y - 0.206], [0.026, y - 0.221], len(t))
        path[:, 1] -= 0.012 * np.sin(np.pi * t)
        normal = unit(np.gradient(path, axis=0))[:, ::-1] * [-0.010, 0.010]
        guide.patch(path - normal, path + normal, BAND, 0.0021)
        edge = np.column_stack((0.026 + side * (0.043 * t + 0.009 * np.sin(6 * t)),
                                y - 0.222 - (0.113 - 0.022 * side) * t))
        width = np.column_stack((side * (0.014 + 0.026 * np.sin(np.pi * t)), 0.027 * t))
        lift = 0.004 + 0.0015 * np.sin(7 * t + side)
        tail = [guide.pin(edge, lift), guide.pin(edge + width, lift)]
        ribbon(shell, *tail[::-side], 0.001, CLOTH, ridge=0.0008)
        guide.tape(edge + width, 0.005, STITCH, lift + 0.0008)
    knot(guide, [0.026, y - 0.222], 1.36, 0.002)

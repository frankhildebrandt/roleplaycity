"""Exposed cut edges, separate heel cups and fitted leather panels."""

import numpy as np

from footwear import ACCENT, GOLD, LINING, MAIN
from footwear.extra_parts.trim import instep as base_instep
from footwear.geometry import strips, unit
from footwear.shoe import ease
from footwear.summer_parts.straps import band
from footwear.summer_parts.uppers import vamp as cut_vamp


def vamp(s, *args, **kwargs):
    """Share vertices across matching leather panels for a smoothly rounded toe."""
    first = len(s.patches)
    edges = cut_vamp(s, *args, **kwargs)
    panels = {}
    for role, xyz, triangles in s.patches[first:]:
        points, faces = panels.setdefault(role, ([], []))
        faces.append(triangles + len(points))
        points.extend(xyz)
    del s.patches[first:]
    for role, (points, faces) in panels.items():
        vertices, ids = np.unique(points, axis=0, return_inverse=True)
        s.mesh(role, vertices, ids[np.vstack(faces)])
    return edges


def turn(s, edge, trim=ACCENT, radius=1.6):
    """Turn a free edge into the shoe without dropping its ends below the sole."""
    edge = np.asarray(edge)
    drop = np.clip(edge[:, 1] - s.bed(edge[:, 2]) + 1, 0, 6)
    inner = edge + ([2, 0, 100] - edge) * [0.09, 0, 0.045]
    inner[:, 1] -= drop
    s.grid(LINING, [edge, inner])
    s.tube(trim, edge, radius)


def counter(s, rise, outer, inner=None, trim=ACCENT):
    """Cup the heel with independently swept wings that taper into the waist."""
    t = np.linspace(0, 1, 5)
    sweep = (6 + 0.05 * s.heel) * t ** 2

    def wing(side, length):
        steps = [3, 7, 12, 19, *np.linspace(27, length, 10)]
        for z in steps:
            lift = rise * (1 - ease((z - 11) / (length - 11)))
            flare = 0.91 + 0.06 * np.sin(t * np.pi) + t * (0.13 * ease((z - 25) / 58) - 0.06)
            depth = z + sweep * (1 - ease(z / 33))
            yield np.c_[s.edge(z, side) * flare, s.bed(z) - 1 + t * (lift + 1), depth]

    rear = np.c_[t * 0, s.bed(0) - 1 + t * (rise + 1), 1.6 + sweep]
    rows = [*reversed(list(wing(1, outer))), rear, *wing(-1, inner or outer)]
    panel = np.array(rows).transpose(1, 0, 2)
    s.mesh(MAIN, panel, strips(*panel.shape[:2], False))
    turn(s, panel[-1], trim)


def instep(s, t, z, extra):
    """Take up the measured slack over the outer cuneiform on both adult lasts."""
    lateral = ease(t / 0.22) * ease((0.82 - t) / 0.36)
    return base_instep(s, t, z, extra - 6.5 * lateral * ease((166 - z) / 54))


def sash(s, z, width, bias=0, role=MAIN, *, inset=False):
    """Drape a strip over the instep and bury its ends in the quarters or welt."""
    def point(t, d, h):
        p = instep(s, t, z + bias * t + d, 1 + h)
        if inset:
            p[0] *= 1 - max(0, abs(t) - 0.71) * 0.6
        return p

    span = 0.94 if inset else 1
    band(s, role, point, np.linspace(-span, span, 21), width, 3.6, max(2, 1 + round(width / 7)))
    return point


def apron(s, rear, front):
    """Span two curved edges on the last, leaving a shaped opening above the toes."""
    def point(t, d, h):
        z = rear(t) * (1 - d) + front(t) * d
        return instep(s, t, z, 1 + h)

    steps = np.linspace(-1, 1, 25)
    band(s, MAIN, lambda t, d, h: point(t, d + 0.5, h), steps, 1, 4, columns=10)
    for d in (0, 1):
        s.tube(ACCENT, [point(t, d, 4) for t in steps], 1.5)


def cabochon(s, center, normal, radius):
    """Seat a domed stone in a bevelled gold bezel flush with the leather."""
    axis = unit(np.array(normal))
    across = unit(np.cross(axis, [0, 0, 1]))
    a = np.arange(10) * np.pi / 5
    ring = np.outer(np.cos(a), across) + np.outer(np.sin(a), np.cross(axis, across))

    def layer(role, *profile):
        s.loft(role, [center + radius * (axis * h + ring * r) for h, r in profile])

    layer(GOLD, (-0.5, 0.9), (0.25, 1), (0.42, 0.87))
    layer(ACCENT, (0.35, 0.78), (0.7, 0.76), (1, 0.52), (1.1, 0.2))

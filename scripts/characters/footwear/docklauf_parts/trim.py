"""Fastenings positioned on the actual curved panels, in millimetres."""

import numpy as np

from footwear import ACCENT, METAL
from footwear.geometry import unit
from footwear.summer_parts.straps import band


def belt(u, z, width, role, bias=0, thickness=3.6):
    """Drape a strap across a closed instep and return its surface for the buckle."""
    def at(a, d, h):
        return u.arch(z + d + bias * a / 90, a, h - 0.6)

    band(u.s, role, at, np.linspace(-90, 90, 17), width, thickness, 5 if width > 28 else 3)
    return at


def zipper(s, point, stops, role=ACCENT, metal=METAL):
    """Run a split tape into a metal slider and fold an open pull over its bridge."""
    def tape(t, d, h):
        return point(t, d, h - 0.8)

    band(s, role, tape, stops, 17, 3)
    for side in (-1, 1):
        s.tube(metal, [point(t, side * 1.65, 2.4) for t in stops], 1.55, 4)
    end = stops[-1]
    band(s, metal, point, [end - 11, end - 4, end], 12, 6)
    loop = [(-5, -4, 4), (-11, -4, 9), (-26, -5, 6), (-29, 0, 5),
            (-26, 5, 6), (-11, 4, 9), (-5, 4, 4)]
    s.tube(metal, [point(end + dt, d, h) for dt, d, h in loop], 1.9, 5)


def rivet(s, point, radius, role=METAL, height=5):
    """Sink a pin into its panel and bevel the exposed head with a single ring."""
    root, head = point(-2), point(height)
    normal = unit(head - root)
    across = unit(np.cross(normal, np.eye(3)[np.argmin(abs(normal))]))
    along = np.cross(normal, across)
    i = np.arange(8)
    phase = i[:, None] * np.pi / 4
    ring = head - 0.6 * normal + radius * (np.cos(phase) * across + np.sin(phase) * along)
    j = np.roll(i, -1)
    faces = np.vstack((np.c_[i, j, np.full_like(i, 8)], np.c_[j, i, np.full_like(i, 9)]))
    s.mesh(role, [*ring, head, root], faces)


def badge(u, z, angle, role=ACCENT):
    """Set a notched two-piece tab into the outside quarter."""
    u.panel(role, [(z, angle, angle + 18), (z + 11, angle - 7, angle + 11)], lift=3.8, sides=(1,))
    u.panel(role, [(z + 14, angle - 7, angle + 11), (z + 19, angle - 10, angle + 8)],
            lift=3.8, sides=(1,))


def heel_loop(shaft, role=ACCENT):
    """Fold a strip over the rear lip, leaving room for a finger inside the loop."""
    def point(t, d, h):
        rise, back = fold[t]
        y = shaft.top + min(0, rise)
        return shaft.at(y, 180 + d, back + h * normal[t, 1]) + [0, max(0, rise) + h * normal[t, 0], 0]

    fold = [(-29, -1), (-21, 2), (0, 5), (15, 6), (19, 3), (18, -6), (12, -9), (-6, -8)]
    normal = unit(np.gradient(fold, axis=0))[:, ::-1] * [-1, 1]
    band(shaft.shoe, role, point, range(len(fold)), 17, 3)

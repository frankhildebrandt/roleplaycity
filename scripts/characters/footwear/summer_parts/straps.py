"""Leather strips, piping and hardware fitted to the lifted foot."""

from math import copysign, cos, pi, sin

import numpy as np

from footwear import GOLD, MAIN
from footwear.geometry import strips
from footwear.shoe import ease


def arch(s, t, z, extra=0):
    """Travel from the medial welt over the instep to the lateral welt."""
    cx, radius, height = s.skin_section(z)
    angle = t * pi / 2
    x = cx + copysign(abs(sin(angle)) ** (2 / 2.4) * (radius + extra), t)
    y = (height + extra) * cos(angle) ** (2 / 2.4)
    if abs(t) == 1:
        x = s.edge(z, t) * 0.88 + extra * t
        y = -1
    return np.array([x, s.bed(z) + y, z])


def band(s, role, point, steps, width, thickness=3.8, columns=None):
    """Wrap a strip with a real underside and cut edges around a curved path."""
    offsets = np.linspace(-width / 2, width / 2, columns or (3 if width > 21 else 2))
    rings = np.array([[point(t, d, h) for h, row in ((thickness, offsets), (0, offsets[::-1]))
                       for d in row] for t in steps])
    faces = strips(*rings.shape[:2], True)
    a, b = rings[len(rings) // 2 - 1:len(rings) // 2 + 1]
    if np.allclose(rings[0], rings[-1]):
        rings = rings[:-1]
        faces %= rings.shape[0] * rings.shape[1]
    else:
        edge = np.arange(len(offsets))
        order = np.r_[edge, rings.shape[1] - 1 - edge]
        cap = order[strips(2, len(edge), False)]
        faces = np.vstack((faces, cap[:, ::-1], cap + (len(rings) - 1) * rings.shape[1]))
    if np.cross(a[1] - a[0], b[0] - a[0]) @ (a[0] - a[-1]) < 0:
        faces = faces[:, ::-1]
    s.mesh(role, rings, faces)


def bridge(s, z, width, role=MAIN, bias=0, lift=0):
    """Set a sandal strap on the bias, keeping both ends sunk into the footbed."""
    def point(t, d, h):
        return arch(s, t, z + bias * t + d, 1 + h + lift * (1 - t * t))

    band(s, role, point, np.linspace(-1, 1, 17), width)
    return point


def cuff_point(s, y, angle, extra):
    """Take up the room for boot linings around the exposed ankle."""
    taper = ease((176 - y) / 46)
    inset = 3 + (3 + 0.06 * s.heel) * taper
    x, y, z = s.leg(y, angle, extra - inset)
    z -= 0.12 * s.heel * max(cos(angle), 0) * ease((182 - y) / 30)
    return np.array([x, y, z])


def ankle(s, y, width, role=MAIN):
    """Flare the high back edge for ankle flexion and let the clasp follow the leather."""
    def point(angle, d, h):
        flare = 1.6 * max(0, -cos(angle)) * ease((y + d - 164) / 14)
        return cuff_point(s, y + d, angle, h + flare)

    band(s, role, point, np.linspace(-pi, pi, 25), width, 4.2)
    return point


def sling(s, height, end, width, role=MAIN):
    """Wrap the Achilles and lower the ends of the strap towards the vamp."""
    def point(t, d, h):
        a = min(1, abs(t)) * pi / 2
        run = max(0, abs(t) - 1)
        rear = 31.7 - s.heel * 0.055 - d * 0.16
        z = 45 - (rear + h) * cos(a) + run * (end - 45) + d * sin(run * pi / 2)
        fall = run * (1 - 0.55 * (1 - run) ** 3)
        y = s.bed(z) + height * (1 - fall) + d * cos(run * pi / 2) - run
        x = copysign((31 + h) * sin(a), t) + 2.5
        if run:
            waist = 0.84 + 0.06 * run + 0.08 * sin(pi * run)
            x = waist * s.edge(z, t) + copysign(h, t)
        return np.array([x, y, z])

    band(s, role, point, np.linspace(-2, 2, 33), width)
    return point


def buckle(s, point, t, span, width, role=GOLD):
    """Curve the beveled rectangular frame, tongue and roller over the strap."""
    def at(a, b):
        return point(t + span * a, width * b * 0.5, 5.3)

    corners = [(0, -1), (-0.8, -1), (-1, -0.8), (-1, 0.8), (-0.8, 1),
               (0, 1), (0.8, 1), (1, 0.8), (1, -0.8), (0.8, -1), (0, -1)]
    s.tube(role, [at(a, b) for a, b in corners], 1.9)
    s.tube(role, [at(-1, 0), at(0, 0) + point(t, 0, 1) - point(t, 0, 0), at(1.1, 0)], 1.35)
    s.tube(role, [at(1, b) for b in (-0.65, 0, 0.65)], 2.45, 7)


def stud(s, point, t, role=GOLD, radius=3):
    """Place a short, round rivet perpendicular to the surface."""
    s.tube(role, [point(t, 0, h) for h in (3, 5.5)], radius, 8)

"""Bindings, facings and fastenings fitted to the common last."""

from math import copysign, cos, radians, sin

import numpy as np

from footwear import SHADE, THREAD


def instep(s, z, offset, lift=2):
    """Keep the lacing centred on each section of the asymmetric last."""
    x = s.section(z)[0] + offset
    return x, s.top(z, x) + lift, z


def arch(s, z, degrees, lift=2):
    """Follow the superellipse from the crown (0°) down to the welt (±90°)."""
    cx, radius, height, _ = s.section(z)
    angle = radians(degrees)
    x = copysign(abs(sin(angle)) ** (1 / 1.3), angle)
    y = cos(angle) ** (1 / 1.3)
    welt = x ** 16
    return cx + (radius + lift * (1 - 0.4 * welt)) * x, s.bed(z) + (height + lift) * y - welt, z


def patch(s, role, rows, tuck):
    """Return all four edges into the upper so that a raised overlay has thickness."""
    s.grid(role, rows)
    grid = np.asarray(rows)
    rim = np.vstack((grid[0], grid[1:-1, -1], grid[-1, ::-1], grid[-2:0:-1, 0]))
    s.loft(role, [rim, rim + tuck], caps=False)


def toecap(s, role, seam):
    """Keep the last four cross-sections aligned with the upper as the toe narrows."""
    tip = np.linspace(s.throat, s.length - 12, 10)[-4:]
    rows = []
    for angle, start in seam:
        tail = tip[tip > start + 2]
        first = np.linspace(start, tail[0], 7 - len(tail), endpoint=False)
        stations = [*first, *tail, s.length - 5, s.length - 2]
        rows.append([arch(s, z, angle) for z in stations])
    s.grid(role, rows)
    rim = np.array([row[-1] for row in rows])
    center = rim.mean(axis=0) + [0, 0, 2]
    n = len(rim)
    s.mesh(role, [*rim, center], [((i + 1) % n, i, n) for i in range(n)])


def flank(s, sign, z, y, lift=2):
    return s.side(z, y, sign) + sign * lift, y, z


def panel(s, sign, role, edges, lift=2):
    """Drape each vertical strip over the curved side of the shoe."""
    rows = [[flank(s, sign, z, y, lift) for y in np.linspace(low, high, 4)]
            for z, low, high in edges]
    patch(s, role, rows, [-sign * (lift + 1), 0, 0])


def binding(s, role, width=3):
    """Roll the lip over the inner edge of the opening."""
    rim = s.collar
    outward = (rim - rim.mean(axis=0)) * [width / 36, 0, width / 48]
    s.loft(role, [rim - [0, width, 0], rim + outward - [0, width, 0], rim + outward + [0, width * 0.6, 0],
                  rim + [0, width, 0], rim - outward], caps=False)


def tongue(s, role, rows):
    """Tuck the edges of a padded tongue beneath the eye stays."""
    shape = [[instep(s, z, t * width, 1 + rise * (1 - t * t)) for t in np.linspace(-1, 1, 7)]
             for z, width, rise in rows]
    patch(s, role, shape, [0, -max(rise for _, _, rise in rows) - 2, 0])


def inset(s, role, rim, anchor):
    """Keep the highlights centred with a shallow crown and a buried point."""
    center = np.mean(rim, axis=0)
    crown = center + 0.07 * (center - anchor)
    face = [(i, (i + 1) % 6, 6) for i in range(6)]
    back = [(i, 7, (i + 1) % 6) for i in range(6)]
    s.mesh(role, [*rim, crown, anchor], face + back)


def stud(s, role, z, x, radius, lift=1.2):
    """Fit a small eyelet or punch mark flush with the vamp."""
    rim = [instep(s, z - radius * sin(a), x + radius * cos(a), lift)
           for a in np.arange(6) * (np.pi / 3)]
    inset(s, role, rim, instep(s, z, x, -1))


def lace(s, pairs, role=THREAD, radius=2, eyelet=SHADE, *, offset=0, crossed=True, rise=4, lift=0):
    """Thread the two cords at alternating heights, burying their ends in the facings."""
    for z, width in pairs:
        for side in (-1, 1):
            stud(s, eyelet, z, offset + side * width, radius + 2, 2.5 + lift)
    spans = zip(pairs, pairs[1:]) if crossed else zip(pairs, pairs)
    for (z, width), (end, other) in spans:
        for side in ((-1, 1) if crossed else (1,)):
            path = []
            for t in np.linspace(0, 1, 5):
                x = offset + side * ((1 - t) * width - t * other)
                height = 1.8 + lift + 4 * t * (1 - t) * (rise + side * radius * 0.9)
                path.append(instep(s, z + (end - z) * t, x, height))
            s.tube(role, path, radius, sides=5)

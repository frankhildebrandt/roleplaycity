"""Ornaments of the lace series: outlines for petals, leaves and lattices, and loose edgings, ribbons and blossoms."""

import numpy as np

from complexion import fade
from underwear.flounces import Line, spread, trace, unit
from underwear.notions import anchor, fastener, sweep
from underwear.panels import BAND, BUTTON, CLOTH, LACE


def ellipse(x, y, cx, cy, rx, ry, turn=0):
    """Return millimetres inside an ellipse whose long axis is turned by degrees."""
    c, s = np.cos(np.radians(turn)), np.sin(np.radians(turn))
    dx, dy = c * (x - cx) + s * (y - cy), c * (y - cy) - s * (x - cx)
    return min(rx, ry) * (1 - np.hypot(dx / rx, dy / ry))


def leaf(x, y, cx, cy, length, width, turn):
    """Return millimetres inside a pointed leaf that starts at a stem and grows along an angle in degrees."""
    c, s = np.cos(np.radians(turn)), np.sin(np.radians(turn))
    along, across = c * (x - cx) + s * (y - cy) - length / 2, c * (y - cy) - s * (x - cx)
    radius = (length**2 / 4 + width**2 / 4) / width
    return radius - np.hypot(along, abs(across) + radius - width / 2)


def boxes(a, y, steps):
    """Stack rectangles of half-width and top height into a stepped outline."""
    return np.maximum.reduce([np.minimum(half - a, height - y) for half, height in steps])


def rays(x, y, count):
    """Alternate the sign in even wedges around a point, in millimetres from the nearest ray."""
    radius = np.hypot(x, y)
    return np.sin(count * np.arctan2(x, y)) * radius / count


def spokes(x, y, angles):
    """Return straight fields for single lines through a point. Angles in degrees start upright."""
    def spoke(angle):
        c, s = np.cos(np.radians(angle)), np.sin(np.radians(angle))
        return lambda v: c * x(v) - s * y(v)
    return [spoke(angle) for angle in angles]


def fold(value, pitch):
    """Return the distance to the nearest multiple of a pitch."""
    return abs((value + pitch / 2) % pitch - pitch / 2)


def crossings(low, high, pitch=816 / 8):
    """Return straight fields for ribbons that cross between two heights, eight times around the body."""
    slope = pitch / (high - low)

    def ribbon(start, side):
        return lambda v: (v["u"] - side * slope * (v["y"] - low) - start) / np.hypot(1, slope)

    return [ribbon(pitch * k, side) for k in range(-1, 6) for side in (-1, 1)]


PROFILES = {
    "scallop": lambda phase: 0.40 + 0.60 * abs(np.sin(phase / 2)),
    "lash": lambda phase: 0.28 + 0.72 * abs(1 - (phase / np.pi) % 2)**1.6,
    "picot": lambda phase: 0.55 + 0.45 * np.sin(phase)**2,
}


def edging(trim, distance, length, kind="scallop", *, pitch=16, keep=None, role=LACE, lift=0.10, step=0.0032):
    """Sew a flat lace edge onto a line. It points to the side where the distance is negative and bends with its
    seam, so that no fold of the hip can crumple it."""
    t = np.array([0, 1])
    for values, run, closed in trace(trim.piece, distance, keep):
        line = Line(values, run, closed, step)
        reach = 0.001 * length * PROFILES[kind](line.waves(pitch)) * line.ends(0.02)
        out = unit(np.cross(line.along, line.up))
        grid = [line.points + (0.0014 + lift * reach * s)[:, None] * line.up + (reach * s)[:, None] * out for s in t]
        trim.sheet(line, np.array(grid), 0 * t, role, 1 - t, 0)


def threaded(trim, distance, width=9, *, pitch=34, keep=None, role=BAND):
    """Weave a satin ribbon in and out of the cloth along a line."""
    for values, run, closed in trace(trim.piece, distance, keep):
        line = Line(values, run, closed, 0.0045)
        out = unit(np.cross(line.along, line.up))
        rise = 0.0004 + 0.0021 * np.sin(line.waves(pitch))
        grid = [line.points + rise[:, None] * line.up + 0.001 * s * width * out for s in (-0.5, 0.5)]
        trim.sheet(line, np.array(grid), np.zeros(2), role, np.zeros(2), 0)


def motif(trim, x, y, parts, scale=1, *, back=False, turn=0):
    """Fix a small rigid ornament to one point of the pattern, turned by degrees."""
    v = trim.piece.values
    stretch = np.ptp(v["points"][:, 0]) * 1000 / np.ptp(v["x"])
    face, mix = anchor(trim.piece, y, x * stretch, back=back)
    root = {key: mix @ v[key][face] for key in trim.data}
    spot, normal = mix @ v["outer"][face], unit(mix @ v["normal"][face])
    across = unit(np.cross([0, 1, 0], normal))
    c, s = np.cos(np.radians(turn)), np.sin(np.radians(turn))
    upward = np.cross(normal, across)
    basis = np.array([c * across + s * upward, c * upward - s * across, normal])
    for local, triangles, role in parts:
        points = spot + local @ basis * 0.001 * scale
        trim.add(points, triangles, role, spread(root, len(points)), np.zeros(len(points)))


def pearl():
    points, faces = sweep([(-1, 4.2, 4.2), (1.6, 5, 5), (3.6, 3.6, 3.6), (4.6, 1.3, 1.3)], 9)
    return [(points, faces, BUTTON)]


def blossom():
    """Layer three waved discs around a pearl into a flat fabric rose."""
    parts = []
    for i, (radius, base, role) in enumerate(((15, 0, CLOTH), (11, 2.2, LACE), (7, 4.4, CLOTH))):
        points, faces = sweep([(base - 1, 0.6 * radius, 0.6 * radius), (base + 1.8, radius, radius),
                               (base + 2.4, 0.5 * radius, 0.5 * radius)], 24)
        angle = np.arctan2(points[:, 1], points[:, 0])
        points[:, :2] *= (1 + 0.09 * np.cos(6 * angle + np.pi * i))[:, None]
        parts.append((points, faces, role))
    points, faces, role = pearl()[0]
    return [*parts, (0.6 * points + [0, 0, 6.5], faces, role)]


def bow():
    return list(fastener(True))


def pearls(trim, places, scale=1, *, back=False):
    for x, y in places:
        motif(trim, x, y, pearl(), scale, back=back)


def swell(field, reach):
    """Rise smoothly from zero at an outline to one well inside it."""
    return fade(0, reach, field)

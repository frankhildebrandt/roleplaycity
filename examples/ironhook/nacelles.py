"""Ironhook's twin turboprop. The two shafts point along game +Z."""

from dataclasses import replace
from math import cos, radians, sin, tau

import numpy as np

from examples.ironhook.livery import ALLOY, BLACK, GOLD, IVORY, NAVY, STEEL
from examples.ironhook.upholstery import mesh


def _skin(m, rings):
    """Loft sections with single-vertex poles, preserving the normals across paint changes."""
    points, faces, colours = [], [], []
    previous = []
    for colour, ring in rings:
        current = list(range(len(points), len(points) + len(ring)))
        points.extend(ring)
        if previous:
            for i in range(max(len(current), len(previous))):
                a, b = previous[i % len(previous)], previous[(i + 1) % len(previous)]
                c, d = current[(i + 1) % len(current)], current[i % len(current)]
                if a != b:
                    faces.append((a, b, c))
                    colours.append(colour)
                if c != d:
                    faces.append((a, c, d))
                    colours.append(colour)
        previous = current
    part = m.put(colours[0], mesh(points, faces))
    indices = part.indices
    masks = np.asarray(colours)
    for colour in dict.fromkeys(colours):
        if colour != colours[0]:
            m.parts.append((colour, replace(part, indices=indices[masks == colour])))
    part.indices = indices[masks == colours[0]]


def _housing(m, x, profile, sides):
    def section(z, y, w, h):
        if not w:
            return [(x, y, z)]
        return [(x + w * cos(i * tau / sides), y + h * sin(i * tau / sides), z)
                for i in range(sides)]

    _skin(m, ((paint, section(z, y, w, h)) for z, y, w, h, paint in profile))


def _nacelle(m, x):
    """Flare the aft fairing over the wing root and roll the inlet lip into a recessed throat."""
    shell = (
        (-1.735, 1.94, 0, 0, NAVY),
        (-1.708, 1.94, .111, .104, NAVY),
        (-1.623, 1.94, .203, .181, NAVY),
        (-1.460, 1.95, .282, .248, NAVY),
        (-1.170, 1.96, .388, .357, NAVY),
        (-.760, 1.976, .482, .468, NAVY),
        (-.456, 1.99, .531, .525, NAVY),
        (-.406, 1.992, .537, .531, GOLD),
        (-.135, 2.003, .554, .554, IVORY),
        (.303, 2.014, .561, .557, IVORY),
        (.879, 2.022, .556, .548, IVORY),
        (1.376, 2.024, .537, .532, IVORY),
        (1.423, 2.024, .535, .531, STEEL),
        (1.752, 2.021, .524, .523, IVORY),
        (2.065, 2.011, .512, .514, IVORY),
        (2.252, 1.996, .501, .504, IVORY),
        (2.310, 1.989, .496, .496, GOLD),
        (2.416, 1.977, .481, .480, NAVY),
        (2.477, 1.965, .464, .464, ALLOY),
        (2.518, 1.954, .438, .437, ALLOY),
        (2.534, 1.945, .407, .406, STEEL),
        (2.519, 1.936, .375, .375, STEEL),
        (2.467, 1.931, .344, .349, BLACK),
        (2.362, 1.925, .322, .328, BLACK),
        (2.321, 1.924, 0, 0, BLACK),
    )
    if m.lod == 1:
        shell = [shell[i] for i in (0, 2, 4, 6, 7, 9, 11, 14, 16, 17, 19, 21, 22, 24)]
    elif not m.near:
        shell = [shell[i] for i in (0, 4, 6, 9, 15, 18, 21, 24)]
    _housing(m, x, shell, (40, 20, 12)[m.lod])


def _fairing(m, x):
    """Blend the wing chord into the low shoulder of the pod, matching the wing dihedral."""
    stations = (
        (-1.133, 1.77, 0, 0), (-.958, 1.781, .409, .076),
        (-.690, 1.788, .595, .132), (-.344, 1.798, .741, .204),
        (.101, 1.801, .815, .246), (.538, 1.795, .822, .259),
        (.913, 1.775, .753, .235), (1.162, 1.761, .653, .191),
        (1.334, 1.758, .490, .108), (1.409, 1.761, 0, 0),
    )
    if not m.fine:
        stations = [stations[i] for i in (0, 2, 5, 7, 9)]
    count = 20 if m.fine else 12
    slope = .74 / 10.43 if x > 0 else -.74 / 10.43

    def ring(z, y, w, h):
        if not w:
            return [(x, y, z)]
        points = []
        for i in range(count):
            angle = i * tau / count
            dx = w * cos(angle)
            points.append((x + dx, y + slope * dx + h * sin(angle), z))
        return points

    _skin(m, ((IVORY, ring(*row)) for row in stations))


def _exhaust(m, x):
    """A rolled steel rim turns back into the shadowed bore of the aft-facing exhaust."""
    stations = (
        (.387, 1.929, .143, STEEL), (.487, 1.831, .139, STEEL),
        (.588, 1.691, .126, STEEL), (.650, 1.569, .117, STEEL),
        (.685, 1.493, .112, ALLOY), (.691, 1.480, .106, STEEL),
        (.687, 1.488, .093, STEEL), (.639, 1.589, .094, BLACK),
        (.608, 1.644, 0, BLACK),
    )
    if not m.fine:
        stations = [stations[i] for i in (0, 2, 4, 6, 8)]
    side = 1 if x > 0 else -1
    count = 18 if m.fine else 10

    def ring(dx, z, r):
        points = []
        for i in range(count if r else 1):
            u, v = r * cos(i * tau / count), r * sin(i * tau / count)
            points.append((x + side * dx - .904 * u, 2.163 + .84 * v, z - side * .428 * u))
        return points

    _skin(m, ((colour, ring(dx, z, r)) for dx, z, r, colour in stations))


def _spinner(m, x):
    profile = (
        (2.328, .178, STEEL), (2.513, .178, STEEL), (2.555, .247, STEEL),
        (2.588, .279, ALLOY), (2.616, .288, NAVY), (2.696, .29, NAVY),
        (2.760, .277, NAVY), (2.815, .257, GOLD), (2.863, .233, NAVY),
        (2.924, .187, NAVY), (2.985, .130, NAVY), (3.027, .067, NAVY),
        (3.044, 0, NAVY),
    )
    if m.lod == 1:
        profile = [profile[i] for i in (0, 3, 5, 7, 9, 11, 12)]
    elif not m.near:
        profile = [profile[i] for i in (0, 5, 9, 12)]
    _housing(m, x, ((z, 2.03, r, r, paint) for z, r, paint in profile), (32, 16, 10)[m.lod])


def _blade(m, x, angle):
    """Sweep a pitched, flattened airfoil from the shaft to the swept, rounded yellow tip."""
    sections = (
        (.215, 0, .051, .042, 37), (.301, -.003, .064, .035, 35),
        (.418, -.009, .083, .027, 32), (.610, -.017, .102, .023, 28),
        (.848, -.021, .111, .019, 24), (1.075, -.015, .110, .017, 20),
        (1.272, .003, .101, .015, 17), (1.405, .031, .092, .014, 15),
        (1.485, .055, .085, .012, 13), (1.566, .087, .069, .011, 12),
        (1.621, .111, .045, .008, 11), (1.647, .128, 0, 0, 10),
    )
    if m.lod == 1:
        sections = [sections[i] for i in (0, 2, 4, 6, 8, 10, 11)]
    elif not m.near:
        sections = [sections[i] for i in (0, 4, 8, 11)]
    c, s = cos(angle), sin(angle)
    count = (10, 6, 4)[m.lod]

    def ring(r, sweep, chord, thick, pitch):
        a, b = cos(radians(pitch)), sin(radians(pitch))
        points = []
        for i in range(count if chord else 1):
            u, v = chord * cos(tau * i / count), thick * sin(tau * i / count)
            tangent = sweep + a * u - b * v
            points.append((x + r * c - tangent * s, 2.03 + r * s + tangent * c, 2.69 + b * u + a * v))
        return points

    _skin(m, ((GOLD if row[0] > 1.485 else BLACK, ring(*row)) for row in sections))


def engines(m):
    for x in (-3.48, 3.48):
        _nacelle(m, x)
        _spinner(m, x)
        if m.near:
            _fairing(m, x)
            _exhaust(m, x)
        parked = radians(20 if x > 0 else -29)
        for i in range(4):
            _blade(m, x, parked + tau * i / 4)

"""Faceted leaves, sea lavender and oxeye daisies for the forecourt and waiting room."""

from math import cos, sin, tau
from random import Random

from mathutils import Vector


def leaf(m, origin, angle, reach, height, width, colour, droop=.32):
    forward = Vector((cos(angle), sin(angle), 0))
    left = Vector((-sin(angle), cos(angle), 0))
    up = Vector((0, 0, 1))
    start = Vector(origin)
    mid = start + forward * reach * .48 + up * height * .8
    tip = start + forward * reach + up * height * (1 - droop)
    points = [start, mid - left * width, mid + up * (.31 * width), mid + left * width, tip]
    faces = [(0, 1, 2), (0, 2, 3), (2, 1, 4), (2, 4, 3)]
    m.part(colour, points, faces)


def bloom(m, start, end, radius, colour):
    m.rod("leaf", start, end, radius * .063, 5)
    x, y, z = end
    petals = [(radius * (.58 if i % 2 else 1), i * tau / 16) for i in range(16)]
    outline = [(x + r * cos(a), y + r * sin(a) * .68, z + r * sin(a) * .7 + r * .19) for r, a in petals]
    m.part(colour, [end, *outline], [(0, i + 1, (i + 1) % 16 + 1) for i in range(16)])
    m.rod("gold", (x, y + .003, z), (x, y - .007, z + .016), radius * .33, 7)


def blumenkasten(m):
    m.collision("Trough", (0, 0, .246), (1.491, .561, .492))
    m.box("petrol", (0, 0, .235), (1.456, .513, .47))
    if m.lod == 2:
        m.box("leaf", (0, 0, .62), (1.41, .47, .31))
        return
    m.box("shade", (0, 0, .471), (1.404, .48, .047))
    for s in (-1, 1):
        m.box("birch", (0, s * .261, .465), (1.52, .065, .064))
        m.box("birch", (s * .724, 0, .465), (.069, .51, .064))
    if not m.lod:
        for i in range(-8, 9):
            for s in (-1, 1):
                m.box("ridge", (i * .079, s * .261, .247), (.036, .029, .336))
        m.box("gold", (0, 0, .072), (1.468, .534, .023))
    rng = Random(21)
    for i in range(7):
        x, y = -.604 + .198 * i, rng.uniform(-.094, .08)
        for j in range(10 if not m.lod else 4):
            leaf(m, (x, y, .487), j * 2.4, rng.uniform(.097, .261), rng.uniform(.23, .53), .049,
                 ("bud", "pine", "leaf", "lime")[j % 4], droop=.16)
        if not m.lod:
            for j in range(3):
                end = (x + rng.uniform(-.112, .112), y + rng.uniform(-.165, .165), rng.uniform(.722, .989))
                bloom(m, (x, y, .478), end, rng.uniform(.045, .081), ("snow", "lilac", "sun")[i % 3])

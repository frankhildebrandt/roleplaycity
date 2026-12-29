"""Planked hulls from transverse stations, with roll and trim baked into the visible mesh."""

from math import cos, radians, sin

import numpy as np


def tilt(m, pitch=0, roll=0, rise=0):
    """Keep the contact boxes vertical. Only the boat leans or follows the slip."""
    a, b = radians(pitch), radians(roll)
    rx = np.array(((1, 0, 0), (0, cos(a), -sin(a)), (0, sin(a), cos(a))))
    ry = np.array(((cos(b), 0, sin(b)), (0, 1, 0), (-sin(b), 0, cos(b))))
    matrix = (rx @ ry).T
    for _, part in m.parts:
        part.positions[:] = part.positions @ matrix + (0, 0, rise)
        part.normals[:] = part.normals @ matrix


def shell(m, stations, planks, rail, deck=None, gaps=()):
    """Each strake runs between two (height, half-beam) fractions from keel to sheer."""
    def point(station, side, level):
        y, width, height = station
        h, beam = level
        return width*beam*side, y, height*h

    for j, (a, b) in enumerate(zip(stations, stations[1:])):
        bottom, keel, _ = planks[0]
        m.face(bottom, point(a, -1, keel), point(a, 1, keel), point(b, 1, keel), point(b, -1, keel))
        for side in (-1, 1):
            for i, (colour, lower, upper) in enumerate(planks):
                if (side, j, i) not in gaps:
                    m.face(colour, point(a, side, lower), point(b, side, lower),
                           point(b, side, upper), point(a, side, upper))
            m.beam(rail, point(a, side, (1, 1)), point(b, side, (1, 1)), .082, .103)
        if deck:
            m.face(deck, point(a, -1, (1, 1)), point(a, 1, (1, 1)),
                   point(b, 1, (1, 1)), point(b, -1, (1, 1)))
    for station in (stations[0], stations[-1]):
        for colour, lower, upper in planks:
            m.face(colour, point(station, -1, lower), point(station, 1, lower),
                   point(station, 1, upper), point(station, -1, upper))

"""Recessed window bays with unobstructed central sight lines and moving door clearance."""

from math import cos, pi, sin

import greenware as gw

from examples.cladding import open_box
from finishes import BRASS, CLADDING, FUND, HAVN, LIGHT, MILK, OAK, PINE, SEIDE, WIND


def arch(m, x):
    """A low elliptical fanlight set into a limestone spandrel."""
    steps = (32, 16, 8)[m.lod]
    curve = [(3.625 * cos(pi * i / steps), 2.31 + 0.63 * sin(pi * i / steps)) for i in range(steps + 1)]
    cap = curve[::-1] + [(3.625, 3.026), (-3.625, 3.026)]
    m.put(SEIDE.trim, gw.loft([cap], 0.235, axis="-y", at=(x, 0.422, 0)))
    for finish, y, depth, h in ((SEIDE.dark, 0.426, 0.262, 0.118), (SEIDE.accent, 0.167, 0.034, 0.042)):
        band = curve + [(u, z - h) for u, z in reversed(curve)]
        m.put(finish, gw.loft([band], depth, axis="-y", crease_deg=40, at=(x, y, 0)))
    if m.near:
        m.box(SEIDE.body, (x, 0.159, 2.928), (0.32, 0.171, 0.302))
        m.box(BRASS, (x, 0.062, 2.928), (0.12, 0.035, 0.12), turn=(0, 45, 0))


def post(m, design, x, y, z, width, depth, height):
    """Keep camera traces aligned with the narrow uprights."""
    at, size = (x, y, z), (width, depth, height)
    m.box(design.dark, at, size)
    m.solid(f"post_{x}", at, size)


def mullions(m, design, side):
    x = side * 5.625
    if design == SEIDE:
        arch(m, x)
        if m.near:
            for sign in (-1, 1):
                post(m, design, x + sign * 2.76, 0.288, 1.415, 0.061, 0.13, 2.44)
        return
    if not m.near:
        return
    if design == FUND:
        m.box(design.dark, (x, 0.288, 2.506), (7.25, 0.141, 0.083))
        for i in range(-4, 5):
            m.box(design.dark, (x + i * 0.725, 0.288, 2.777), (0.041, 0.103, 0.465))
        for dx in (-2.175, 2.175):
            post(m, design, x + dx, 0.288, 1.346, 0.09, 0.148, 2.25)
            m.box(design.accent, (x + dx, 0.204, 1.346), (0.03, 0.024, 2.25))
    if design == WIND:
        for sign in (-1, 1):
            m.box(OAK, (x + sign * 2.72, 0.244, 2.792), (1.824, 0.084, 0.138), turn=(0, -sign * 18, 0))
            post(m, design, x + sign * 2.08, 0.299, 1.404, 0.11, 0.12, 2.405)
            if m.fine:
                m.box(PINE, (x + sign * 2.08, 0.224, 1.404), (0.051, 0.036, 2.405))
    if design == HAVN:
        for edge in (-1, 1):
            post(m, design, x + edge * 3.336, 0.318, 1.62, 0.578, 0.218, 2.88)
            for i in range(4):
                m.box(design.trim, (x + edge * (3.117 + i * 0.14), 0.185, 1.62), (0.052, 0.102, 2.88))
            m.box(design.accent, (x + edge * 3.042, 0.187, 1.62), (0.031, 0.053, 2.88))


def window(m, design, side):
    """The low plinth blocks pedestrians without hiding merchandise at eye height."""
    x = side * 5.625
    m.box(design.dark, (x, 0.32, 0.11), (7.25, 0.29, 0.22))
    m.solid(f"sill_{side}", (x, 0.306, 0.126), (7.25, 0.342, 0.252))
    m.box(design.body, (x, 0.916, 3.123), (7.25, 1.38, 0.206))
    m.solid(f"bay_{side}", (x, 0.916, 3.123), (7.25, 1.38, 0.206))
    mullions(m, design, side)
    if not m.near:
        return
    m.box(design.trim, (x, 0.316, 0.221), (7.25, 0.326, 0.055))
    m.box(design.accent, (x, 0.169, 0.162), (7.245, 0.022, 0.034))
    m.box(design.dark, (x, 1.56, 2.98725), (7.25, 0.097, 0.0655))
    m.box(LIGHT, (x, 1.505, 3), (6.97, 0.036, 0.051))
    for sign in (-1, 1):
        m.box(design.dark, (x + sign * 3.58, 0.308, 1.626), (0.09, 0.221, 2.753))
        if m.fine:
            m.box(design.accent, (x + sign * 3.559, 0.192, 1.616), (0.034, 0.041, 2.73))
            m.box(design.trim, (x + sign * 3.576, 0.979, 2.94), (0.092, 1.215, 0.165))
    if m.fine:
        for u in (-2.88, -1.44, 0, 1.44, 2.88):
            m.box(design.body, (x + u, 0.171, 0.094), (1.384, 0.017, 0.086))


def pier(m, design, side, outer):
    x = side * (9.606 if outer else 1.75)
    width = 0.712 if outer else 0.5
    m.box(design.body, (9.5 * side if outer else x, 0.348, 1.512), (0.5, 0.264, 3.024))
    m.solid(f"pier_{side}_{outer}", (x, 0.327, 1.512), (width, 0.306, 3.024))
    if not m.near:
        return
    if design == SEIDE:
        m.disc(design.trim, (x, 0.338, 1.413), 0.16, 1.98, sides=18)
        for z, h in ((0.428, 0.077), (2.43, 0.116), (2.597, 0.046)):
            m.box(design.accent, (x, 0.272, z), (width - 0.028, 0.344, h))
    elif design == WIND:
        m.put(design.trim, open_box((width - 0.15, 0.04, 2.462), "-y", at=(x, 0.204, 1.518)))
        m.panel(CLADDING[design], (x, 0.184, 1.518), width - 0.15, 2.462, tiles=(0.24, 1))
    else:
        m.box(design.trim, (x, 0.204, 1.518), (width - 0.15, 0.04, 2.462))
    for z, h in ((0.164, 0.324), (2.913, 0.223)):
        m.box(design.dark, (x, 0.293, z), (width - 0.008, 0.37, h))
        m.box(design.accent, (x, 0.099, z + 0.018), (width - 0.019, 0.023, 0.056))
    if m.fine and design == FUND:
        for z in (0.53, 1.54, 2.54):
            for u in (-0.097, 0.097):
                m.disc(design.dark, (x + u, 0.178, z), 0.031, 0.024, "+y", 8)


def frontage(m, design):
    if m.near:
        m.box(MILK, (0, 0.2575, 2.838), (3, 0.451, 0.024))
        m.box(design.dark, (0, 0.318, 2.938), (3, 0.33, 0.176))
    else:
        m.box(design.dark, (0, 0.318, 2.926), (3, 0.33, 0.2))
    m.solid("entrance", (0, 0.235, 2.926), (3, 0.47, 0.2))
    m.put(design.body, open_box((19.5, 0.307, 0.974), "-y", "+x", "-x", at=(0, 0.324, 3.513)))
    lower = 3.097 if m.near else 3.026
    z, h = (lower + 3.976) / 2, 3.976 - lower
    m.panel(design.body, (0, 0.1705, z), 7.45, h)
    m.solid("fascia", (0, 0.24, 3.513), (19.98, 0.48, 0.974))
    for side in (-1, 1):
        pier(m, design, side, False)
        pier(m, design, side, True)
        window(m, design, side)
        m.panel(CLADDING[design], (side * 6.71725, 0.1705, z), 5.9845, h, tiles=(3, 0.42))
        if m.near:
            m.box(design.trim, (side * 1.555, 0.48575, 1.413), (0.11, 0.0115, 2.826))
    if m.near:
        m.box(design.dark, (0, 0.102, 3.048), (19.988, 0.167, 0.098))
        m.box(design.accent, (0, 0.016, 3.047), (19.989, 0.029, 0.046))
        m.box(design.accent, (0, 0.1155, 2.885), (3, 0.075, 0.07))

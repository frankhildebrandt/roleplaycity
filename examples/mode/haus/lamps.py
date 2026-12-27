"""Fixture origins coincide with the underside of their diffusers."""

from math import cos, sin, tau

import greenware as gw

from finishes import BRASS, BRONZE, FUND, HAVN, IRON, LIGHT, OAK, SEIDE, WIND


def spot(m):
    """Three small spots hang under the deep window head."""
    m.box(IRON, (0, 0, 0.13), (3.34, 0.083, 0.04))
    for x in (-1.5, 0, 1.5):
        m.disc(IRON, (x, 0, 0.07), 0.103, 0.119, sides=14)
        if m.near:
            m.disc(LIGHT, (x, 0, 0.009), 0.081, 0.018, sides=14)
        if m.fine:
            m.disc(BRASS, (x, 0, 0.021), 0.109, 0.019, sides=14)


def flush(m):
    m.disc(IRON, (0, 0, 0.069), 0.34, 0.062, sides=24)
    m.disc(LIGHT, (0, 0, 0.024), 0.307, 0.048, sides=24)
    if m.near:
        m.disc(BRASS, (0, 0, 0.045), 0.322, 0.018, sides=24)


def enamel(m):
    m.lathe(FUND.trim, (0, 0, 0), [(0.502, 0.02), (0.483, 0.087), (0.216, 0.254),
                                   (0.144, 0.331), (0.118, 0.393)], sides=24)
    m.disc(LIGHT, (0, 0, 0.015), 0.457, 0.03, sides=24)
    m.disc(IRON, (0, 0, 0.662), 0.019, 0.596, sides=8)
    if m.near:
        m.disc(FUND.dark, (0, 0, 0.03), 0.515, 0.034, sides=24)
        m.disc(FUND.dark, (0, 0, 0.417), 0.093, 0.134, sides=14)
    if m.fine:
        for i in range(8):
            angle = tau * i / 8
            m.rail(FUND.accent, [(r * cos(angle), r * sin(angle), h) for r, h in
                                 ((0.482, 0.089), (0.222, 0.256), (0.143, 0.331))], 0.007, sides=5)


def oak_bar(m):
    m.box(OAK, (0, 0, 0.113), (1.72, 0.313, 0.205), 0.022)
    m.box(LIGHT, (0, 0, 0.015), (1.537, 0.204, 0.03))
    for side in (-1, 1):
        m.disc(WIND.dark, (side * 0.621, 0, 0.575), 0.015, 0.77, sides=8)
        if m.near:
            m.box(WIND.dark, (side * 0.621, 0, 0.119), (0.094, 0.33, 0.218))
        if m.fine:
            m.box(WIND.accent, (0, side * 0.158, 0.065), (1.702, 0.01, 0.019))
            for x in (-0.621, 0.621):
                m.disc(BRASS, (x, side * 0.165, 0.127), 0.022, 0.016, "+y", 8)


def opal(m):
    m.oval(LIGHT, (0, 0, 0.288), (0.341, 0.341, 0.288), sides=24)
    m.disc(BRONZE, (0, 0, 0.727), 0.029, 0.466, sides=12)
    if m.near:
        m.disc(BRASS, (0, 0, 0.527), 0.183, 0.082, sides=20)
        m.disc(BRASS, (0, 0, 0.036), 0.114, 0.051, sides=16)
        m.lathe(BRONZE, (0, 0, 0), [(0.324, 0.276), (0.349, 0.276), (0.349, 0.296),
                                     (0.324, 0.296), (0.324, 0.276)], sides=24)


def diffuser(m, radius, height):
    """A downward-facing annulus under the bronze channel."""
    n = m.sides(32)
    points = [(r * cos(tau * i / n), r * sin(tau * i / n), height)
              for i in range(n) for r in (radius - 0.051, radius - 0.014)]
    faces = []
    for i in range(0, 2 * n, 2):
        j = (i + 2) % (2 * n)
        faces.extend(((i, j, i + 1), (i + 1, j, j + 1)))
    m.put(LIGHT, gw.mesh(points, faces))


def halo(m):
    for r, z in ((0.648, 0), (0.428, 0.197)):
        m.lathe(HAVN.accent, (0, 0, z), [(r - 0.066, 0), (r, 0), (r, 0.064),
                                         (r - 0.066, 0.064), (r - 0.066, 0)], sides=32)
        if m.near:
            diffuser(m, r, z - 0.003)
    if m.near:
        for i in range(3):
            angle = tau * i / 3
            m.rail(BRONZE, [(r * cos(angle), r * sin(angle), h)
                            for r, h in ((0.615, 0.059), (0.391, 0.229), (0.063, 0.928))], 0.008, sides=6)


def pendant(m, design):
    {FUND: enamel, WIND: oak_bar, SEIDE: opal, HAVN: halo}[design](m)
    if m.near and design == WIND:
        m.box(design.dark, (0, 0, 0.931), (1.44, 0.174, 0.058))
    elif m.near:
        m.disc(design.dark, (0, 0, 0.931), 0.153, 0.058, sides=16)

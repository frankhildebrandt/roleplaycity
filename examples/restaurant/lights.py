"""Opaque enamel reflectors and opaline glass. Light positions are set in Lua."""

from math import cos, sin, tau

from examples.glow import lamp
from colour import CHILLI, CREAM, GOLD, HONEY, INK, SALT, WINE


def pendel(m):
    """Lowest point is the shade's diffuser. The canopy is 1.44 m above it."""
    n = 40 if m.fine else 32
    m.disc(INK, (0, 0, 0.92), 0.016, 1.01, sides=10)
    m.disc(INK, (0, 0, 1.398), 0.132, 0.084, sides=16)
    m.lathe(CHILLI, (0, 0, 0), [(0.368, 0.11), (0.368, 0.144), (0.323, 0.18), (0.206, 0.323),
                                (0.088, 0.381), (0.088, 0.461)], sides=n)
    m.oval(lamp(CREAM), (0, 0, 0.094), (0.296, 0.296, 0.094), sides=24)
    if m.near:
        m.disc(GOLD, (0, 0, 0.111), 0.375, 0.034, sides=n)
        m.disc(GOLD, (0, 0, 0.483), 0.074, 0.131, sides=16)
        if m.fine:
            m.disc(WINE, (0, 0, 0.161), 0.352, 0.017, sides=n)
            for i in range(12):
                a = tau * i / 12
                m.disc(HONEY, (0.106 * cos(a), 0.106 * sin(a), 0.382), 0.009, 0.012, sides=6)


def laterne(m):
    """A brass-caged bulkhead light, back facing +Y."""
    m.disc(INK, (0, 0, 0.391), 0.168, 0.083, "+y", 24)
    m.box(INK, (0, -0.158, 0.489), (0.07, 0.332, 0.069))
    m.lathe(GOLD, (0, -0.326, 0), [(0.066, 0), (0.155, 0.069), (0.161, 0.127)], sides=20)
    m.oval(lamp(CREAM), (0, -0.326, 0.286), (0.138, 0.138, 0.217), sides=16)
    m.lathe(INK, (0, -0.326, 0), [(0.197, 0.456), (0.194, 0.49), (0.088, 0.558), (0.063, 0.643)], sides=20)
    if m.near:
        m.disc(GOLD, (0, -0.326, 0.447), 0.167, 0.036)
        for i in range(6):
            a = tau * i / 6
            m.disc(GOLD, (0.144 * cos(a), -0.326 + 0.144 * sin(a), 0.28), 0.009, 0.37, sides=6)
        if m.fine:
            m.disc(SALT, (0, -0.326, 0.289), 0.139, 0.029)
            m.oval(GOLD, (0, -0.326, 0.665), (0.062, 0.062, 0.051), sides=10)


def waermelampe(m):
    m.disc(INK, (0, 0, 0.256), 0.017, 0.323, sides=10)
    m.lathe(GOLD, (0, 0, 0), [(0.173, 0.015), (0.169, 0.035), (0.092, 0.19), (0.041, 0.218)],
            sides=32 if m.fine else 20)
    if m.near:
        m.disc(INK, (0, 0, 0.235), 0.042, 0.054, sides=18 if m.fine else 12)
        m.oval(lamp(CREAM), (0, 0, 0.027), (0.15, 0.15, 0.027), sides=22 if m.fine else 14)

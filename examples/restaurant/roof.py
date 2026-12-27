"""Three pitched roofs, shipyard cladding, round attic windows and gutters."""

from math import atan2, degrees, hypot

import greenware as gw

from colour import CREAM, DENIM, GOLD, INK, NAVY, PEACH, RUST, SLATE, WINE
from examples.cladding import open_box
from surfaces import standing_seams


def porthole(m, x, y, z, face=-1):
    m.disc(CREAM, (x, y, z), 0.635, 0.2, "+y", 32)
    m.disc(INK, (x, y + face * 0.11, z), 0.515, 0.084, "+y", 32)
    if m.near:
        m.disc(SLATE, (x, y + face * 0.17, z), 0.461, 0.055, "+y", 32)
        m.box(CREAM, (x, y + face * 0.21, z), (0.067, 0.055, 0.938))
        m.box(CREAM, (x, y + face * 0.21, z), (0.938, 0.055, 0.067))
    if m.fine:
        m.box(GOLD, (x, y + face * 0.228, z), (0.104, 0.064, 0.104), 0.022)


def joint(m, x, z):
    """Cover the bargeboard joint with a brass-pinned diamond."""
    m.box(CREAM, (x, -0.75, z), (0.245, 0.052, 0.245), turn=(0, 45, 0))
    if m.fine:
        m.disc(GOLD, (x, -0.778, z), 0.061, 0.023, "+y", 12)


def gable(m, x, rise):
    centre = x == 0
    base = 4.07
    m.put(RUST if centre else DENIM,
          gw.loft([[(-2.6, 0), (2.6, 0), (0, rise)]], 14.19, axis="-y", at=(x, 13.95, base)))
    if m.fine:
        for i in range(-11, 12):
            dx = 0.214 * i
            h = max(0.01, rise * (1 - abs(dx) / 2.6) - 0.095)
            for y in (-0.255, 13.96):
                m.box(WINE if centre else NAVY, (x + dx, y, base + h / 2), (0.033, 0.045, h))
    if not centre:
        porthole(m, x, -0.318, 4.976)
    if m.near:
        porthole(m, x, 14.05, 4.976, 1)
        joint(m, x, base + rise + 0.03)
    for sign in (-1, 1):
        angle = degrees(atan2(rise, 2.6)) * sign
        length = hypot(2.6, rise)
        cx, cz = x + sign * 1.3, base + rise / 2
        at, size = (cx, 6.85, cz + 0.082), (length + 0.16, 14.95, 0.144)
        m.box(CREAM, (cx, -0.642, cz + 0.015), (length + 0.21, 0.19, 0.228), turn=(0, angle, 0))
        if m.near:
            m.put(NAVY, open_box(size, "+z", at=at, turn=(0, angle, 0)))
            m.box(CREAM, (cx, 14.35, cz + 0.015), (length + 0.21, 0.19, 0.228), turn=(0, angle, 0))
            top = (cx + sign * rise * 0.072 / length, 6.85, at[2] + 2.6 * 0.072 / length)
            m.panel(standing_seams, top, size[0], size[1], (-90, angle, 0), (2.5, 1))
        else:
            m.box(NAVY, at, size, turn=(0, angle, 0))
        if m.fine:
            m.box(PEACH if centre else INK, (cx, -0.745, cz + 0.045),
                  (length + 0.19, 0.031, 0.048), turn=(0, angle, 0))
    m.box(INK, (x, 6.84, base + rise + 0.183), (0.214, 15.13, 0.169), 0.033)


def roof(m):
    for x in (-5.2, 0, 5.2):
        gable(m, x, 3.04 if x == 0 else 2.35)
    if m.near:
        for x in (-2.6, 2.6):
            joint(m, x, 4.103)
        for x in (-7.81, -2.6, 2.6, 7.81):
            m.box(INK, (x, 6.89, 4.061), (0.163, 14.95, 0.168))
        for x in (-7.93, 7.93):
            m.disc(INK, (x, 13.58, 2.01), 0.081, 4.02, sides=10)
        m.box(RUST, (-3.83, 12.24, 5.68), (0.76, 1.04, 2.02))
        m.box(CREAM, (-3.83, 12.24, 6.77), (0.92, 1.2, 0.16))
        m.box(INK, (-3.83, 12.24, 6.89), (0.66, 0.91, 0.095))

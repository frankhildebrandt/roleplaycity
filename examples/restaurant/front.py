"""Street furniture and removable storefront joinery."""

from math import atan2, cos, degrees, hypot, pi, sin

import greenware as gw

from colour import CEDAR, CHILLI, COCOA, CORAL, CREAM, GOLD, HONEY, INK, NUT, OAK, WINE
from examples.cladding import open_box
from prints import badge, fascia, seascape, special


def schild(m):
    m.put(INK, open_box((5.18, 0.16, 0.98), at=(0, 0, 0.49), window=(4.93, 0.9)))
    m.panel(fascia, (0, -0.08, 0.49), 4.93, 0.9)
    if m.near:
        for sign in (-1, 1):
            m.box(NUT, (sign * 1.94, 0.141, 0.516), (0.141, 0.15, 0.562))
            m.box(GOLD, (0, -0.088, 0.49 + sign * 0.457), (5.14, 0.034, 0.028))
            m.box(GOLD, (sign * 2.533, -0.088, 0.49), (0.027, 0.034, 0.95))
            if m.fine:
                for z in (0.034, 0.94):
                    m.disc(HONEY, (sign * 2.536, -0.124, z), 0.044, 0.049, "+y", 12)


def wappen(m):
    m.disc(CREAM, (0, 0, 0.849), 0.849, 0.152, "+y", 48)
    if m.near:
        m.disc(GOLD, (0, -0.088, 0.849), 0.805, 0.058, "+y", 48)
    m.panel(badge, (0, -0.121, 0.849), 1.53, 1.53, circle=True)


def markise(m):
    """The wall bracket sits at Y=0, the lowest scallop at Z=0."""
    width, length = 4.81, 1.49
    angle = degrees(atan2(0.56, length))
    run = hypot(0.56, length)
    m.box(WINE, (0, 0, 0.91), (width + 0.12, 0.164, 0.176), 0.02)
    if not m.near:
        m.box(CHILLI, (0, -length / 2, 0.60), (width, run, 0.074), turn=(angle, 0, 0))
        m.box(CHILLI, (0, -length, 0.16), (width, 0.065, 0.32))
        return
    for i in range(-6, 7):
        x, colour = i * 0.37, CREAM if i % 2 else CHILLI
        m.box(colour, (x, -length / 2, 0.6), (0.37, run, 0.041), turn=(angle, 0, 0))
        steps = 8 if m.fine else 3
        points = [(-0.185 * cos(j * pi / steps), 0.15 - 0.15 * sin(j * pi / steps)) for j in range(steps + 1)]
        shape = gw.loft([points + [(0.185, 0.328), (-0.185, 0.328)]], 0.036,
                        axis="-y", at=(x, -length + 0.012, 0))
        m.put(colour, shape)
        if m.fine:
            m.rail(HONEY, [(x + u, -length - 0.027, v + 0.019) for u, v in points], 0.008, sides=5)
    m.disc(INK, (0, -length + 0.076, 0.284), 0.042, 4.93, "+x")
    for x in (-2.28, 2.28):
        m.rail(INK, [(x, 0, 0.085), (x, -length + 0.084, 0.284), (x, 0, 0.81)], 0.023)
        m.box(GOLD, (x, 0, 0.48), (0.08, 0.056, 0.86))


def tuerfluegel(m):
    """Upright double-sided leaf, ready to be placed open on either jamb."""
    m.box(CHILLI, (0, 0, 0.338), (1.13, 0.097, 0.676))
    for sign in (-1, 1):
        m.box(CHILLI, (sign * 0.5, 0, 1.33), (0.13, 0.124, 2.66))
        m.box(WINE, (0, sign * 0.055, 0.338), (0.837, 0.035, 0.467))
        if m.near:
            m.box(CORAL, (0, sign * 0.084, 0.338), (0.776, 0.024, 0.405), 0.01)
            m.box(GOLD, (0, sign * 0.083, 0.069), (1.12, 0.016, 0.096))
            m.rail(GOLD, [(0.435, sign * 0.06, 0.912), (0.435, sign * 0.154, 0.912),
                          (0.435, sign * 0.154, 1.47), (0.435, sign * 0.06, 1.47)], 0.024, bend=0.035)
    for z in (0.705, 2.16, 2.59):
        m.box(CHILLI, (0, 0, z), (1.13, 0.113, 0.137))
    m.solid("leaf", (0, 0, 1.33), (1.13, 0.145, 2.66))


def tafel(m):
    for sign in (-1, 1):
        m.box(NUT, (sign * 0.429, 0, 0.703), (0.081, 0.11, 1.406), 0.012)
        m.box(CEDAR, (sign * 0.429, 0.255, 0.671), (0.078, 0.079, 1.367), turn=(18, 0, 0))
        if m.fine:
            m.disc(GOLD, (sign * 0.429, -0.065, 1.26), 0.024, 0.042, "+y")
            m.box(GOLD, (sign * 0.429, 0.12, 0.6), (0.023, 0.34, 0.028))
    m.box(NUT, (0, 0, 0.828), (0.857, 0.082, 1.12))
    m.panel(special, (0, -0.048, 0.828), 0.755, 1.037)
    if m.near:
        for z in (0.26, 1.392):
            m.box(OAK, (0, -0.002, z), (0.935, 0.121, 0.082), 0.01)
    m.solid("easel", (0, 0.18, 0.704), (0.921, 0.524, 1.408))


def bild(m):
    m.box(COCOA, (0, 0, 0.818), (1.335, 0.084, 1.636), 0.015)
    if m.near:
        m.box(GOLD, (0, -0.044, 0.818), (1.259, 0.023, 1.556))
        m.put(CREAM, open_box((1.236, 0.024, 1.536), at=(0, -0.056, 0.818), window=(1.094, 1.398)))
    m.panel(seascape, (0, -0.068, 0.818), 1.094, 1.398)

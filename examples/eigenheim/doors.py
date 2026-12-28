"""Front door models park on their centre line. The recessed handles clear the pocket skins."""

from math import cos, pi, sin

from finishes import BRASS, CHALK, FOG, GOLD, GREEN, INK, LINEN, ONYX, SAGE, SKY, WALNUT, WOOD, oak


def country_gate(m):
    """A bottle-green Frisian door with a brass mail slot and fan of divided lights."""
    at, size = (0, 0, 1.18), (1.594, .104, 2.36)
    m.box(GREEN, at, size, .014)
    m.solid("leaf", at, size)
    for side in (-1, 1):
        m.box(CHALK, (0, side*.061, 1.747), (1.121, .018, .887))
        m.box(INK, (0, side*.078, 1.747), (1.057, .016, .821))
        if m.near:
            for i in (-1, 0, 1):
                m.box("#386F62", (.432*i, side*.067, .535), (.395, .03, .756), .014)
                m.box(GREEN, (.432*i, side*.094, .535), (.313, .024, .67), .009)
                for j in (-1, 1):
                    m.box(SKY, (.34*i, side*.09, 1.747+j*.196), (.309, .008, .355))
            m.box(BRASS, (0, side*.074, 1.082), (.486, .044, .111), .012)
            m.box(INK, (0, side*.103, 1.089), (.399, .014, .048))
            m.box(BRASS, (.623, side*.071, 1.098), (.103, .038, .278), .012)
            m.oval(GOLD, (.623, side*.124, 1.15), (.059, .062, .06))
        if m.fine:
            m.box(GOLD, (0, side*.058, .059), (1.525, .012, .083))
            for i in range(8):
                angle = pi*i/4
                m.box(CHALK, (.17*sin(angle), side*.103, 1.747+.17*cos(angle)),
                      (.022, .018, .241), turn=(0, 45*i, 0))
            m.disc(GOLD, (0, side*.128, 1.747), .06, .041, "+y", 16)


def villa_gate(m):
    at, size = (0, 0, 1.34), (1.114, .112, 2.68)
    m.solid("leaf", at, size)
    m.framed(ONYX, at, size, oak, (.978, 2.528), .01, both=True, tiles=(.74, 1.31))
    for side in (-1, 1):
        m.box(INK, (.414, side*.075, 1.34), (.083, .038, 2.572))
        if m.near:
            m.rail(BRASS, [(.414, side*.092, .76), (.414, side*.156, .76),
                           (.414, side*.156, 1.74), (.414, side*.092, 1.74)], .022, .03)
        if m.fine:
            for i in range(6):
                m.box(WALNUT, (-.46+i*.051, side*.067, 1.34), (.024, .022, 2.51))


def pocket(m, villa):
    at, size = (0, 0, 1.151), (1.20, .078, 2.302)
    m.solid("leaf", at, size)
    if villa:
        m.framed(WALNUT, at, size, oak, (1.132, 2.19), .011, both=True, tiles=(.71, 1.32))
    else:
        m.box(CHALK, at, size, .009)
    for side in (-1, 1):
        if not villa:
            for z, h in ((.548, .747), (1.637, 1.067)):
                m.box(FOG, (.026, side*.049, z), (.836, .02, h), .008)
                if m.near:
                    m.box(LINEN, (.026, side*.065, z), (.768, .012, h-.064))
        if m.near:
            m.box(INK if villa else GREEN, (-.472, side*.047, 1.118), (.084, .016, .309), .007)
            m.box(GOLD, (-.472, side*.063, 1.118), (.038, .016, .255), .007)
        if m.fine:
            if villa:
                for i in range(4):
                    m.box(WOOD, (.296+.069*i, side*.048, 1.16), (.042, .018, 2.171))
            else:
                for i in range(4):
                    m.box(SAGE, (.026, side*.075, 1.73+.056*(i-1.5)), (.47, .008, .022))

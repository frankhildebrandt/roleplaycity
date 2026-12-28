"""Warm opal glass, a cane basket and a low shielded path light."""

from math import cos, sin, tau

from finishes import BRASS, GOLD, HONEY, INK, LAMP, OAK, ONYX, WALNUT


def opal(m):
    m.disc(INK, (0, 0, -.024), .238, .048, sides=24)
    m.lathe(LAMP, (0, 0, 0), [(0, -.188), (.158, -.166), (.214, -.128), (.224, -.053)], 24)
    if m.near:
        m.disc(BRASS, (0, 0, -.052), .246, .022, sides=24)


def wicker(m):
    """Hang from the top of the cord. Cane bands wrap a translucent-looking core."""
    m.disc(WALNUT, (0, 0, -.034), .099, .068, sides=14)
    m.disc(INK, (0, 0, -.258), .013, .38, sides=8)
    m.lathe(LAMP, (0, 0, 0), [(0, -.811), (.252, -.811), (.409, -.67), (.324, -.507),
                               (.105, -.432), (0, -.432)], 28)
    if m.near:
        for z, r in ((-.797, .289), (-.677, .42), (-.496, .308), (-.45, .172)):
            m.disc(OAK, (0, 0, z), r, .024, sides=26)
        count = 18 if m.fine else 8
        for i in range(count):
            c, s = cos(tau*i/count), sin(tau*i/count)
            path = [(r*c, r*s, h) for r, h in ((.096, -.419), (.337, -.505), (.428, -.672), (.265, -.814))]
            m.rail(HONEY if i % 3 else OAK, path, .013, sides=5)


def pendant(m):
    m.disc(BRASS, (0, 0, -.028), .118, .056, sides=14)
    m.disc(ONYX, (0, 0, -.521), .012, .93, sides=8)
    m.disc(BRASS, (0, 0, -1.087), .063, .202, sides=16)
    m.oval(LAMP, (0, 0, -1.29), (.155, .155, .179), sides=18)
    if m.near:
        m.lathe(INK, (0, 0, 0), [(.285, -1.31), (.292, -1.26), (.189, -1.113),
                                  (.097, -1.087), (.07, -1.045), (0, -1.045)], 26)
        m.disc(GOLD, (0, 0, -1.302), .288, .019, sides=26)


def lantern(m):
    m.solid("base", (0, 0, .396), (.19, .19, .792))
    m.box(ONYX, (0, 0, .272), (.187, .187, .544), .012)
    m.box(LAMP, (0, 0, .656), (.157, .157, .224), .012)
    m.box(INK, (0, 0, .795), (.232, .232, .054), .011)
    if m.near:
        for side in (-1, 1):
            m.box(OAK, (side*.098, 0, .434), (.023, .074, .664))
            if m.fine:
                m.box(BRASS, (0, side*.098, .302), (.047, .012, .411))

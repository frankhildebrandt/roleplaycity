"""Warm opal glass, a cane basket and a low shielded path light."""

from math import cos, sin, tau

from finishes import BRASS, GOLD, HONEY, INK, LAMP, OAK, ONYX, WALNUT


def rim(m, colour, radius, height, sides):
    """Leave the diffuser visible through the bottom of the shade."""
    outer, inner = radius+.009, radius-.013
    profile = [(inner, -.007), (outer, -.007), (outer, .007), (inner, .007), (inner, -.007)]
    m.lathe(colour, (0, 0, height), profile, sides)


def opal(m):
    m.disc(INK, (0, 0, -.024), .238, .048, sides=40)
    dome = [(0, -.188), (.115, -.18), (.171, -.165), (.205, -.144), (.22, -.119), (.224, -.053)]
    m.lathe(LAMP, (0, 0, 0), dome if m.fine else dome[::2]+dome[-1:], 48)
    if m.near:
        m.disc(BRASS, (0, 0, -.052), .246, .022, sides=48)


def wicker(m):
    """Bend each cane around the diffuser, following the profile at both levels."""
    m.disc(WALNUT, (0, 0, -.034), .099, .068, sides=24)
    m.disc(INK, (0, 0, -.258), .013, .38, sides=8)
    curve = [(.251, -.811), (.332, -.782), (.389, -.735), (.409, -.67),
             (.392, -.596), (.324, -.507), (.227, -.46), (.105, -.432)]
    if not m.fine:
        curve = [curve[i] for i in (0, 3, 5, 7)]
    m.lathe(LAMP, (0, 0, 0), [(0, -.811), *curve, (0, -.432)], 44)
    if m.near:
        bands = [curve[i] for i in (0, 3, 5, 7)] if m.fine else curve
        rim(m, OAK, *bands[0], 40)
        for r, z in bands[1:]:
            m.disc(OAK, (0, 0, z), r+.009, .015, sides=40)
        count = 18 if m.fine else 8
        for i in range(count):
            c, s = cos(tau*i/count), sin(tau*i/count)
            path = [((r+.01)*c, (r+.01)*s, h) for r, h in curve]
            m.rail(HONEY if i % 3 else OAK, path, .009, sides=5)


def pendant(m):
    m.disc(BRASS, (0, 0, -.028), .118, .056, sides=28)
    m.disc(ONYX, (0, 0, -.521), .012, .93, sides=8)
    m.disc(BRASS, (0, 0, -1.087), .063, .202, sides=20)
    m.lathe(LAMP, (0, 0, 0), [(.155*sin(i*tau/24), -1.29-.179*cos(i*tau/24))
                              for i in range(0, 13, (1, 2, 4)[m.lod])], 28)
    dome = [(.285, -1.31), (.292, -1.26), (.281, -1.218), (.248, -1.164),
            (.189, -1.113), (.097, -1.087), (.07, -1.045), (0, -1.045)]
    m.lathe(INK, (0, 0, 0), dome if m.fine else [dome[i] for i in (0, 1, 4, 6, 7)], 44)
    if m.near:
        rim(m, GOLD, .287, -1.302, 44)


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

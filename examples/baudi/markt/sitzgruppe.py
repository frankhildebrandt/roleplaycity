"""Birch café furniture with enamel legs and a shared carpenters' table."""

from math import cos, radians, sin

from printshop import BIRCH, DARK, DEEP, GOLD, OAK, PETROL, WALNUT, wood


def stuhl(m):
    m.solid("stuhl", (0, .45, -.012), (.494, .9, .522))
    m.box(OAK, (0, .402, .002), (.466, .052, .444), top=wood())
    m.profile(PETROL, (0, .428, .013), ((0, .213), (.031, .224), (.058, .203)), 16, stretch=(1.09, .973))
    for s in (-1, 1):
        for d in (-1, 1):
            m.bar(DEEP, (s * .207, .036, d * .203), (s * .152, .394, d * .144), .023, 8)
            m.disc(DARK, (s * .207, .022, d * .203), .026, .044, 8)
        m.bar(DEEP, (s * .185, .404, -.166), (s * .204, .809, -.218), .022)
    m.box(BIRCH, (0, .789, -.221), (.502, .206, .057), front=wood(), back=wood())
    if m.lod == 0:
        for x in (-.208, .208):
            m.bar(GOLD, (x, .791, -.253), (x, .791, -.184), .019, 8)
        m.box(PETROL, (0, .796, -.188), (.342, .128, .039))


def bistro(m):
    m.solid("tisch", (0, .386, 0), (1, .772, 1))
    m.profile(DEEP, (0, 0, 0), ((0, .329), (.055, .301), (.09, .132), (.127, .079)), 20)
    m.disc(PETROL, (0, .404, 0), .071, .59, 14)
    m.disc(OAK, (0, .73, 0), .534, .084, 28, top=wood())
    if m.lod < 2:
        for y in (.16, .645):
            m.disc(GOLD, (0, y, 0), .078, .041, 16)
        m.disc(BIRCH, (0, .739, 0), .536, .036, 28)
    if not m.lod:
        m.disc(WALNUT, (0, .681, 0), .306, .035, 18)
        for i in range(4):
            angle = radians(90 * i + 45)
            m.disc(OAK, (.368 * cos(angle), .772, .368 * sin(angle)), .012, .003, 8)


def stammtisch(m):
    m.solid("tafel", (0, .386, 0), (2.593, .772, 1.114))
    m.box(OAK, (0, .719, 0), (2.593, .106, 1.114), top=wood(), front=wood(OAK))
    for x in (-.921, .921):
        m.box(DEEP, (x, .044, 0), (.136, .088, .928))
        for s in (-1, 1):
            with m.frame((x, .359, .268 * s), pitch=-s * 15):
                m.box(PETROL, (0, 0, 0), (.104, .641, .106))
            if m.lod < 2:
                m.box(GOLD, (x, .098, .339 * s), (.117, .067, .141))
    if m.lod < 2:
        m.box(DEEP, (0, .538, 0), (1.944, .134, .164))
        if not m.lod:
            for z in (-.274, 0, .274):
                m.box(WALNUT, (0, .772, z), (2.572, .002, .005))

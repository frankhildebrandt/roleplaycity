"""Unbadged exhibition vehicle. Origin between the axles, tyres tangent to Z=0."""

from karosserie import body, cabin
from raeder import wheels


def nose(m):
    m.slab("ink", (0, -2.046, .495), (.907, .241, .045), .108, (90, 0, 0))
    m.slab("silver", (0, -1.984, .324), (1.535, .265, .086), .127)
    if m.lod == 1:
        for i in range(-3, 4):
            m.panel("silver", (i*.112, -2.088, .51), .029, .152)
        m.box("cream", (0, -2.107, .402), (.397, .029, .082))
    if not m.lod:
        for i in range(-5, 6):
            m.box("steel", (i*.071, -2.071, .508), (.013, .013, .154))
        m.box("ink", (0, -2.088, .412), (.427, .038, .103))
        m.box("cream", (0, -2.112, .412), (.393, .014, .078))
        for i in (-1, 1):
            m.box("navy", (i*.115, -2.122, .412), (.103, .009, .021))
    sides = 32 if not m.lod else 20
    for s in (-1, 1):
        m.disc("ink", (.61*s, -2.007, .606), .145, .122, "-y", sides)
        m.disc("cream", (.61*s, -2.068, .606), .118, .031, "-y", sides)
        if not m.lod:
            m.disc("silver", (.61*s, -2.084, .606), .088, .009, "-y", sides)
            m.disc("white", (.61*s, -2.097, .606), .069, .027, "-y", sides)
            m.box("gold", (s*.612, -2.046, .423), (.163, .045, .045), .009)
            m.rail("peach", [(s*.49, -1.906, .807), (s*.536, -1.56, .861),
                             (s*.573, -1.062, .906)], .011)


def trim(m):
    m.slab("silver", (0, 1.947, .326), (1.606, .272, .092), .123)
    m.box("ink", (0, 2.035, .593), (1.285, .084, .214), .035)
    for s in (-1, 1):
        m.box("poppy", (s*.499, 2.079, .599), (.255, .038, .141), .018)
        m.box("lemon", (s*.499, 2.096, .607), (.157, .012, .029))
        m.box("navy", (s*.873, 0, .251), (.049, 1.625, .095))
        if not m.lod:
            m.box("cream", (s*.891, 0, .298), (.022, 1.628, .026))
            m.box("wine", (s*.868, .431, .798), (.036, .188, .05), .01)
            m.box("chrome", (s*.894, .431, .803), (.027, .174, .03), .007)
            m.box("gold", (s*.892, -1.69, .538), (.016, .131, .043), .006)
            for y in (-.717, .617):
                m.rail("poppy", [(s*.875, y, .319), (s*.891, y, .617),
                                 (s*.87, y, .853), (s*.825, y, .914)], .006)
    if not m.lod:
        m.box("white", (0, 2.079, .566), (.41, .02, .10), .009)
        m.box("navy", (0, 2.094, .566), (.228, .011, .018))
        m.rail("ink", [(0, 1.789, .917), (.45, 1.701, 1.025)], .012)


def kuestenwagen(m):
    body(m)
    cabin(m)
    wheels(m)
    nose(m)
    if m.lod < 2:
        trim(m)
    m.solid("rumpf", (0, 0, .469), (1.827, 4.089, .938))
    m.solid("kabine", (0, .377, 1.21), (1.527, 2.169, .544))

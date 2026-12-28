"""A parked step-through island bicycle. The wheel planes run parallel to the street."""

from math import cos, pi, sin, tau

import greenware as gw
from greenware.geom import profile_circle

from finishes import ASH, BRASS, CHERRY, GOLD, INK, MILK, OAK, SEA, TEAL, TIN, WALNUT


def wheel(m, x):
    n = (28, 16, 10)[m.lod]

    def ring(paint, radius, thickness):
        path = [(x+radius*cos(i*tau/n), 0, .35+radius*sin(i*tau/n)) for i in range(n)]
        m.put(paint, gw.sweep(profile_circle(thickness, sides=6 if m.fine else 4), path, closed=True))

    ring(INK, .325, .025)
    m.disc(TEAL, (x, 0, .35), .044, .132, "+y", 12)
    if not m.near:
        return
    ring(TIN, .296, .009)
    start = .24 if x < 0 else .428
    guard = [(x+.375*cos(a), 0, .35+.375*sin(a)) for a in [start+.169*i for i in range(16)]]
    m.rail(SEA, guard, .023, sides=6)
    count = 8 if m.fine else 4
    for i in range(count):
        a = i*pi/count
        u, v = .294*cos(a), .294*sin(a)
        m.rail(TIN, [(x-u, -.017, .35-v), (x+u, .017, .35+v)], .0048, sides=5)


def basket(m):
    m.box(OAK, (.644, 0, .844), (.268, .348, .211), .018)
    m.box(WALNUT, (.644, 0, .954), (.286, .367, .024), .009)
    if m.near:
        m.box(INK, (.644, 0, .968), (.234, .318, .009))
        for i in range(4):
            m.box(ASH, (.644, 0, .771+i*.044), (.274, .354, .012))
        if m.fine:
            for s in (-1, 1):
                for i in range(4):
                    m.box(ASH, (.554+i*.06, s*.181, .841), (.014, .012, .194))


def bicycle(m):
    for x in (-.545, .545):
        wheel(m, x)
    m.solid("frame", (0, 0, .477), (1.746, .323, .954))
    m.rail(TEAL, [(-.545, -.063, .35), (-.102, -.06, .316), (.158, -.02, .38), (.381, 0, .787)],
           .027, .08, sides=7)
    m.rail(TEAL, [(-.545, .061, .35), (-.245, .039, .747), (-.102, .006, .316)], .022, .027)
    m.rail(SEA, [(-.233, 0, .703), (-.069, 0, .513), (.219, 0, .531), (.37, 0, .811)], .021, .119)
    m.rail(TEAL, [(.545, -.052, .35), (.456, -.048, .572), (.348, 0, .922)], .023, .076)
    m.rail(TIN, [(.366, 0, .861), (.31, 0, 1.046), (.434, 0, 1.092)], .018, .031)
    m.rail(INK, [(-.233, 0, .673), (-.294, 0, .912)], .018)
    m.oval(CHERRY, (-.262, 0, .919), (.147, .098, .051), turn=(0, 4, 0), sides=12)
    m.rail(TIN, [(.317, -.248, 1.07), (.434, -.133, 1.092), (.434, .133, 1.092),
                 (.317, .248, 1.07)], .017, .067)
    m.rail(INK, [(-.111, 0, .274), (-.254, -.201, .006)], .013)
    m.disc(INK, (-.102, -.065, .316), .103, .044, "+y", 16)
    basket(m)
    if not m.near:
        return
    m.box(TEAL, (-.608, 0, .765), (.412, .155, .033), .009)
    m.box(CHERRY, (-.824, 0, .749), (.027, .079, .055))
    m.disc(BRASS, (.512, 0, .675), .041, .063, "+x", 12)
    m.disc(MILK, (.551, 0, .675), .033, .017, "+x", 12)
    for s in (-1, 1):
        m.rail(TIN, [(-.545, .065*s, .35), (-.726, .065*s, .749)], .008)
        m.rail(WALNUT, [(.318, .248*s, 1.07), (.247, .276*s, 1.078)], .026)
        m.box(INK, (-.102+.138*s, -.134*s, .316+.04*s), (.081, .107, .026))
        m.rail(TIN, [(-.102, -.087*s, .316), (-.102+.138*s, -.087*s, .316+.04*s)], .012)
    if m.fine:
        m.disc(GOLD, (.32, -.213, 1.117), .029, .042, sides=12)
        for z in (.283, .397):
            m.rail(INK, [(-.545, -.061, .35+(z-.34)*.56), (-.102, -.068, z)], .009)

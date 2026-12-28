"""A parked step-through island bike with a shopping basket and a rear carrier."""

from math import cos, sin, tau

import greenware as gw

from finishes import ASH, BRASS, CHESTNUT, DARK, INK, LENS, MILK, OAK, RUST, TEAL, ZINC

ENAMEL = "#279B92"
TYRE = "#273035"


def wheel(m, x):
    hub = (x, 0, .34)
    count = (24, 14, 9)[m.lod]
    turn = (90, 0, 0)
    tyre = [(.293, -.019), (.293, .019), (.334, .019), (.34, 0), (.334, -.019)]
    m.put(TYRE, gw.revolve(tyre, sides=count, at=hub, turn=turn))
    if not m.near:
        return
    m.disc(INK, hub, .031, .151, "+y", 10)
    path = [(.36, -.031), (.36, .031), (.371, .031), (.371, -.031)]
    m.put(ENAMEL, gw.revolve(path, sides=count, angle=154, at=hub, turn=turn))
    if m.fine:
        rim = [(.277, -.013), (.277, .013), (.293, .013), (.293, -.013)]
        m.put(MILK, gw.revolve(rim, sides=count, at=hub, turn=turn))
    for i in range(12 if m.fine else 6):
        a = i*tau/(12 if m.fine else 6)
        start = (x+.025*cos(a), .024*(-1)**i, .34+.025*sin(a))
        end = (x+.295*cos(a), 0, .34+.295*sin(a))
        m.rail(ZINC, [start, end], .004, sides=5)


def basket(m):
    m.box(OAK, (.625, 0, .869), (.31, .383, .219), .021)
    if not m.near:
        return
    m.box(ASH, (.625, 0, .984), (.329, .402, .021))
    m.box(DARK, (.625, 0, .996), (.297, .366, .006))
    if m.fine:
        for i in range(5):
            m.box(ASH, (.625, 0, .781+i*.041), (.314, .387, .013))
        for side in (-1, 1):
            for x in (.524, .726):
                m.box(CHESTNUT, (x, .193*side, .868), (.02, .014, .22))
        m.box(MILK, (.621, .05, 1.048), (.114, .176, .158), .01, (12, -9, 0))
        m.box(RUST, (.621, .035, 1.065), (.117, .182, .034), 0, (12, -9, 0))
        m.oval("#678143", (.626, -.099, 1.017), (.113, .09, .084), sides=6)
        m.disc(INK, (.825, 0, .937), .059, .081, "+x", 12)
        m.disc(LENS, (.866, 0, .937), .047, .012, "+x", 12)


def bike(m):
    m.solid("frame", (0, 0, .537), (1.789, .395, 1.074))
    crank = (-.064, 0, .301)
    for sign in (-1, 1):
        wheel(m, sign*.56)
    m.rail(ENAMEL, [crank, (.188, 0, .416), (.415, 0, .789)], .034)
    m.rail(TEAL, [crank, (-.214, 0, .886)], .023)
    m.rail(ZINC, [(.435, 0, .759), (.331, 0, 1.086)], .022)
    m.rail(ZINC, [(.199, -.297, 1.144), (.336, -.148, 1.086), (.336, .148, 1.086),
                  (.199, .297, 1.144)], .02, sides=6)
    m.oval(CHESTNUT, (-.196, 0, .901), (.155, .112, .046), (0, 4, 0), 8)
    m.box(INK, (.447, 0, .807), (.149, .069, .058))
    basket(m)
    for sign in ((-1, 1) if m.near else (0,)):
        y = sign*.049
        rear = (-.56, y, .34)
        m.rail(ENAMEL, [crank, rear, (-.177, 0, .739)], .017, sides=6)
        m.rail(ENAMEL, [(.56, y, .34), (.419, 0, .831)], .019, sides=6)
    if not m.near:
        return
    m.disc(TEAL, crank, .099, .154, "+y", 16)
    m.box(INK, (-.589, 0, .774), (.41, .167, .029))
    m.rail(INK, [(-.089, -.062, .284), (-.247, -.241, .011)], .015, sides=6)
    for sign in (-1, 1):
        m.rail(CHESTNUT, [(.239, sign*.253, 1.128), (.153, sign*.344, 1.16)], .029, sides=6)
        m.rail(INK, [(-.56, sign*.062, .34), (-.717, sign*.079, .767)], .009, sides=5)
        x, y = -.064+sign*.136, sign*.091
        m.rail(ZINC, [(-.064, y, .301), (x, y, .301)], .015, sides=6)
        m.box(TYRE, (x, y*1.52, .296), (.056, .098, .025))
    if m.fine:
        m.rail(ENAMEL, [(-.119, 0, .52), (.121, 0, .535), (.375, 0, .799)], .015)
        m.box(RUST, (-.801, 0, .752), (.032, .086, .055), .006)
        m.oval(BRASS, (.295, -.208, 1.145), (.033, .035, .031), sides=6)
        for z, end in ((.395, .365), (.209, .318)):
            m.rail(INK, [(-.064, -.061, z), (-.56, -.061, end)], .009, sides=5)

"""Two parked Dutch bicycles facing +X and an independent three-bay wheel rack."""

from functools import cache
from math import cos, sin, tau

import greenware as gw
import numpy as np
from greenware.geom import profile_circle
from PIL import Image, ImageDraw

from examples.tontechnik.finishes import front

from .finishes import (BRASS, CEDAR, CREAM, HONEY, IRON, LEATHER, MINT, NAVY,
                       OAK, POPPY, RED, RUBBER, SILVER, TEAL, WHITE, ZINC, willow, wood)
from .wheels import AXLE, RADIUS, transmission, wheel


def frame(m, paint, red):
    m.rail(paint, [(-.103, 0, .296), (-.238, 0, .794)], .021)
    m.rail(paint, [(.41, 0, .705), (.341, 0, .927)], .025)
    if red:
        m.rail(paint, [(-.103, 0, .296), (.398, 0, .743)], .024)
        for s in (-1, 1):
            m.rail(paint, [(-AXLE, s*.041, RADIUS), (-.21, s*.025, .613),
                           (.356, s*.012, .879)], .012, .13)
    else:
        m.rail(paint, [(-.135, 0, .417), (.083, 0, .386), (.226, 0, .514),
                       (.393, 0, .764)], .03, .115)
        m.rail(paint, [(-.17, 0, .551), (.047, 0, .497), (.205, 0, .607),
                       (.364, 0, .854)], .013, .12)
    for s in (-1, 1):
        m.rail(paint, [(-.226, s*.013, .747), (-AXLE, s*.041, RADIUS),
                       (-.103, s*.021, .296)], .012, .02)
        m.rail(paint, [(AXLE, s*.043, RADIUS), (.491, s*.046, .44),
                       (.409, s*.033, .707), (.394, 0, .752)], .015, .048)
    m.rail(ZINC, [(-.234, 0, .763), (-.264, 0, .88)], .014)
    if m.fine:
        m.rail(BRASS, [(-.23, 0, .76), (-.237, 0, .791)], .024)
        for x, z in ((.395, .75), (.352, .891)):
            m.rail(CREAM, [(x, 0, z), (x-.004, 0, z+.013)], .0265)
        m.rail(IRON, [(-.2, .034, .308), (-.323, .195, .012)], .009)
        m.box(RUBBER, (-.323, .195, .009), (.056, .038, .018), .005)


def cockpit(m, red):
    grip = RUBBER if red else LEATHER
    m.rail(SILVER, [(.346, 0, .911), (.307, 0, 1.034), (.391, 0, 1.048)], .016, .027)
    m.rail(SILVER, [(.254, -.255, 1.113), (.376, -.176, 1.114), (.399, -.082, 1.047),
                    (.399, .082, 1.047), (.376, .176, 1.114), (.254, .255, 1.113)], .012, .054)
    for s in (-1, 1):
        m.rail(grip, [(.287, s*.23, 1.113), (.175, s*.30, 1.111)], .019)
        if m.fine:
            m.rail(BRASS, [(.288, s*.229, 1.113), (.277, s*.236, 1.113)], .020)
            m.rail(ZINC, [(.30, s*.222, 1.114), (.318, s*.257, 1.10),
                          (.226, s*.30, 1.089)], .006, .014)
            m.rail(RUBBER, [(.316, s*.25, 1.10), (.43, s*.198, .953), (.382, s*.09, .861),
                            (.422, s*.036, .699)], .003, .072, 5)
    if m.fine:
        m.disc(IRON, (.31, -.21, 1.125), .026, .016, sides=14)
        m.oval(BRASS, (.31, -.21, 1.14), (.027, .027, .021), sides=12)
        m.disc(IRON, (.31, -.21, 1.16), .006, .008, sides=8)
        m.rail(IRON, [(.641, 0, .817), (.781, 0, .784), (.817, 0, .737)], .007, .016)
        m.put(IRON, gw.revolve([(.013, 0), (.036, .015), (.047, .041), (.047, .084)],
                               sides=16, axis="+x", at=(.776, 0, .743)))
        m.disc(SILVER, (.864, 0, .743), .05, .016, "+x")
        m.oval(CREAM, (.872, 0, .743), (.014, .042, .042), sides=14)


def carrier(m, red):
    """Join the rear rack to both dropouts, clear of the chain case and mudguard."""
    m.rail(IRON, [(-.236, 0, .721), (-.343, 0, .772), (-.828, 0, .772)], .009, .036)
    for s in (-1, 1):
        y = s*.066
        m.rail(IRON, [(-.318, y, .772), (-AXLE, s*.046, RADIUS), (-.775, y, .772)], .008, .016)
        m.rail(ZINC, [(-.31, 0, .762), (-.334, y, .779),
                      (-.824, y, .779), (-.844, 0, .78)], .009, .025)
    if m.fine:
        for i in range(5):
            m.disc(ZINC, (-.398-i*.092, 0, .778), .006, .132, "+y", 8)
        for y in (-.033, .033):
            m.rail(LEATHER, [(-.41, y, .775), (-.464, y, .796), (-.756, y, .796),
                             (-.794, y, .771)], .007, .014, 5)
        m.box(POPPY, (-.846, 0, .755), (.016, .083, .032), .005)
    if red:
        m.slab(NAVY, (-.617, .127, .611), (.326, .108, .305), .028)
        m.slab("#345E73", (-.617, .133, .738), (.339, .126, .099), .027)
        if m.fine:
            for x in (-.709, -.525):
                m.rail(LEATHER, [(x, .056, .772), (x, .122, .797), (x, .201, .773),
                                 (x, .186, .571)], .013, .018, 6)
                m.box(BRASS, (x, .198, .654), (.046, .016, .038), .004)
                m.box(LEATHER, (x, .207, .654), (.026, .005, .021))
    seat = [(-.393, -.072), (-.355, -.096), (-.292, -.093), (-.21, -.042),
            (-.13, -.027), (-.118, 0), (-.13, .027), (-.21, .042),
            (-.292, .093), (-.355, .096), (-.393, .072), (-.408, 0)]
    rings = [[(-.265+(x+.265)*a, y*b) for x, y in seat]
             for a, b in ((.93, .78), (1, 1), (.99, .98), (.93, .80), (.77, .44))]
    m.put(LEATHER, gw.loft(rings if m.fine else rings[::2], .056, at=(0, 0, .876), crease_deg=63))
    if m.fine:
        for s in (-1, 1):
            m.rail(IRON, [(-.171, s*.009, .885), (-.265, s*.018, .857),
                          (-.36, s*.05, .844), (-.36, s*.05, .88)], .007, .017)
            m.disc(ZINC, (-.36, s*.05, .857), .012, .036, sides=8)
            for i in range(3):
                m.disc(BRASS, (-.36, s*.05, .848+i*.011), .017, .006, sides=8)
            m.disc(BRASS, (-.332, s*.094, .898), .006, .01, "+y", 8)


def basket(m, red):
    for s in (-1, 1):
        m.rail(IRON, [(AXLE, s*.047, RADIUS), (.685, s*.066, .797),
                      (.408, s*.026, .805)], .007, .014)
    if red:
        m.box(CEDAR, (.605, 0, .817), (.279, .39, .03), .006)
        for s in (-1, 1):
            for t in (-1, 1):
                m.box(CEDAR, (.605+t*.112, s*.17, .923), (.03, .03, .204))
            for i in range(3):
                z = .861+i*.073
                m.box(wood(HONEY, i), (.605, s*.195, z), (.295, .02, .057), .004)
                m.box(wood(OAK, i), (.605+s*.137, 0, z), (.019, .37, .057), .004)
                if m.fine:
                    for x in (.493, .717):
                        m.disc(IRON, (x, s*.206, z), .005, .004, "+y", 6)
    else:
        profile = [(0, 0), (.115, 0), (.15, .214), (.149, .228), (.136, .23),
                   (.105, .02), (0, .02)]
        basket = m.put(willow(), gw.revolve(profile, sides=m.sides(28), at=(.61, 0, .809)))
        basket.positions[:, 1] *= 1.36
        basket.normals[:, 1] /= 1.36
        basket.normals /= np.linalg.norm(basket.normals, axis=1, keepdims=True)
        if m.fine:
            for z, r in ((.819, .116), (1.034, .15)):
                ring = [(.61+r*cos(tau*i/28), r*1.36*sin(tau*i/28), z) for i in range(28)]
                m.put(HONEY, gw.sweep(profile_circle(.008, sides=6), ring, closed=True, crease_deg=70))
            for s in (-1, 1):
                m.rail(LEATHER, [(.411, s*.023, .806), (.412, s*.058, .973),
                                 (.479, s*.075, 1.024)], .01, .012, 6)
                m.disc(BRASS, (.471, s*.075, 1.024), .012, .012, "+x", 8)


def distant(m, paint, red):
    """Keep the triangular opening, tyre holes, carrier, handlebar and basket at street distance."""
    for width, path in (
        (.026, [(-AXLE, 0, RADIUS), (-.103, 0, .296), (-.265, 0, .902)]),
        (.022, [(-AXLE, 0, RADIUS), (-.235, 0, .782)]),
        (.028, [(-.195 if red else -.14, 0, .603 if red else .418), (.39, 0, .82)]),
        (.024, [(AXLE, 0, RADIUS), (.337, 0, 1.09)]),
    ):
        m.put(paint, gw.sweep(profile_circle(width, sides=3), path))
    for x in (-AXLE, AXLE):
        m.put(ZINC, gw.sweep(profile_circle(.009, sides=3), [(x-.306, 0, RADIUS), (x+.306, 0, RADIUS)]))
    m.box(LEATHER, (-.263, 0, .902), (.282, .172, .052))
    m.box(ZINC, (.319, 0, 1.092), (.055, .605, .042))
    m.box(willow() if not red else wood(OAK), (.61, 0, .923), (.286, .389, .228))
    m.box(IRON, (-.535, 0, .776), (.61, .135, .028))
    m.box(IRON, (.427, 0, .814), (.14, .065, .038))


def bicycle(m, red):
    paint = RED if red else MINT
    m.solid("frame", (0, 0, .428), (1.814, .219, .856))
    m.solid("basket", (.472, 0, .983), (.582, .468, .32))
    for x in (-AXLE, AXLE):
        wheel(m, x, paint)
    if not m.near:
        distant(m, paint, red)
        return
    frame(m, paint, red)
    cockpit(m, red)
    carrier(m, red)
    basket(m, red)
    transmission(m, paint if red else TEAL)


@cache
def rack_badge():
    image = Image.new("RGB", (192, 64), NAVY)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((2, 2, 189, 61), 10, outline=WHITE, width=3)
    for x in (72, 120):
        d.ellipse((x-16, 23, x+16, 55), outline=WHITE, width=3)
    d.line([(72, 39), (94, 39), (111, 21), (83, 21), (72, 39)], WHITE, 3)
    d.line([(94, 39), (82, 15), (76, 15), (88, 15)], WHITE, 3)
    d.line([(120, 39), (109, 13), (117, 13)], WHITE, 3)
    for x in (12, 176):
        d.ellipse((x, 30, x+4, 34), SILVER)
    return image


def rack(m):
    """Park a bike at local z=.86 and yaw=90, with its front wheel between the hoops."""
    m.solid("rack", (0, 0, .212), (2.34, .46, .424))
    for s in (-1, 1):
        spans = [(-1.1725, 1.1725)]
        if s < 0:
            spans = [(-1.1725, -.816), (-.744, -.036), (.036, .744), (.816, 1.1725)]
        for a, b in spans:
            m.box(IRON, ((a+b)/2, s*.204, .052), (b-a, .066, .062), .007)
        if m.near:
            for x in (-.39, .39):
                tag = m.box(ZINC, (x, s*.236, .052), (.165, .01, .055), .003)
                front(m, tag, rack_badge(), rear=s>0)
        for x in (-1.12, 1.12):
            m.box(ZINC, (x, s*.204, .012), (.117, .092, .024), .005)
            if m.fine:
                m.disc(SILVER, (x, s*.204, .087), .013, .011, sides=6)
    for x in (-.78, 0, .78):
        if not m.near:
            for s in (-1, 1):
                u = x+s*.063
                path = [(u, -.204, .079), (u, -.106, .418), (u, .112, .418), (u, .204, .079)]
                m.put(ZINC, gw.sweep(profile_circle(.022, sides=3), path))
            continue
        for s in (-1, 1):
            u = x+s*.063
            m.rail(ZINC, [(u, -.204, .078), (u, -.127, .426),
                          (u, .112, .426), (u, .204, .078)], .016, .077)
            if m.fine:
                m.rail(TEAL, [(u, -.183, .175), (u, -.149, .327)], .019)
                m.rail(TEAL, [(u, .178, .176), (u, .142, .312)], .019)
                for t in (-1, 1):
                    m.disc(SILVER, (u, t*.2, .087), .021, .018, sides=10)
        m.disc(WHITE, (x, .108, .389), .014, .148, "+x", 10)

"""Door leaves, drop lights and the bronze-and-terrazzo compass in the main aisle."""

from math import cos, sin, tau

import greenware as gw

from examples.glow import lamp
from material import BRASS, BRONZE, CREAM, DEEP, GOLD, INK, LINEN, MINT, OPAL, TEAL, TIDE, WALNUT, walnut
from schrift import seal


def schiebetuer(m):
    """Opaque pocket door. The single collider follows the leaf into its wall pocket."""
    m.wall("blatt", WALNUT, (0, 0, 1.211), (1.32, .098, 2.422))
    if not m.near:
        return
    for side in (-1, 1):
        m.box(TEAL, (0, side*.05, 1.211), (1.208, .013, 2.288))
        m.box(DEEP, (0, side*.059, .161), (1.217, .018, .168))
        m.box(BRASS, (0, side*.061, 1.201), (1.205, .019, .025))
        m.box(INK, (-.502, side*.062, 1.009), (.105, .02, .324), .009)
        m.box(BRASS, (-.503, side*.082, 1.015), (.032, .03, .269), .011)
        if m.fine:
            m.trim(BRASS, (0, side*.064, 1.748), 1.074, .936, .017, .024)
            for i in range(-5, 6):
                m.box(TIDE, (i*.082, side*.058, 1.749), (.027, .015, .841))
            for z in (.879, 1.15):
                m.disc(BRONZE, (-.503, side*.073, z), .025, .049, "+y", 8)
            m.panel(walnut, (.057, side*.058, .718), .813, .642, (0, 0, 180 if side > 0 else 0))


def leuchte(m):
    """Schoolhouse opal glass with stepped tiers and a suspended brass cap."""
    m.disc(BRASS, (0, 0, .6), .021, .436, sides=12)
    m.disc(DEEP, (0, 0, .797), .118, .046, sides=12)
    if not m.near:
        m.oval(OPAL, (0, 0, .215), (.343, .343, .215), sides=28)
        return
    m.lathe(lamp(LINEN), (0, 0, 0), [(.07, 0), (.177, .027), (.24, .085), (.242, .132),
                                (.309, .167), (.327, .221), (.321, .279),
                                (.235, .317), (.181, .383), (.106, .407)], sides=20)
    m.disc(BRASS, (0, 0, .287), .331, .023, sides=20)
    m.disc(DEEP, (0, 0, .41), .159, .046, sides=16)
    if m.fine:
        m.disc(GOLD, (0, 0, .139), .248, .012, sides=20)
        m.disc(BRASS, (0, 0, .446), .091, .037, sides=12)
        m.disc(BRONZE, (0, 0, .766), .061, .031, sides=12)
        m.disc(CREAM, (0, 0, .01), .107, .019, sides=12)


def intarsie(m):
    """Set the salon seal inside a radial brass floor inlay."""
    m.disc(DEEP, (0, 0, .002), 1.086, .004, sides=64)
    if not m.near:
        return
    m.panel(seal, (0, 0, .005), 1.565, 1.565, (-90, 0, 0), circle=True)
    for r, w, finish in ((1.046, .016, BRASS), (.842, .009, MINT)):
        m.lathe(finish, (0, 0, .003), [(r, 0), (r, .003), (r-w, .003), (r-w, 0)], sides=64)
    if m.fine:
        for i in range(48):
            a = i*tau/48
            radius = .072 if i % 3 == 0 else .024
            points = [(.938, -.023), (.938+radius, 0), (.938, .023), (.938-radius, 0)]
            mesh = [(x*cos(a)-y*sin(a), x*sin(a)+y*cos(a), .005) for x, y in points]
            m.put(GOLD if i % 3 == 0 else TEAL, gw.mesh(mesh, [(0, 1, 2), (0, 2, 3)]))

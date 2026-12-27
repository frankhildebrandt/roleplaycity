"""Loose fruit, empty slatted crates and a two-level oak display table."""

import greenware as gw

from model import BEECH, BLUE, BRASS, NAVY, NUT, OAK, WOOD


def stand(m):
    for x in (-1.005, 1.005):
        for y in (-.277, .277):
            m.box(WOOD, (x, y, .373), (.101, .093, .746))
            m.box(NAVY, (x, y, .042), (.115, .101, .082), "detail")
    m.box(OAK, (0, 0, .166), (2.16, .683, .056))
    m.box(BLUE, (0, 0, .668), (2.233, .71, .162))
    m.box(BEECH, (0, 0, .773), (2.274, .765, .054))
    for side in (-1, 1):
        m.box(BRASS, (0, side * .355, .719), (2.215, .021, .021), "detail")
        for i in range(-4, 5):
            m.box(OAK, (.244 * i, side * .359, .639), (.229, .018, .096), "fine")
    for x in (-.718, 0, .718):
        m.box(WOOD, (x, 0, .798), (.006, .747, .006), "fine")
    m.solid("obststand", (0, 0, .4), (2.274, .765, .8))


def crate(m):
    m.box(WOOD, (0, 0, .013), (.66, .442, .026))
    for side in (-1, 1):
        for end in (-1, 1):
            x, y = side * .298, end * .194
            m.box(OAK, (x, y, .085), (.035, .037, .145), "detail")
            for z in (.055, .123):
                m.disc(NUT, (x, end * .229, z), .006, .005, "fine", "y", 6)
        for z, colour in ((.049, OAK), (.119, BEECH)):
            m.box(colour, (0, side * .218, z), (.665, .021, .054), "detail")
            m.box(colour, (side * .324, 0, z), (.019, .423, .054), "detail")
        m.box(NUT, (side * .336, 0, .119), (.005, .153, .026), "fine", edge=.002)
    m.box(OAK, (0, 0, .083), (.662, .442, .117), "far")


def fruit(m, skin, profile, height, leaves):
    m.lathe(skin, (0, 0, 0), profile, "fine", sides=9)
    m.oval(skin, (0, 0, height / 2), (.051, .051, height / 2), "mid", sides=5)
    m.box(skin, (0, 0, height / 2), (.083, .083, height * .92), "far")
    if leaves:
        m.tube(NUT, [(0, 0, height - .014), (.008, 0, height + .014)], .003, "fine", sides=5)
        points = [(.005, 0, height + .006), (.021, -.012, height + .016),
                  (.044, 0, height + .015), (.021, .012, height + .016)]
        m.add("#619541", gw.mesh(points, [(0, 1, 2), (0, 2, 3)], two_sided=True), group="fine")
    else:
        m.disc("#759140", (0, 0, height), .009, .004, "fine", sides=7)


def apple(m):
    fruit(m, "#DE3F32", [(.018, 0), (.04, .011), (.057, .05), (.053, .081),
                         (.031, .098), (.011, .091)], .098, True)


def pear(m):
    fruit(m, "#B9CF46", [(.02, 0), (.047, .013), (.055, .044), (.043, .075),
                         (.024, .106), (.016, .129)], .129, True)


def orange(m):
    fruit(m, "#FF931D", [(.017, 0), (.045, .018), (.056, .054), (.046, .088),
                         (.018, .106)], .106, False)

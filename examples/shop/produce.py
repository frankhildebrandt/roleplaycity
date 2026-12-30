"""Loose fruit, empty slatted crates and a two-level oak display table."""

import greenware as gw

from finishes import grain, peel
from model import BEECH, BLUE, BRASS, NAVY, NUT, OAK, WOOD


def stand(m):
    m.paint("planks", grain(BEECH))
    m.paint("oak", grain(OAK))
    for x in (-1.005, 1.005):
        for y in (-.277, .277):
            m.box(WOOD, (x, y, .373), (.101, .093, .746))
            m.box(NAVY, (x, y, .042), (.115, .101, .082), "detail")
    m.eased("oak", (0, 0, .166), (2.16, .683, .056), .008)
    m.box(BLUE, (0, 0, .668), (2.233, .71, .162))
    m.eased("planks", (0, 0, .773), (2.274, .765, .054), .009)
    for side in (-1, 1):
        m.box(BRASS, (0, side * .355, .719), (2.215, .021, .021), "detail")
        for i in range(-4, 5):
            m.box("oak", (.244 * i, side * .359, .639), (.229, .018, .096), "fine")
    for x in (-.718, 0, .718):
        m.box(WOOD, (x, 0, .798), (.006, .747, .006), "fine")
    m.solid("obststand", (0, 0, .4), (2.274, .765, .8))


def crate(m):
    m.paint("oak", grain(OAK))
    m.paint("beech", grain(BEECH))
    m.paint("base", grain(WOOD))
    m.box("base", (0, 0, .013), (.66, .442, .026))
    for side in (-1, 1):
        for end in (-1, 1):
            x, y = side * .298, end * .194
            m.box(OAK, (x, y, .085), (.035, .037, .145), "detail")
            for z in (.055, .123):
                m.disc(NUT, (x, end * .229, z), .006, .005, "fine", "y", 6)
        for z, colour in ((.049, "oak"), (.119, "beech")):
            m.box(colour, (0, side * .218, z), (.665, .021, .054), "detail")
            m.box(colour, (side * .324, 0, z), (.019, .415, .054), "detail")
        m.box(NUT, (side * .334, 0, .119), (.004, .145, .025), "fine")
        for y in (-.072, .072):
            m.disc(NUT, (side * .334, y, .119), .0125, .004, "fine", "x", 10)
    m.box(OAK, (0, 0, .083), (.662, .454, .117), "far")


def fruit(m, skin, blush, profile, height, leaves):
    m.paint("peel", peel(skin, blush, 165 if leaves else 640))
    m.lathe("peel", (0, 0, 0), profile, "fine", sides=16)
    widest = max(profile)
    m.lathe(skin, (0, 0, 0), [profile[0], widest, profile[-2]], "mid", sides=6)
    m.lathe(skin, (0, 0, 0), [(0, 0), widest, (0, height)], "far", sides=6)
    if leaves:
        m.tube(NUT, [(0, 0, height - .014), (.002, 0, height + .003),
                     (.01, 0, height + .017)], .003, "fine", sides=6)
        points = [(.005, 0, height + .007), (.021, -.012, height + .014),
                  (.044, 0, height + .01), (.021, .012, height + .014), (.023, 0, height + .019)]
        m.add("#619541", gw.mesh(points, [(0, 1, 4), (1, 2, 4), (4, 3, 0), (2, 3, 4)],
                                 two_sided=True), group="fine")
    else:
        m.lathe("#759140", (0, 0, 0), [(.011, height - .002), (.006, height + .001),
                                       (.003, height + .004)], "fine", sides=9)


def apple(m):
    fruit(m, "#DE3F32", "#FA853E", [(.018, 0), (.036, .007), (.049, .024), (.057, .05),
          (.056, .071), (.047, .09), (.031, .098), (.011, .091), (0, .088)], .098, True)


def pear(m):
    fruit(m, "#B9CF46", "#F8B642", [(.019, 0), (.042, .009), (.052, .023), (.055, .044),
          (.043, .075), (.029, .097), (.023, .119), (.016, .129), (0, .126)], .129, True)


def orange(m):
    fruit(m, "#FA871B", "#FFB432", [(.016, 0), (.036, .011), (.051, .031), (.056, .054),
          (.051, .076), (.037, .095), (.018, .106), (0, .104)], .106, False)

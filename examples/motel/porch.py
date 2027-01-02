"""Covered gallery and fittings, shared by reception and rooms."""

from math import cos, sin, tau

import finishes
import surfaces
from examples.cladding import open_box
from palette import (BRASS, BRONZE, CEDAR, CORAL, GLASS, GOLD, HONEY, INK, LIT, NAVY, PEACH,
                     PETROL, RUST, SEA, SHELL, WALNUT, WHITE)


def fascia(m, colour, y, z, depth, height):
    """Keep the full six-metre run. Recess just the end caps behind the roof edge."""
    m.put(colour, open_box((6, depth, height), "-x", "+x", at=(0, y, z)))
    for side in (-1, 1):
        m.print(colour, (2.98*side, y, z), depth, height, (0, 0, side*90))


def gallery(m):
    m.box(WALNUT, (0, -1.263, -.021), (6, 2.326, .062), last=1, top=surfaces.deck)
    m.box(WALNUT, (0, -1.263, -.021), (6, 2.326, .062), first=2)
    m.box(OAK_EDGE, (0, -2.396, .013), (6, .077, .006), last=1)
    m.box(SHELL, (0, -1.304, 2.803), (6, 2.39, .108), turn=(9, 0, 0))
    m.box(PETROL, (0, -1.304, 2.895), (6, 2.46, .072), turn=(9, 0, 0))
    m.solid("vordach", (0, -1.302, 2.793), (6, 2.45, .297))
    fascia(m, CORAL, -2.508, 2.589, .117, .234)
    m.box(SHELL, (0, -2.534, 2.478), (6, .137, .055), last=1)
    fascia(m, NAVY, -2.528, 2.738, .162, .064)
    m.box(WHITE, (0, -2.197, 2.515), (5.84, .184, .21))
    for i in range(10):
        x = i*.6-2.7
        m.box(HONEY, (x, -1.25, 2.714), (.087, 2.234, .116), last=1, turn=(9, 0, 0))
        m.box(MINT_EDGE, (x, -1.304, 2.943), (.036, 2.46, .025), last=0, turn=(9, 0, 0))
    for i in range(15):
        m.box(PEACH, (i*.4-2.8, -2.568, 2.602), (.202, .009, .176), last=0)


OAK_EDGE = "#DEA365"
MINT_EDGE = "#62B1A5"


def column(m):
    m.box(SHELL, (0, 0, 1.275), (.16, .16, 2.55), .012)
    m.solid("pfosten", (0, 0, 1.26), (.19, .19, 2.52))
    for z, w, h, color in ((.21, .22, .42, PETROL), (.055, .255, .11, NAVY),
                           (.419, .246, .067, BRASS), (2.38, .268, .079, PETROL)):
        m.box(color, (0, 0, z), (w, w, h), .012, 1)
    m.box(HONEY, (0, .925, 2.697), (.137, 2.344, .138), .009, 1, (9, 0, 0))
    m.box(WHITE, (0, .318, 2.31), (.108, .948, .122), .014, 1, (40, 0, 0))
    m.box(SEA, (0, -.083, 1.42), (.056, .013, 1.826), last=0)
    for z in (.72, 2.11):
        m.disk(BRASS, (0, -.093, z), .026, .024, "y", 10, 0)


def door(m):
    """The hinge axis is the origin. A ninety-degree yaw parks the leaf inside the room."""
    m.box(RUST, (.602, 0, 1.144), (1.204, .081, 2.288), .017)
    m.solid("blatt", (.602, 0, 1.144), (1.204, .092, 2.288))
    for face in (-1, 1):
        m.box(CORAL, (.602, .04*face, 1.163), (1.146, .037, 2.182), .009)
        m.box(RUST, (.602, .056*face, .534), (.88, .024, .665), last=1)
        for i in range(5):
            m.box(PEACH, (.26+i*.171, .069*face, .534), (.154, .021, .593), .007, 0)
        for z, r, color in ((.061, .343, BRONZE), (.074, .312, BRASS), (.087, .265, NAVY),
                            (.093, .219, GLASS)):
            m.disk(color, (.602, z*face, 1.627), r, .022, "y", 24, 1 if r < .32 else 2)
        for i in range(8):
            m.disk(GOLD, (.602+.286*cos(tau*i/8), .089*face, 1.627+.286*sin(tau*i/8)),
                   .014, .012, "y", 6, 0)
        m.box(BRONZE, (1.052, .075*face, 1.033), (.098, .032, .265), .012, 1)
        m.disk(BRASS, (1.052, .114*face, 1.067), .034, .094, "y", 10, 1)
        m.box(GOLD, (.988, .158*face, 1.067), (.187, .039, .05), .01, 1)
        m.disk(INK, (1.052, .093*face, .97), .014, .014, "y", 8, 0)
    for h in (.28, 1.12, 2.01):
        m.disk(BRASS, (0, 0, h), .044, .218, sides=10, last=1)


def mat(m, artwork=surfaces.welcome):
    m.box(CEDAR, (0, 0, .0085), (1.09, .526, .017), .004, top=artwork)
    for z in (-.251, .251):
        m.box(WALNUT, (0, z, .017), (1.048, .014, .005), last=0)
    for x in (-.533, .533):
        m.box(WALNUT, (x, 0, .017), (.018, .519, .005), last=1)


def lantern(m):
    """Wall datum at the mounting plate. The glass centre sits 19 cm out."""
    m.disk(NAVY, (0, -.025, 0), .104, .05, "y", 16)
    m.tube(BRONZE, [(0, -.018, 0), (0, -.192, 0)], .046, 1)
    m.lathe(INK, (0, -.19, 0), [(.15, .076), (.16, .103), (.14, .127),
                                 (.072, .166), (.042, .209)], 16)
    m.disk(LIT, (0, -.19, -.04), .106, .246, sides=16)
    m.oval(GOLD, (0, -.19, -.15), (.106, .106, .067), last=1)
    for z in (.082, -.139):
        m.disk(BRASS, (0, -.19, z), .123, .024, sides=16, last=1)
    for i in range(6):
        x = .109*cos(i*tau/6)
        y = -.19+.109*sin(i*tau/6)
        m.disk(INK, (x, y, -.027), .008, .238, sides=6, last=0)


def bench(m):
    """Two-person slatted sea-front bench. Seat surface 0.47 m above ground."""
    for side in (-1, 1):
        x = side*.659
        m.tube(NAVY, [(x, -.256, .026), (x, -.192, .392), (x, .205, .392),
                      (x, .253, .026)], .034, 1, .049, 12)
        m.tube(NAVY, [(x, .178, .303), (x, .325, .925)], .033, 1)
        m.tube(PETROL, [(x, -.181, .387), (x, -.181, .652), (x, .249, .652)],
               .028, 0, .078, 12)
        for y in (-.256, .253):
            m.disk(INK, (x, y, .026), .048, .052, sides=16, last=0)
    for i in range(4):
        m.box(finishes.BIRCH, (0, -.227+i*.131, .448), (1.745, .119, .044), .009, 1)
    for i in range(3):
        m.box(CORAL if i == 2 else finishes.BIRCH, (0, .19+i*.034, .574+i*.144),
              (1.745, .051, .133), .011, 1, (-13, 0, 0))
        for x in (-.662, .662):
            m.disk(BRASS, (x, .158+i*.034, .574+i*.144), .012, .012, "y", 12, 0)
    m.box(HONEY, (0, -.03, .4), (1.745, .51, .14), first=2)
    m.box(CORAL, (0, .22, .715), (1.745, .07, .42), first=2)
    for x in (-.652, .652):
        m.box(NAVY, (x, 0, .194), (.084, .39, .388), first=2)
    m.solid("bank", (0, .014, .463), (1.735, .59, .926))

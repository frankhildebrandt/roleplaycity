"""Open walk-in bathroom. The partition uses the same facade datum as the guest room."""

from math import cos, sin, tau

import surfaces
from examples.cladding import open_box
from palette import (BRASS, BRONZE, CORAL, FOAM, GLASS, GOLD, HONEY, INK, MINT, NAVY, OAK,
                     PETROL, SEA, SHELL, WHITE)


def partition(m):
    """Keep 1.12 m clear between the jambs. No threshold or solid on the tiled floor."""
    for name, pos, size in (("links", (-2.476, 4.58, 1.52), (.748, .12, 3.04)),
                            ("rechts", (-.712, 4.58, 1.52), (.532, .12, 3.04)),
                            ("sturz", (-1.54, 4.58, 2.665), (1.124, .12, .75)),
                            ("wand", (-.506, 5.83, 1.52), (.12, 2.38, 3.04))):
        if name == "wand":
            m.put(SHELL, open_box(size, "-x", at=pos), last=1)
            m.box(SHELL, pos, size, first=2)
        else:
            m.box(SHELL, pos, size)
        m.solid(name, pos, size)
    for x in (-2.137, -.943):
        m.box(PETROL, (x, 4.58, 1.17), (.088, .184, 2.34), .008, 1)
    m.box(PETROL, (-1.54, 4.58, 2.30), (1.264, .163, .09))
    m.box(OAK, (-1.54, 4.48, 2.36), (1.315, .094, .061), .009, 1)
    m.print(surfaces.ceramic, (-1.67, 6.95, 1.4), 2.2, 2.77, last=1)
    m.print(surfaces.ceramic, (-2.778, 5.808, 1.4), 2.345, 2.77, (0, 0, 90), 1)
    m.print(surfaces.ceramic, (-.566, 5.83, 1.3925), 2.38, 2.785, (0, 0, -90), 1)
    m.print(SHELL, (-.566, 5.83, 2.9125), 2.38, .255, (0, 0, -90), 1)
    m.print(surfaces.tiles, (-1.665, 5.751, .017), 2.26, 2.428, (-90, 0, 0), 1)
    for x in (-2.476, -.712):
        m.box(SEA, (x, 4.51, .566), (.748 if x < -2 else .532, .02, 1.115), last=1)
    m.box(MINT, (-.431, 5.784, .566), (.032, 2.457, 1.129), last=1)
    m.box(PETROL, (-.41, 5.793, 1.141), (.069, 2.46, .06), last=1)


def basin(m):
    """Vanity, ceramic basin and brass mixer share a floor pivot under the bowl."""
    m.box(NAVY, (0, .016, .145), (.598, .377, .255), last=1)
    m.box(PETROL, (0, 0, .452), (.692, .426, .637), .015)
    for s in (-1, 1):
        m.box(MINT, (s*.167, -.216, .456), (.316, .026, .56), .009, 1)
        m.disk(BRASS, (s*.049, -.242, .624), .021, .04, "y", 10, 0)
    m.box(HONEY, (0, 0, .761), (.747, .50, .07), .016)
    m.lathe(WHITE, (0, -.035, .796), [(.108, 0), (.146, .015), (.182, .046),
             (.2, .106), (.195, .118), (.176, .118), (.151, .061), (.106, .024), (0, .024)], 24, 1)
    m.disk(INK, (0, -.035, .822), .026, .006, sides=12, last=0)
    m.box(WHITE, (0, -.035, .854), (.39, .39, .116), first=2)
    m.tube(BRASS, [(0, .181, .795), (0, .181, 1.029), (0, -.012, 1.029),
                   (0, -.012, .986)], .017, 1, .038)
    for x, color in ((-.105, CORAL), (.105, SEA)):
        m.disk(BRASS, (x, .187, .832), .032, .081, sides=10, last=0)
        m.disk(color, (x, .187, .875), .024, .012, sides=10, last=0)
    m.solid("waschtisch", (0, 0, .457), (.74, .493, .914))


def mirror(m):
    m.disk(BRONZE, (0, 0, 0), .347, .069, "y", 32)
    m.disk(BRASS, (0, -.027, 0), .325, .051, "y", 32, 1)
    m.disk(GLASS, (0, -.051, 0), .283, .027, "y", 32)
    for i in range(8):
        m.disk(GOLD, (.305*cos(tau*i/8), -.054, .305*sin(tau*i/8)), .011, .015, "y", 8, 0)
    for i in range(2):
        m.box(FOAM, (-.123 + i*.047, -.066, .065), (.018, .003, .227+i*.092),
              last=1, turn=(0, 35, 0))


def wc(m):
    m.box(SHELL, (0, .189, .164), (.231, .188, .328), .026, 1)
    m.box(SHELL, (0, .233, .541), (.424, .179, .538), .034)
    m.box(WHITE, (0, .231, .813), (.442, .20, .053), .014, 1)
    m.disk(BRASS, (0, .216, .844), .033, .012, sides=12, last=0)
    m.lathe(SHELL, (0, -.048, 0), [(.172, 0), (.173, .042), (.144, .196), (.176, .291)], 16)
    m.oval(WHITE, (0, -.06, .319), (.206, .292, .139))
    m.oval(FOAM, (0, -.068, .417), (.207, .284, .032), 1)
    m.oval(WHITE, (0, -.068, .451), (.208, .285, .035), 1)
    m.solid("becken", (0, -.011, .243), (.426, .68, .486))
    m.solid("kasten", (0, .233, .656), (.419, .181, .351))


def shower(m):
    """Place against the north wall. A half-height side screen leaves the front open."""
    m.box(WHITE, (0, 0, .013), (.938, .961, .026), .008)
    m.box(FOAM, (0, 0, .026), (.872, .889, .009), last=1)
    m.disk(INK, (0, .215, .032), .055, .004, sides=12, last=0)
    m.box(PETROL, (.452, .211, .536), (.042, .523, 1.052))
    m.box(SHELL, (.452, .211, 1.079), (.078, .55, .045), .01, 1)
    m.solid("spritzwand", (.452, .211, .55), (.057, .523, 1.10))
    m.tube(BRASS, [(-.034, .382, .92), (-.034, .382, 2.261), (-.034, -.019, 2.261),
                   (-.034, -.019, 2.181)], .021, 1, .063)
    m.disk(NAVY, (-.034, -.019, 2.173), .141, .049, sides=18, last=1)
    m.disk(WHITE, (-.034, -.019, 2.146), .127, .01, sides=18, last=0)
    for i in range(9):
        m.disk(INK, (.086*cos(tau*i/9)-.034, .086*sin(tau*i/9)-.019, 2.14), .008, .005,
               sides=6, last=0)
    m.disk(BRASS, (-.034, .38, 1.016), .035, .311, "x", 12, 1)
    for x, color in ((-.193, CORAL), (.125, SEA)):
        m.disk(color, (x, .38, 1.016), .04, .023, "x", 10, 0)
    m.disk(BRASS, (-.034, .451, 1.016), .028, .156, "y", 10, 1)
    m.disk(BRASS, (-.034, .451, 2.092), .022, .156, "y", 10, 1)
    m.disk(BRONZE, (-.018, -.392, 2.244), .016, .973, "x", 10, 1)
    m.disk(BRONZE, (.452, -.392, 2.628), .014, .797, sides=8, last=1)
    m.disk(BRASS, (.452, -.392, 3.004), .048, .038, sides=10, last=0)
    for i in range(4):
        x = -.437+i*.046
        m.box(WHITE if i%2 else MINT, (x, -.397+.02*(i%2), 1.211), (.065, .047, 1.971), .011, 1)
        m.disk(BRASS, (x, -.392, 2.214), .012, .085, sides=8, last=0)


def towel_rail(m):
    m.disk(BRASS, (0, -.123, 0), .021, .661, "x", 16)
    for s in (-1, 1):
        m.disk(BRONZE, (s*.309, -.061, 0), .02, .129, "y", 10, 1)
        m.disk(BRASS, (s*.309, -.015, 0), .045, .03, "y", 12, 0)
    m.box(WHITE, (0, -.127, -.308), (.458, .087, .697), .025)
    for z, h in ((-.583, .033), (-.531, .012)):
        m.box(CORAL, (0, -.171, z), (.445, .008, h), last=1)

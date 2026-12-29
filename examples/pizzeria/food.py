"""Small independent kitchen props, plating and the house pizza Möwenrot."""

from math import cos, sin, tau

from palette import (BASIL, BRICK, BUTTER, CLAY, COFFEE, CREAM, CRUST, GOLD, HONEY,
                     INK, LEAF, LINEN, MILK, PEEL, RED, STEEL, TIN, TOMATO, WINE)


def pizza(m):
    m.disc(CRUST, (0, 0, .013), .179, .026, sides=40)
    m.disc(RED, (0, 0, .028), .161, .009, sides=40)
    if not m.near:
        return
    m.lathe(BUTTER, (0, 0, 0), [(.18, .019), (.182, .026), (.172, .039), (.161, .041),
                                 (.151, .034), (.147, .027)], sides=36)
    for i in range(9):
        a = i*tau/9
        r = .113 if i % 3 else .069
        x, y = r*cos(a), r*sin(a)
        m.oval(MILK, (x, y, .033), (.039, .030, .006), sides=9)
        m.disc(TOMATO, (x+.021, y-.018, .039), .021, .004, sides=10)
        if m.fine:
            m.disc(PEEL, (x+.02, y-.019, .042), .011, .002, sides=9)
            x, y = .165*cos(a), .165*sin(a)
            m.oval(COFFEE, (x, y, .039), (.009, .004, .003), sides=6)
    for i in range(6):
        a = i*tau/6+.19
        x, y = .085*cos(a), .085*sin(a)
        m.oval(BASIL if i % 2 else LEAF, (x, y, .045), (.030, .013, .006), (0, 6, 58*i), 8)
    if m.fine:
        for i in range(23):
            a = i*tau/23
            x, y = .169*cos(a), .169*sin(a)
            m.oval(BRICK if i % 3 == 0 else CRUST, (x, y, .040), (.005, .006, .002), sides=5)


def tray(m):
    """Six stainless inserts. Keep the centre of each pan below the polished rim."""
    m.box(STEEL, (0, 0, .073), (1.116, .404, .146), .02)
    for i, colour in enumerate((TOMATO, MILK, BASIL, WINE, INK, PEEL)):
        x = (i-2.5)*.181
        m.box(TIN, (x, 0, .146), (.179, .392, .023), .008)
        m.box(colour, (x, 0, .16), (.144, .344, .012), .005)
        if m.near:
            for j in range(5):
                u, y = x+(-1)**j*.029, .061*(j-2)
                m.oval(colour, (u, y, .173), (.035, .043, .014), (0, 0, j*22), 6)
                if m.fine and i == 4:
                    m.disc(LEAF, (u, y, .189), .012, .006, sides=6)
    if m.fine:
        for sign in (-1, 1):
            m.rail(TIN, [(sign*.544, -.161, .079), (sign*.599, -.161, .079),
                         (sign*.599, .161, .079), (sign*.544, .161, .079)], .012, .026)


def dough(m):
    m.box(HONEY, (0, 0, .019), (.86, .547, .038), .012)
    for y in (-.087, .108):
        for x in (-.258, 0, .258):
            m.oval(CREAM, (x, y, .075), (.105, .086, .071), sides=12)
            if m.fine:
                m.oval(LINEN, (x-.012, y+.005, .139), (.043, .034, .008), sides=8)


def basil(m):
    m.lathe(CLAY, (0, 0, 0), [(.083, 0), (.115, .16), (.125, .171), (.125, .20)], sides=16)
    m.disc(COFFEE, (0, 0, .188), .113, .012, sides=16)
    for i in range(9 if m.near else 5):
        a, h = i*2.4, .265+.016*i
        x, y = .09*cos(a), .09*sin(a)
        if m.near:
            m.rail(BASIL, [(x*.27, y*.27, .183), (x, y, h)], .006, sides=6)
        for side in (-1, 1):
            m.oval(LEAF if side == 1 else BASIL, (x+side*.029, y, h), (.064, .036, .015),
                   turn=(0, -32*side, 71*i), sides=8)
    if m.fine:
        m.disc(GOLD, (0, 0, .153), .117, .013)

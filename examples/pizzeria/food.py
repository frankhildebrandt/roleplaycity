"""Small independent kitchen props, plating and the house pizza Möwenrot."""

from math import cos, sin, tau

import greenware as gw

from ingredients import baked, floured, tomato, veins
from palette import (BASIL, BUTTER, CLAY, COFFEE, CREAM, CRUST, GOLD, HONEY,
                     INK, LEAF, LINEN, MILK, PEEL, RED, STEEL, TIN, TOMATO, WINE)


def pizza(m):
    if m.fine:
        pie = m.lathe(baked, (0, 0, 0), [(.169, 0), (.178, .006), (.182, .026),
                                        (.18, .034), (.172, .041), (.161, .042),
                                        (.151, .034), (.147, .0325)], sides=48)
        pie.uv0 = pie.positions[:, :2] / .368 + .5
        pie.uv0[pie.normals[:, 2] < -.99] = (.01, .01)
    else:
        m.disc(CRUST, (0, 0, .013), .179, .026, sides=40)
        m.disc(RED, (0, 0, .028), .161, .009, sides=40)
        if not m.near:
            return
        m.lathe(BUTTER, (0, 0, 0), [(.18, .019), (.172, .04), (.151, .034), (.147, .019)], sides=36)
    for i in range(9):
        a = i*tau/9
        r = .113 if i % 3 else .069
        x, y = r*cos(a), r*sin(a)
        m.oval(MILK, (x, y, .033), (.039, .030, .006), sides=9)
        slice_top = m.disc(TOMATO, (x+.021, y-.018, .039), .021, .004, sides=16 if m.fine else 10)
        if m.fine:
            m.top(slice_top, tomato)
    for i in range(6):
        a = i*tau/6+.19
        x, y = .085*cos(a), .085*sin(a)
        m.oval(BASIL if i % 2 else LEAF, (x, y, .045), (.030, .013, .006), (0, 6, 58*i), 8)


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
                if m.fine and i == 0:
                    piece = m.disc(TOMATO, (u, y, .187), .029, .008, sides=14)
                    m.top(piece, tomato)
                if m.fine and i == 4:
                    m.disc(LEAF, (u, y, .189), .012, .006, sides=6)
    if m.fine:
        for sign in (-1, 1):
            m.rail(TIN, [(sign*.544, -.161, .079), (sign*.599, -.161, .079),
                         (sign*.599, .161, .079), (sign*.544, .161, .079)], .012, .026)


def dough(m):
    board = m.box(HONEY, (0, 0, .019), (.86, .547, .038), .012)
    if m.fine:
        m.top(board, floured)
    for y in (-.087, .108):
        for x in (-.258, 0, .258):
            m.oval(CREAM, (x, y, .075), (.105, .086, .071), sides=18 if m.fine else 12)
            if m.fine:
                m.oval(LINEN, (x-.012, y+.005, .139), (.043, .034, .008), sides=8)


def leaf(m, at, angle):
    """Fold a pointed leaf along its vein and keep the shaded underside visible."""
    points = [(0, 0, 0), (.027, -.026, .018), (.065, -.029, .022), (.109, 0, .012),
              (.065, .029, .022), (.027, .026, .018), (.048, 0, .031)]
    uv = [(x/.109, .5+y/.06) for x, y, _ in points]
    faces = [(6, i, (i+1) % 6) for i in range(6)]
    m.put(veins, gw.mesh(points, faces, uv0=uv, at=at, turn=(0, 0, angle), two_sided=True, crease_deg=50))


def basil(m):
    n = 28 if m.fine else 16
    m.lathe(CLAY, (0, 0, 0), [(.083, 0), (.115, .16), (.125, .171), (.125, .20),
                              (.111, .20), (.111, .18)], sides=n)
    m.disc(COFFEE, (0, 0, .188), .113, .012, sides=n)
    for i in range(9 if m.near else 5):
        a, h = i*2.4, .265+.016*i
        x, y = .09*cos(a), .09*sin(a)
        if m.near:
            m.rail(BASIL, [(x*.27, y*.27, .183), (x, y, h)], .006, sides=6)
        if m.fine:
            for angle in (71*i, 71*i+130, 71*i+237):
                leaf(m, (x, y, h), angle)
        else:
            m.oval(LEAF if i % 2 else BASIL, (x, y, h), (.087, .054, .03), (0, 0, 71*i), 8)
    if m.fine:
        m.disc(GOLD, (0, 0, .153), .117, .013)

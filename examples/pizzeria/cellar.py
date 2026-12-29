"""Fifteen stone steps, a brick vault and the makers' numbered bottle bins."""

from math import cos, pi, sin

import greenware as gw

from examples.cladding import open_box
from palette import (BRASS, BRICK, CLAY, COFFEE, CREAM, DROP, GOLD, HONEY, INK,
                     IRON, MOSS, OAK, PINE, RUN, STONE, WINE, bond, cotto)

LENGTH = 8.92


def stairs(m):
    """Pivot at the bottom. The centre of each tread meets the continuous walking surface."""
    for i in range(15):
        y, z = -(i+.5)*RUN/15, (i+.5)*DROP/15
        m.put(STONE, open_box((1.80, .30, z), "-x", "+x", "-z", "-y", at=(0, y, z/2)))
        if m.near:
            m.box(CREAM, (0, y+.119, z+.004), (1.80, .068, .024))
            if m.fine:
                for x in (-.77, .77):
                    m.box(BRASS, (x, y, z+.006), (.037, .229, .012))
        if z > .38:
            m.solid(f"tread_{i}", (0, y, (z-.38)/2), (1.80, .30, z-.38))
    for sign in (-1, 1):
        x = sign*.812
        m.rail(OAK, [(x, -RUN-.26, DROP+.905), (x, -RUN, DROP+.905),
                     (x, 0, .905), (x, .115, .905)], .045, .05)
        if m.near:
            for j in range(6):
                m.rail(BRASS, [(sign*.91, -j*.9, .742+j*.54), (x, -j*.9, .742+j*.54),
                               (x, -j*.9, .88+j*.54)], .021)


def walls(m):
    """The stair occupies the west strip. Emerge into the hall around its last pier."""
    def wall(x, y, width, length):
        at, size = (x, y, 1.255), (width, length, 2.51)
        m.solid(f"wall_{len(m.boxes)}", at, size)
        faces = ("-x", "+x") if length > width else ("-y", "+y")
        m.put(BRICK, open_box(size, *faces, "+z", "-z", at=at))
        for sign in (-1, 1):
            if length > width:
                m.panel(bond, (x+sign*width/2, y, 1.255), length, 2.51,
                        (0, 0, 90*sign), (length/1.82, 2.28))
            else:
                m.panel(bond, (x, y+sign*length/2, 1.255), width, 2.51,
                        (0, 0, -90-90*sign), (width/1.82, 2.28))

    wall(-6, LENGTH/2, .20, LENGTH+.2)
    wall(-4, 3.725, .20, 7.45)
    wall(4, LENGTH/2, .20, LENGTH+.2)
    wall(0, 0, 7.8, .20)
    wall(-5, 2.83, 1.8, .24)
    m.solid("blind", (-5, 1.35, 1.255), (1.80, 2.7, 2.51))
    wall(-1, LENGTH, 9.8, .20)
    m.panel(cotto, (-1, LENGTH/2, .012), 10, LENGTH, (-90, 0, 0), (12, 11))
    m.solid("base", (-1, LENGTH/2, -.088), (10, LENGTH, .20))


def arch(m, y, width, rise, trim, paint):
    """Segmental vault and projecting ribs above the bottle racks."""
    n = (24, 16, 8)[m.lod]
    angles = [i*pi/n for i in range(n+1)]
    arc = [(3.9*cos(a), 1.91+rise*sin(a)) for a in angles]
    top = [(x, z+trim) for x, z in reversed(arc)]
    m.put(paint, gw.loft([(arc+top)[::-1]], width, axis="-y", at=(0, y+width/2, 0)))


def cellar(m):
    walls(m)
    arch(m, LENGTH/2, LENGTH-.2, .552, .045, COFFEE)
    for y in (.22, 3.03, 5.85, 8.69):
        arch(m, y, .208, .468, .112, STONE)
        if m.near:
            for sign in (-1, 1):
                m.box(CLAY, (sign*3.823, y, .95), (.154, .27, 1.90))
                m.box(STONE, (sign*3.79, y, 1.895), (.22, .37, .125))
                if m.fine:
                    m.box(BRASS, (sign*3.793, y, 1.822), (.231, .376, .023))
    if m.near:
        for i in range(1, 16):
            a = pi*i/16
            m.box(OAK, (3.9*cos(a), LENGTH/2, 1.888+.551*sin(a)), (.041, LENGTH-.2, .033))


def rack(m):
    """Four courses of neck-out bottles above an oak plinth."""
    m.solid("rack", (0, 0, .932), (1.76, .52, 1.864))
    m.box(COFFEE, (0, .216, .932), (1.76, .088, 1.864))
    m.box(OAK, (0, 0, .084), (1.76, .52, .168))
    for x in (-.843, 0, .843):
        m.box(OAK, (x, -.043, 1.0), (.074, .434, 1.664))
    for row in range(5):
        h = .183+row*.413
        m.box(HONEY, (0, -.052, h), (1.76, .465, .058))
        if row == 4:
            break
        for sign in (-1, 1):
            x = sign*.422
            m.box(INK, (x, -.024, h+.206), (.76, .297, .344))
            if not m.near:
                continue
            m.box(BRASS, (x, -.289, h), (.153, .014, .042))
            for i in range(5):
                for j in range(2 if m.fine else 1):
                    u, v = x+(i-2)*.14, h+.117+j*.144
                    tint = (MOSS, PINE, WINE)[(row+i+j) % 3]
                    m.disc(tint, (u, -.198, v), .067, .092, "+y", 8)
                    m.disc(IRON, (u, -.249, v), .028, .064, "+y", 7)
                    m.disc(GOLD if row % 2 else WINE, (u, -.289, v), .025, .042, "+y", 7)


def barrel(m):
    m.solid("cask", (0, 0, .51), (.84, .93, 1.02))
    for y in (-.32, .32):
        m.box(COFFEE, (0, y, .115), (.86, .112, .23), .015)
    profile = [(.37, -.46), (.418, -.25), (.444, 0), (.418, .25), (.37, .46)]
    m.lathe(OAK, (0, 0, .58), profile, sides=24, turn=(90, 0, 0))
    for s in (-1, 1):
        m.disc(HONEY, (0, s*.455, .58), .362, .033, "+y", 24)
        m.disc(IRON, (0, s*.429, .58), .39, .061, "+y", 24)
        if m.near:
            m.disc(IRON, (0, s*.205, .58), .433, .045, "+y", 24)
    if m.near:
        for i in range(-2, 3):
            m.box(OAK, (i*.119, -.474, .58), (.006, .006, 2*(.35**2-(i*.119)**2)**.5))
        m.disc(BRASS, (0, -.513, .407), .045, .105, "+y", 12)
        m.disc(BRASS, (0, -.55, .393), .026, .154, sides=10)
        m.box(WINE, (0, -.55, .479), (.131, .043, .033), .006)

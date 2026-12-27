"""Empty shell. The origin is the centre of the main threshold."""

import surfaces
from examples.cladding import open_box
from model import BEECH, BLUE, BRASS, CREAM, GOLD, NAVY, OAK, SEA, WHITE, WOOD
from roof import roof


def window(m, side):
    """Run the apron and sill between the inside edges of the two posts."""
    centre, width = side * (1.38 + 5.437) / 2, 5.437 - 1.38
    m.box(BLUE, (centre, 0, .33), (width, .29, .348))
    m.box(NAVY, (centre, -.014, .078), (width, .351, .156))
    m.box(CREAM, (centre, 0, .552), (width, .50, .096))
    x = side * 3.43
    m.box(NAVY, (x, 0, 2.416), (4.26, .184, .115))
    m.box(GOLD, (x, -.103, 2.426), (4.26, .032, .027), "detail")
    for i in range(-2, 3):
        px = x + i * .794
        m.box(NAVY, (px, -.151, .331), (.703, .044, .274), "detail")
        m.box(BLUE, (px, -.178, .331), (.644, .026, .214), "fine")
    for dx in (-.976, .976):
        m.box(NAVY, (x + dx, 0, 1.67), (.082, .168, 2.21))
        m.box(BRASS, (x + dx, -.089, 1.48), (.024, .023, 1.78), "detail")
    for i in range(-3, 4):
        m.box(CREAM, (x + .498 * i, 0, 2.591), (.026, .064, .341), "fine")
    for px, w in ((1.24, .28), (5.619, .364)):
        m.box(NAVY, (side * px, -.008, 1.413), (w, .5, 2.826))
        m.box(BLUE, (side * px, -.25, 1.467), (w - .078, .041, 2.341), "detail")
        for z, h, finish in ((.167, .334, BLUE), (.356, .044, BRASS), (2.576, .048, GOLD),
                             (2.677, .154, BLUE)):
            m.box(finish, (side * px, 0, z), (w + .068, .548, h), "detail")
    m.solid("fenster_w" if side < 0 else "fenster_o", (side * 3.45, 0, 1.375), (4.7, .44, 2.75))


def entrance(m):
    m.box(NAVY, (0, 0, 3.231), (11.6, .484, .962))
    m.box(BLUE, (0, -.25, 3.233), (11.565, .083, .809))
    for z, depth, h, colour in ((2.78, .585, .113, NAVY), (2.876, .601, .056, GOLD),
                                (3.623, .601, .058, GOLD), (3.706, .671, .119, BLUE)):
        m.box(colour, (0, 0, z), (11.626, depth, h), "detail")
    m.solid("sturz", (0, 0, 3.209), (11.6, .56, .968))
    for side in (-1, 1):
        window(m, side)
        for i in range(6):
            m.box(NAVY, (side * (3.55 + i * .349), -.294, 3.24), (.029, .034, .621), "fine")
    m.box(BRASS, (0, 0, .012), (2.2, .352, .024), "detail")


def rear(m):
    """The blue jambs form the full reveals, including inside the passage."""
    for side in (-1, 1):
        x = side * 3.35
        reveal = "-x" if side > 0 else "+x"
        m.add(CREAM, open_box((4.9, .242, 3.72), reveal, "+y"), (x, 10, 1.86))
        m.facing("ziegel", CREAM, (x, 10.121, 1.86), 4.9, 3.72, (0, 0, 180))
        m.box(BLUE, (side * 1.017, 10, 1.202), (.234, .398, 2.404))
        m.box(NAVY, (side * 3.48, 10.09, .211), (4.72, .178, .422), "detail")
        m.solid("lager_w" if side < 0 else "lager_o", (x, 10, 1.86), (4.9, .29, 3.72))
    m.box(CREAM, (0, 10, 3.115), (1.8, .242, 1.21))
    m.box(NAVY, (0, 10, 2.486), (2.268, .401, .164))
    m.box(OAK, (0, 10, 2.368), (2.25, .371, .08), "detail")
    m.box(BLUE, (0, 10.141, 3.109), (1.828, .056, 1.111))
    for i in range(-4, 5):
        m.box(NAVY, (i * .191, 10.176, 3.112), (.023, .023, .989), "detail")
    m.box(GOLD, (0, 10.18, 2.612), (2.281, .069, .048), "detail")
    m.solid("sturz_hinten", (0, 10, 3.02), (1.8, .38, 1.384))


def walls(m):
    """Run between the front beam and rear wall without doubling either end cap."""
    centre, length = (.242 + 9.879) / 2, 9.879 - .242
    for side in (-1, 1):
        turn = (0, 0, side * 90)
        outward = "+x" if side > 0 else "-x"
        m.add(CREAM, open_box((.2, length, 3.68), outward), (side * 5.7, centre, 1.84))
        m.facing("klinker", CREAM, (side * 5.8, centre, 1.84), length, 3.68, turn)
        m.box(NAVY, (side * 5.778, 5, .211), (.186, 10, .422))
        m.box(BLUE, (side * 5.77, 5, 3.43), (.204, 10, .378), "detail")
        m.print("taefelung", (side * 5.595, 5, .56), 9.8, 1.12, "detail", (0, 0, -side * 90))
        m.box(SEA, (side * 5.594, 5, 1.109), (.092, 9.82, .106))
        m.box(NAVY, (side * 5.594, 5, .078), (.092, 9.82, .156))
        m.box(OAK, (side * 5.584, 5, 1.171), (.116, 9.82, .039), "detail")
        m.solid("west" if side < 0 else "ost", (side * 5.685, 5, 1.84), (.27, 10, 3.68))
        for y in (1.86, 5, 8.14):
            m.box(NAVY, (side * 5.815, y, 2.38), (.057, 2.36, 1.266), "detail")
            m.box("#6F9CAB", (side * 5.848, y, 2.38), (.052, 2.167, 1.086), "detail")
            m.box(CREAM, (side * 5.863, y, 1.75), (.245, 2.438, .097), "detail")
            m.box(CREAM, (side * 5.867, y, 2.605), (.086, 2.22, .061), "fine")
            for dx in (-.57, 0, .57):
                m.box(CREAM, (side * 5.867, y + dx, 2.38), (.086, .071, 1.114), "fine")


def shop(m):
    m.paint("boden", surfaces.floor())
    m.paint("klinker", surfaces.brick())
    m.paint("ziegel", surfaces.brick().crop((0, 0, 502, 384)))
    m.paint("taefelung", surfaces.panels())
    floor = 11.208, 9.808
    m.add(BEECH, open_box((11.58, .074, 10.22), window=floor), (0, 5, -.027), turn=(-90, 0, 0))
    m.facing("boden", BEECH, (0, 5, .01), *floor, (-90, 0, 0))
    m.box(WHITE, (0, 5, 3.607), (11.4, 10.04, .174))
    m.solid("decke", (0, 5, 3.607), (11.6, 10.24, .174))
    for y in (.22, 2.46, 5, 7.54, 9.816):
        m.box(WOOD, (0, y, 3.435), (11.235, .179, .17), "detail")
        m.box(OAK, (0, y, 3.351), (11.235, .19, .031), "fine")
    for x in (-5.548, 5.548):
        m.box(BLUE, (x, 5, 3.266), (.173, 9.817, .172), "detail")
    entrance(m)
    rear(m)
    walls(m)
    roof(m)

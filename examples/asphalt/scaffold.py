"""Steel trestles, an inset stair, timber catwalk and aerosol supplies."""

from math import atan, degrees

from PIL import Image, ImageDraw

from examples.restaurant.model import take_face

from paint import BONE, GOLD, INK, IRON, MINT, ORANGE, PINK, SAND, SEA, STEEL, TEAL, ZINC


def scaffold(m):
    """The side rails double as collision boundaries from grade through deck level."""
    m.box(SAND, (0, 8.1, 1.73), (2, 9, .14))
    for side in (-1, 1):
        x = side*.977
        m.solid(f"rail_{side}", (x, 6.3, 1.46), (.113, 12.6, 2.92))
        m.box(ORANGE, (x, 8.1, 1.873), (.083, 9, .169))
        m.box(STEEL, (x, 8.1, 1.607), (.157, 9.116, .183))
        m.box(ZINC, (x, 1.8, .842), (.107, 4.038, .151), turn=(degrees(atan(.5)), 0, 0))
        m.box(GOLD, (x, 1.8, 1.961), (.083, 4.089, .087), turn=(degrees(atan(.5)), 0, 0))
        m.box(GOLD, (x, 8.107, 2.864), (.083, 9.089, .092))
        for i in range(5):
            y = 3.6+2.24*i
            m.box(ZINC, (x, y, 1.48), (.097, .097, 2.96))
            m.box(IRON, (x, y, .069), (.23, .244, .138))
            if m.near:
                m.box(ORANGE, (x, y, 2.985), (.116, .116, .081))
                m.box(SEA, (x, y, 1.59), (.132, .166, .176))
                if i < 4:
                    for sign in (-1, 1):
                        m.box(STEEL, (x-sign*.027, y+1.12, .865), (.047, 2.571, .066),
                              turn=(sign*30, 0, 0))
        for i in range(3):
            h = 1.087+.45*i
            m.box(STEEL, (x, i*.9+.065, h/2), (.092, .096, h))
        m.box(ZINC, (x, 8.123, 2.407), (.06, 9.01, .06))
    for i in range(10):
        y, z = (i+.5)*.36, (i+1)*.18
        m.box(STEEL, (0, y, z-.048), (1.956, .36, .096))
        if m.near:
            m.box(GOLD, (0, y-.158, z-.014), (1.958, .058, .035))
    m.solid("back", (0, 12.56, 1.47), (2, .125, 2.94))
    m.box(GOLD, (0, 12.56, 2.864), (2, .105, .092))
    m.box(STEEL, (0, 12.56, 2.367), (2, .079, .072))
    if m.near:
        for i in range(5):
            m.box(IRON, (0, 3.6+i*2.24, 1.478), (2.038, .11, .129))
    if m.fine:
        for i in range(-2, 3):
            m.box("#8A6442", (i*.352, 8.1, 1.801), (.012, 8.966, .004))
        for i in range(9):
            m.box(ZINC, (0, (i+.5)*.36, (i+1)*.18-.015), (1.906, .096, .039))


def sleeve(part):
    """Keep only the visible side of overlapping labels and cans."""
    take_face(part, 2, -1)
    take_face(part, 2, 1)


def spray(m):
    """Small cluster of cans that fits on both a shelf and the toe-board edge."""
    sides = 20 if m.fine else 10
    for i, colour in enumerate((MINT, PINK, GOLD, ORANGE, SEA)):
        x, y = (i-2)*.097, .053 if i%2 else -.029
        sleeve(m.disc(colour, (x, y, .1), .041, .2, sides=sides))
        take_face(m.disc(INK, (x, y, .219), .035 if m.near else .041, .038, sides=sides), 2, -1)
        if m.near:
            sleeve(m.lathe(ZINC, (x, y, 0), [(.042, .192), (.034, .208)], sides))
        if m.fine:
            sleeve(m.disc(BONE, (x, y, .144), .042, .021, sides=sides))
            m.disc(colour, (x, y, .244), .012, .017, sides=12)
            m.disc(INK, (x, y-.011, .245), .003, .005, "+y", 8)
            m.box(INK, (x, y-.042, .091), (.043, .005, .051))


def splashes():
    image = Image.new("RGB", (384, 120), SAND)
    draw = ImageDraw.Draw(image)
    for x, paint in zip((59, 99, 139), (GOLD, MINT, PINK)):
        draw.arc((x-17, 63, x+17, 97), 12, 309, paint, 2)
        for i in range(14):
            draw.circle((x+(17*i)%43-19, 84+(23*i)%33), 1+i%3, paint)
    return image


def bench(m):
    m.solid("table", (0, 0, .437), (2.747, .814, .874))
    table = m.box(SAND, (0, 0, .816), (2.776, .816, .116), .027)
    if m.fine:
        m.top(table, splashes)
    m.box(TEAL, (0, .341, 1.188), (2.633, .096, .728))
    m.box(SAND, (0, .225, 1.169), (2.691, .267, .063))
    for x in (-1.229, 1.229):
        for y in (-.299, .299):
            m.box(SEA, (x, y, .4), (.116, .115, .8))
        if m.near:
            m.box(TEAL, (x, 0, .219), (.133, .689, .117))
    if m.near:
        sides = 28 if m.fine else 16
        for i, colour in enumerate((GOLD, MINT, PINK)):
            x = -.958 + i*.287
            m.disc(ZINC, (x, -.09, 1.007), .111, .258, sides=sides)
            m.disc(colour, (x, -.09, 1.018), .114, .173, sides=sides)
            m.disc(colour, (x, -.09, 1.139), .099, .018, sides=sides)
    if m.fine:
        for i in range(7):
            x = -.624+i*.113
            m.box(IRON, (x, .266, 1.114), (.065, .073, .08))
            m.box(SAND, (x, .266, 1.044), (.027, .048, .11))
        for x in (.619, .688):
            m.box(ORANGE, (x, -.089, .885), (.047, .223, .022))

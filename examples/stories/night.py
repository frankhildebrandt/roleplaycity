"""A fantasy prop set for the hidden Nachtfalter room. Nothing here operates."""

from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from examples.glow import lamp
from examples.stories.paint import BONE, GOLD, INK, RUST, STEEL, ZINC, plaque

DARK, VIOLET, PINK, MINT = "#231E3D", "#533678", "#FF51A8", "#49F6DA"


def cloth(m):
    """Bolts of old wool stacked in the front hall."""
    for side in (-1, 1):
        for y in (-.43, .43):
            m.box(STEEL, (side*1.713, y, 1.438), (.102, .105, 2.876))
            m.box(RUST, (side*1.713, y, .125), (.122, .131, .25), last=1)
    colors = ("#A8823C", "#794640", "#355755", "#C18863", "#C1AD89", "#6F687A", "#677859")
    for j in range(4):
        h = .21+j*.672
        m.box(INK, (0, 0, h), (3.526, 1.026, .089))
        m.box(RUST, (0, -.531, h+.062), (3.532, .042, .12), last=1)
        for i in range(7-(2 if j == 3 else 0)):
            x, z = (i-3)*.466, h+.277
            m.disk(colors[(i+2*j) % 7], (x, 0, z), .222, .985, "y", 16)
            m.disk(BONE, (x, -.01, z), .082, 1.042, "y", 12, 1)
            m.disk(INK, (x, -.02, z), .056, 1.054, "y", 12, 0)
    m.solid("regal", (0, 0, 1.401), (3.526, 1.023, 2.802))


def moth(m):
    """A faceted nocturnal butterfly at the centre of the concentric moons."""
    m.oval(lamp(MINT), (0, -.049, 2.25), (.101, .152, .415), sides=9)
    for s in (-1, 1):
        m.tube(lamp(MINT), [(0, -.04, 2.59), (s*.109, -.02, 2.764), (s*.242, 0, 2.845)], .017, 1)
        for wing, finish in (
            ([(.056, 2.42), (.479, 2.816), (.884, 2.883), (.776, 2.392), (.39, 2.18), (.07, 2.2)], PINK),
            ([(.069, 2.205), (.561, 2.211), (.694, 1.87), (.324, 1.583), (.099, 1.962)], "#A58CFF"),
        ):
            shape = [(s*x, z) for x, z in wing[::-s]]
            m.put(lamp(finish), gw.loft([shape], .066, axis="-y", at=(0, .033, 0)))
        for x, z in ((.497, 2.546), (.366, 1.937)):
            m.disk(DARK, (s*x, -.039, z), .119, .04, "y", 8, 1)
            m.disk(lamp(MINT), (s*x, -.06, z), .067, .035, "y", 8, 1)
        for x, z in ((.628, 2.69), (.702, 2.579), (.614, 2.374), (.525, 1.853)):
            m.disk(lamp("#FFD486"), (s*x, -.047, z), .026, .05, "y", 6, 0)


def moon(m):
    m.box(DARK, (0, 0, .271), (3.96, 1.48, .542), .09)
    m.box(STEEL, (0, 0, .575), (4.1, 1.565, .102), .038)
    m.box(lamp(MINT), (0, -.765, .357), (3.736, .048, .052), last=1)
    for s in (-1, 1):
        m.box(VIOLET, (s*1.725, 0, 1.47), (.403, .595, 1.814), .073)
        m.disk(DARK, (s*1.773, 0, 2.292), .448, .651, "y", 24)
        m.disk(ZINC, (s*1.773, -.336, 2.292), .344, .074, "y", 20, 1)
        m.disk(lamp(PINK), (s*1.773, -.389, 2.292), .242, .068, "y", 16)
        m.disk(DARK, (s*1.773, -.425, 2.292), .179, .058, "y", 16, 1)
        for j in range(5):
            m.box(lamp(MINT), (s*1.725, -.305, .948+j*.136), (.232, .039, .048), last=0)
    for radius, skew, finish, width, last in (
        (1.526, 0, DARK, .146, 2), (1.521, 0, lamp(MINT), .047, 2),
        (1.248, -.47, lamp(PINK), .049, 1), (1.17, .53, VIOLET, .079, 1),
    ):
        step = tau/36
        y = -.129 if finish == lamp(MINT) else 0
        m.tube(finish, [(radius*cos(i*step), y+skew*sin(i*step), 2.29+radius*sin(i*step))
                        for i in range(37)], width, last, sides=6)
    for i in range(16):
        a = i*tau/16
        m.box(lamp("#FBE591"), (1.53*cos(a), -.179, 2.29+1.53*sin(a)),
              (.213, .062, .067), last=1, turn=(0, -22.5*i, 0))
    moth(m)
    m.solid("mond", (0, 0, 1.94), (3.975, 1.435, 3.88))


def stars():
    image = Image.new("RGB", (432, 166), DARK)
    d = ImageDraw.Draw(image)
    for i in range(49):
        x, y = 9+int((i*.317 % 1)*414), 9+int((i**1.49 % 1)*147)
        d.ellipse((x-2, y-2, x+2, y+2), MINT)
    points = [(43, 119), (75, 65), (142, 113), (203, 32), (281, 126), (339, 65), (389, 35)]
    d.line(points, PINK, width=5)
    for x, y in points:
        d.ellipse((x-9, y-9, x+9, y+9), GOLD)
        d.ellipse((x-4, y-4, x+4, y+4), DARK)
    return image


def console(m):
    m.box(DARK, (0, 0, .421), (2.483, .736, .842), .033)
    m.box(VIOLET, (0, 0, .899), (2.62, .854, .119), .027)
    m.box(DARK, (0, .337, 1.411), (2.545, .202, .937), .075)
    m.print(lamp(stars), (0, .231, 1.409), 2.12, .719)
    for s in (-1, 1):
        for j in range(3):
            m.disk(INK, (s*(.641+.196*j), -.139, .991), .087, .069, sides=16, last=1)
            m.disk(lamp(MINT if j == 1 else PINK), (s*(.641+.196*j), -.139, 1.031), .062, .04,
                   sides=12, last=1)
        for j in range(5):
            m.box(lamp(MINT), (s*1.169, .224, 1.144+.13*j), (.075, .052, .037), last=0)
    m.disk(GOLD, (0, -.117, .993), .213, .067)
    m.oval(lamp(PINK), (0, -.117, 1.096), (.134, .134, .167), last=1)
    plaque(m, (0, -.385, .499), 1.621, "NACHTFALTER", base=DARK, trim=MINT)
    m.solid("pult", (0, 0, .473), (2.56, .871, .946))
    m.solid("schirm", (0, .33, 1.411), (2.545, .212, .935))


def mark(m):
    plaque(m, (0, 0, 0), 4.47, "NACHTFALTER", "L A B O R    /    S C H I M M E R", DARK, MINT)
    for s in (-1, 1):
        m.box(VIOLET, (0, .018, s*.592), (4.76, .203, .122))
        m.box(lamp(PINK), (0, -.093, s*.604), (4.718, .049, .053), last=1)
        for i in range(3):
            m.disk(lamp(MINT), (s*2.174, -.066, (i-1)*.142), .028, .048, "y", 8, 0)


def case(m):
    m.box(DARK, (0, 0, .117), (.834, .525, .234), .035)
    m.box(VIOLET, (0, .253, .395), (.837, .065, .448), .023)
    m.box(lamp(MINT), (0, .216, .425), (.663, .018, .021), last=1)
    for j in range(2):
        for i in range(4):
            x, y = -.288+.192*i, -.115+.202*j
            m.disk(INK, (x, y, .233), .082, .041, sides=8, last=1)
            m.put(lamp(MINT if (i+j) % 2 else PINK), gw.revolve(
                [(.002, 0), (.077, .081), (.002, .154)], axis="+z", sides=6, at=(x, y, .235)))
    for s in (-1, 1):
        m.box(ZINC, (s*.31, -.274, .134), (.068, .034, .13), last=1)
    m.box(GOLD, (0, -.281, .141), (.244, .067, .044), .011, 0)


assets = {
    "story_stofflager": cloth, "story_mondrad": moon, "story_sternpult": console,
    "story_schimmer": case, "story_nachtfalter": mark,
}

"""Two stations for the tin workshop. One for finishing, one for rolling sheet metal."""

from math import cos, sin, tau

from PIL import ImageDraw

from surfaces import (BEAM, BRASS, COPPER, CREAM, IRON, OAK, OXIDE, PETROL, SOAP, STEEL, TAR,
                      ZINC, boards)


def used_oak():
    """Leave a scratched cutting area and dark circular stains from the pipe ends."""
    image = boards().convert("RGB")
    draw = ImageDraw.Draw(image, "RGBA")
    for x, y in ((202, 106), (290, 133), (310, 81)):
        draw.arc((x-17, y-25, x+17, y+25), 24, 326, (62, 34, 24, 126), 2)
    for i in range(31):
        x, y = 186 + (i*37)%144, 98 + (i*67)%60
        draw.line((x, y, x + 17 + 11*cos(i), y + 13*sin(i)), (250, 199, 133, 97))
    return image


def bench(m, surface=boards):
    m.solid("bench", (0, 0, .478), (3.399, 1.094, .956))
    slab = m.box(OAK, (0, 0, .889), (3.399, 1.094, .134), .018)
    m.top(slab, surface)
    m.box(STEEL, (0, 0, .213), (3.19, .955, .067))
    m.box(PETROL, (-.944, 0, .562), (1.121, .904, .614))
    m.box(IRON, (0, .466, .747), (3.205, .056, .182))
    for x in (-1.542, 1.542):
        for y in (-.442, .442):
            m.box(IRON, (x, y, .416), (.122, .131, .832))
    if m.near:
        for i in range(3):
            h = .359+.179*i
            m.box(STEEL, (-.931, -.471, h), (1.008, .041, .16))
            m.box(BRASS, (-.931, -.512, h+.036), (.271, .054, .03))
        for i in range(6):
            m.box((ZINC, SOAP, STEEL)[i % 3], (.646, .013, .264+i*.034),
                  (1.464, .762, .031), turn=(0, 0, (i % 3-1)*3))
    if m.fine:
        for x in (-1.542, 1.542):
            for h in (.215, .766):
                m.disc(ZINC, (x, -.511, h), .026, .026, "+y", 6)


def tools(m):
    """Vice, a jointed elbow, a flat hammer and two open zinc pipe sections."""
    bench(m, used_oak)
    m.disc(IRON, (-1.05, -.154, 1.001), .238, .09, sides=28)
    if m.fine:
        for i in range(6):
            a = tau*i/6
            m.disc(ZINC, (-1.05+.205*cos(a), -.154+.205*sin(a), 1.054), .021, .023, sides=6)
        for z in (.905, 1.39):
            m.oval(IRON, (-1.05, -.621, z), (.032, .032, .031), sides=10)
    m.box(PETROL, (-1.05, -.158, 1.152), (.361, .552, .213), .027)
    m.disc(STEEL, (-1.05, -.503, 1.148), .045, .327, "+y", 10)
    m.disc(ZINC, (-1.05, -.621, 1.148), .019, .493, sides=8)
    for y in (-.35, .033):
        m.box(PETROL, (-1.05, y, 1.303), (.474, .154, .169), .016)
        m.box(ZINC, (-1.05, y, 1.404), (.486, .16, .046), .006)
    m.rail(COPPER, [(-1.05, -.154, 1.254), (-1.05, -.154, 1.612),
                    (-.55, -.154, 1.612)], .077, .164, sides=16)
    if m.near:
        m.disc(BRASS, (-.598, -.154, 1.612), .097, .082, "+x", 16)
        m.disc(TAR, (-.548, -.154, 1.612), .054, .008, "+x", 16)
        m.box(OAK, (.911, .21, .98), (.481, .04, .048), .013)
        m.box(STEEL, (1.146, .211, 1.001), (.072, .184, .084), .009)
        for x, h in ((-.619, .316), (-.274, .474)):
            m.lathe(ZINC, (x, .272, .956), [(.144, 0), (.144, h), (.123, h), (.123, .02)], 24)


def rolls(m):
    bench(m)
    m.solid("rollers", (-.164, .05, 1.264), (2.126, .426, .618))
    for x in (-1.213, .889):
        m.box(PETROL, (x, .056, 1.306), (.147, .492, .532), .03)
        m.box(IRON, (x, .052, .998), (.285, .639, .084))
        if m.near:
            m.disc(STEEL, (x, .065, 1.608), .043, .193, sides=10)
            m.disc(OXIDE, (x, .065, 1.688), .129, .052, sides=14)
    for y, h in ((-.055, 1.156), (.194, 1.156), (.066, 1.431)):
        m.disc(ZINC, (-.165, y, h), .113, 1.962, "+x", 22)
        if m.fine:
            m.disc(BRASS, (.973, y, h), .072, .077, "+x", 14)
    m.box(SOAP, (-.131, -.246, 1.294), (1.248, .73, .017))
    m.disc(IRON, (1.091, -.055, 1.156), .041, .312, "+x", 10)
    m.box(OXIDE, (1.232, -.055, 1.347), (.09, .088, .448))
    m.disc(BEAM, (1.374, -.055, 1.532), .048, .316, "+x", 12)
    if m.near:
        m.box(CREAM, (-.131, -.279, 1.305), (1.211, .014, .012))

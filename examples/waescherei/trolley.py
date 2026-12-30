"""A wheeled linen basket and its removable load. Both share the same horizontal pivot."""

from linen import towel
from paint import AQUA, BRASS, CORAL, GOLD, INK, IVORY, MINT, OIL, SEA, STEEL, TEAL, TIN, WHITE


def trolley(m):
    m.solid("frame", (0, 0, .461), (1.022, .654, .922))
    m.box(TEAL, (0, 0, .201), (.964, .604, .078), .017)
    if m.fine:
        for x in (-.47, .47):
            for y in (-.193, .193):
                m.disc(BRASS, (x, y, .912), .032, .023, "+y", 16)
        for i in range(-4, 5):
            m.box(OIL, (i*.093, 0, .241), (.022, .531, .006), .002)
    for x in (-.427, .427):
        for y in (-.237, .237):
            m.disc(INK, (x, y, .074), .074, .063, "+y", 20)
            m.box(STEEL, (x, y, .147), (.063, .045, .081), .009)
            if m.near:
                m.disc(TIN, (x, y, .074), .044, .07, "+y", 16)
                if m.fine:
                    m.disc(TEAL, (x, y, .074), .017, .081, "+y", 10)
    for s in (-1, 1):
        x, y = s * .47, s * .299
        m.rail(STEEL, [(x, -.29, .222), (x, -.29, .912), (x, .29, .912), (x, .29, .222)], .018, .046)
        m.disc(TEAL, (x, 0, .912), .029, .39, "+y", 12)
        m.box(OIL, (0, y, .795), (.975, .052, .062), .01)
        m.box(OIL, (x, 0, .795), (.045, .601, .062), .01)
        if m.near:
            for i in range(-5, 6):
                m.box(TIN, (i * .079, y, .5), (.011, .017, .576))
            for i in range(-3, 4):
                m.box(TIN, (x, i * .077, .5), (.018, .011, .576))
            for z in (.366, .51, .654):
                m.box(STEEL, (0, y * 1.024, z), (.939, .017, .012))
                m.box(STEEL, (x * 1.017, 0, z), (.017, .594, .012))
    if m.fine:
        m.box(BRASS, (0, -.322, .597), (.208, .029, .118), .011)
        m.box(TEAL, (0, -.341, .597), (.177, .014, .085))
        for x in (-.058, 0, .058):
            m.disc(GOLD, (x, -.355, .597), .018, .011, "+y", 10)


def load(m):
    """Colour-sorted cotton towels under a looser layer of crumpled work clothes."""
    for i, colour in enumerate((SEA, MINT, IVORY)):
        m.box(colour, (0, 0, .084 + .159*i), (.886, .542, .169), .061)
    for x, y, z, paint, angle in ((-.24, -.031, .469, CORAL, 11), (.216, .048, .497, AQUA, -9),
                                  (.154, -.087, .539, WHITE, 12), (-.135, .112, .543, IVORY, -23)):
        m.oval(paint, (x, y, z), (.226, .166, .122), (17, angle, -11), 14)
    if m.near:
        towel(m, -.205, .29, [(.122, .714), (-.078, .658), (-.26, .646), (-.344, .614),
                              (-.369, .57), (-.366, .45), (-.364, .433), (-.364, .417),
                              (-.367, .403), (-.373, .37)], MINT, TEAL)
        if m.fine:
            towel(m, .134, .315, [(.136, .664), (.045, .685), (-.115, .725), (-.21, .694),
                                   (-.263, .666), (-.274, .65), (-.279, .638),
                                   (-.282, .62), (-.28, .555)], WHITE, AQUA)

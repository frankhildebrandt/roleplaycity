"""Line 27, permanently out of service. The tyres have sunk into the verge at both doors."""

from math import cos, sin, tau

from examples.woodland.materials import (
    CREAM, GOLD, IRON, OXIDE, STEEL, TAR, ZINC, beam, panel, printwork, weather,
)

SEA, PAINT = "#317B78", "#D9CCA2"


def wheel(m, x, side):
    y = 1.4 + side*1.387
    m.disc("#232222", (x, y, .43), .51, .276, "+y", 24)
    m.disc(STEEL, (x, y+side*.145, .43), .307, .046, "+y", 20)
    if m.near:
        m.disc(weather("#AE8064", True), (x, y+side*.174, .43), .214, .059, "+y", 16)
        m.disc(IRON, (x, y+side*.201, .43), .104, .061, "+y", 12)
        if m.fine:
            for i in range(8):
                a = tau*i/8
                m.disc(ZINC, (x+.167*cos(a), y+side*.207, .43+.167*sin(a)), .021, .034, "+y", 6)


def skirt(m, x, y, length, posts):
    panel(m, weather(SEA, True), (x, y, .61), (length, .155, 1.22))
    m.box(weather(PAINT, True), (x, y, 1.13), (length+.01, .163, .267))
    for u in posts:
        m.box(weather(PAINT, True), (u, y, 1.837), (.122, .138, 1.252))
    if m.near:
        for z, paint, height in ((.168, IRON, .057), (.86, GOLD, .083), (1.25, STEEL, .044)):
            m.box(paint, (x, y, z), (length+.019, .185, height))
        m.box(IRON, (x, y, 2.163), (length, .08, .045))


def nose(m, side):
    x = 4.938*side
    panel(m, weather(SEA, True), (x, 1.4, .571), (.144, 2.614, 1.142))
    m.box(weather(PAINT, True), (x, 1.4, 1.098), (.158, 2.67, .24))
    m.box(IRON, (x, 1.4, .232), (.422, 2.81, .173), .046)
    m.box(IRON, (x, 1.4, 1.785), (.089, .077, 1.143))
    for y in (.441, 2.359):
        m.disc(IRON, (x+side*.083, y, .608), .173, .058, "+x", 16)
        m.disc(CREAM if side > 0 else OXIDE, (x+side*.121, y, .608), .13, .057, "+x", 16)
        if m.near:
            m.box(GOLD, (x+side*.081, y, .866), (.05, .248, .069))
            if side > 0:
                m.rail(IRON, [(5.026, y+.21, 1.2), (5.045, y, 1.597), (5.046, y-.21, 2.05)], .015)
    if not m.near:
        return
    m.box(TAR, (x+side*.08, 1.4, .684), (.038, 1.29, .408))
    for i in range(4):
        m.box(ZINC, (x+side*.105, 1.4, .538+i*.098), (.024, 1.21, .033))
    if side > 0:
        m.panel(printwork("27   ·   KURPARK", "", TAR, CREAM, True), (5.044, 1.4, 2.504),
                2.02, .309, (0, 0, 90))
        m.panel(printwork("LH   ·   VR  527", "", CREAM, TAR), (5.159, 1.4, .23), .57, .128, (0, 0, 90))
        for s in (-1, 1):
            m.rail(IRON, [(4.73, 1.4+s*1.37, 2.39), (4.72, 1.4+s*1.72, 2.44),
                          (4.89, 1.4+s*1.72, 2.05)], .031, .07)
            m.box(STEEL, (4.89, 1.4+s*1.72, 1.94), (.088, .24, .38), .034)


def driver(m):
    """Old ticket punch, steering column and bare dash. Keep the centre aisle clear."""
    panel(m, IRON, (4.578, 1.81, .508), (.55, 1.62, 1.016))
    if not m.near:
        return
    m.box(TAR, (4.482, 1.74, 1.047), (.73, 1.71, .103), .031)
    m.rail(STEEL, [(4.42, 1.972, .87), (4.131, 1.972, 1.238)], .042)
    m.lathe(IRON, (4.131, 1.972, 1.238), [(.243, 0), (.274, 0), (.274, .034),
                                         (.243, .034), (.243, 0)], 24, (0, -36, 0))
    m.box(STEEL, (4.131, 1.972, 1.249), (.057, .521, .035))
    m.box(OXIDE, (4.371, 1.07, 1.234), (.287, .235, .29), .028)
    if m.fine:
        m.box(TAR, (4.219, 1.07, 1.308), (.024, .128, .017))
        m.rail(IRON, [(4.371, 1.18, 1.21), (4.37, 1.345, 1.21), (4.138, 1.345, 1.389)], .022)


def bus(m):
    """The long axis is X. Both openings face -Y, the destination display faces +X."""
    m.box("#5A5247", (0, 1.4, .012), (9.94, 2.775, .024))
    m.solid("roof", (0, 1.4, 2.52), (10.02, 2.84, .346))
    m.slab(weather(PAINT, True), (0, 1.4, 2.514), (10.067, 2.884, .36), .23)
    m.slab(weather("#D4C596", True), (0, 1.4, 2.766), (9.76, 2.606, .201), .31)
    m.slab(weather(SEA, True), (-1.71, 1.4, 2.936), (2.24, 1.8, .203), .11)
    skirt(m, 0, 2.727, 9.91, (-4.88, -3.48, -2.04, -.69, .69, 2.04, 3.48, 4.88))
    skirt(m, -4.176, .073, 1.59, (-4.88, -3.45))
    skirt(m, -.274, .073, 2.857, (-1.65, -.236, 1.089))
    skirt(m, 3.88, .073, 2.158, (2.857, 4.88))
    for side in (-1, 1):
        nose(m, side)
        for x in (-4.109, 3.532):
            wheel(m, x, side)
        if m.near:
            m.rail(GOLD, [(-4.82, 1.4+side*.889, 2.225), (4.84, 1.4+side*.889, 2.225)], .032)
            for x in (-4.65, -1.6, 1.6, 4.65):
                m.box(IRON, (x, 1.4+side*.889, 2.302), (.068, .068, .17))
    driver(m)
    if m.near:
        for x in (-3.38, -1.7, 1.154, 2.8):
            m.box(IRON, (x, .072, 1.211), (.089, .18, 2.422))
            m.rail(GOLD, [(x, .232, .492), (x, .232, 2.393)], .033)
        for x in (-2.541, 1.979):
            m.box(GOLD, (x, .061, .031), (1.595, .162, .017))
        beam(m, "#785949", (-1.49, 1.29), (1.046, 2.042), -.064, .074, .161)
        if m.fine:
            for x in (-4, -2.2, -.5, 1.3, 3.39):
                m.rail(TAR, [(x-.093, .512, 2.225), (x-.028, .512, 1.982),
                             (x+.084, .512, 1.982), (x+.145, .512, 2.225)], .017, .045)
            for x in (-2.49, -2.058, -1.626, -1.194):
                m.box(IRON, (x, 1.4, 3.043), (.173, 1.457, .026))


models = {"wald_linienbus": bus}

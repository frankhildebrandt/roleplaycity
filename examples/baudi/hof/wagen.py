"""Passable cart station with individual pushcarts, handle towards local +Z in game."""

from PIL import Image, ImageDraw

from examples.baudi.hof.druck import ALU, ASH, CREAM, DARK, GOLD, INK, OAK, PETROL, STEEL, brand, text


def cart_sign():
    image = Image.new("RGB", (872, 132), DARK)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 132, 132), fill=GOLD)
    d.line([(19, 29), (34, 29), (44, 87), (110, 87)], fill=DARK, width=9)
    d.rectangle((61, 43, 102, 74), fill=DARK)
    for x in (51, 101):
        d.ellipse((x-9, 94, x+9, 112), fill=DARK)
    text(d, (506, 67), "TRANSPORTWAGEN", 83, CREAM, 678, compact=True)
    return image


def end_panel():
    image = Image.new("RGB", (640, 196), PETROL)
    brand(image, 89, 46, 462)
    return image


def wagenbox(m):
    """Keep the entire front open below the fascia and the side rails solid."""
    m.box(DARK, (0, 0, 2.746), (3.681, 3.682, .179), .035)
    m.box(PETROL, (0, -1.667, 2.392), (3.487, .124, .533), .024)
    m.panel(cart_sign, (0, -1.746, 2.392), 3.332, .504)
    m.solid("dach", (0, 0, 2.755), (3.676, 3.678, .218))
    m.solid("blende", (0, -1.665, 2.392), (3.487, .124, .533))
    for s in (-1, 1):
        x = s*1.666
        m.solid(f"seite{s}", (x, 0, .557), (.122, 3.378, 1.114))
        for z in (.243, 1.035):
            m.box(PETROL, (x, 0, z), (.108, 3.24, .093), .018)
        for b in (-1, 1):
            y = b*1.566
            m.box(PETROL, (x, y, 1.331), (.114, .123, 2.662), .012)
            m.solid(f"pfosten{s}{b}", (x, y, 1.886), (.114, .123, 1.544))
            if m.near:
                m.box(INK, (x, y, .085), (.183, .185, .17), .018)
                m.box(GOLD, (x, y, 1.156), (.118, .142, .145))
        if m.near:
            m.box(GOLD, (s*1.812, 0, 2.749), (.075, 3.706, .153), .014)
            m.box(DARK, (x, 0, 1.872), (.079, 3.215, .797))
            m.panel(end_panel, (s*1.725, 0, 1.872), 2.518, .77, (0, 0, s*90))
            m.panel(end_panel, (s*1.609, 0, 1.872), 2.518, .77, (0, 0, -s*90))
            m.solid(f"schild{s}", (x, 0, 1.872), (.079, 3.215, .797))
        if m.fine:
            for i in range(-9, 10):
                m.box(ASH if i % 2 else OAK, (x, .155*i, .644), (.076, .127, .744))
            m.box(CREAM, (s*.89, 0, 2.648), (.141, 2.79, .043))
    m.box(PETROL, (0, 1.567, .574), (3.31, .092, 1.056))
    m.solid("rueckwand", (0, 1.567, .566), (3.21, .096, 1.132))
    if m.near:
        m.box(GOLD, (0, 1.567, 1.098), (3.312, .118, .065))
        m.box(GOLD, (0, -1.813, 2.749), (3.6, .077, .153))
    if m.fine:
        for i in range(-6, 7):
            m.box(STEEL, (i*.266, 0, 2.855), (.038, 3.62, .054))


def transportwagen(m):
    """Caster wheels, non-marking bumper, deck, load rest and a powder-coated handle."""
    m.box(PETROL, (0, 0, .249), (.763, 1.245, .109), .022)
    m.solid("platte", (0, 0, .162), (.751, 1.213, .324))
    m.solid("griff", (0, -.531, .664), (.682, .131, .682))
    if m.near:
        for i in range(-2, 3):
            m.box(ASH if i % 2 else OAK, (i*.14, 0, .304), (.128, 1.165, .035))
        m.rail(ALU, [(-.316, -.498, .262), (-.316, -.545, 1.001),
                     (.316, -.545, 1.001), (.316, -.498, .262)], .026, bend=.079)
        m.disc(GOLD, (0, -.545, 1.001), .042, .475, "+x", 12)
        for z in (.456, .829):
            m.box(PETROL, (0, -.531, z), (.642, .038, .054))
    else:
        for s in (-1, 1):
            m.box(ALU, (s*.316, -.52, .634), (.056, .073, .738))
        m.box(GOLD, (0, -.528, 1.001), (.677, .084, .088))
    for s in (-1, 1):
        for b in (-1, 1):
            x, y = s*.296, b*.467
            m.disc(INK, (x, y, .094), .094, .074, "+x", 12)
            if m.fine:
                m.disc(ALU, (x, y, .094), .052, .088, "+x", 12)
                m.box(STEEL, (x, y, .172), (.097, .099, .088))
                m.box(INK, (s*.331, b*.584, .241), (.108, .088, .067), .011)
    if m.fine:
        for i in range(-3, 4):
            m.box(STEEL, (i*.075, -.526, .642), (.012, .012, .374))
        m.box(GOLD, (0, -.556, .649), (.264, .061, .127), .017)

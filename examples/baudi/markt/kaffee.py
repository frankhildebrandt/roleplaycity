"""The bakery's twin-group espresso machine, drip tray and porcelain cups."""

from printshop import BLACK, DARK, DEEP, GOLD, MINT, PAPER, PETROL, SILVER, STEEL, WALNUT, WHITE, label


def group(m, x):
    m.disc(DARK, (x, .358, .061), .071, .052, 14)
    m.disc(SILVER, (x, .322, .061), .064, .032, 14)
    m.disc(STEEL, (x, .294, .061), .029, .028, 10)
    m.bar(BLACK, (x, .323, .112), (x + .027, .323, .281), .017, 8)
    if m.lod == 0:
        m.disc(WHITE, (x, .114, .08), .092, .019, 16)
        m.profile(PAPER, (x, .121, .08), ((0, .04), (.038, .064), (.101, .064)), 16, top=WALNUT)
        m.rail(PAPER, [(x + .039, .196, .08), (x + .09, .203, .08), (x + .098, .169, .08),
                       (x + .061, .148, .08)], .011, 6)
        for i in range(-2, 3):
            m.bar(MINT if i == 2 else BLACK, (x + i * .039, .469, .239),
                  (x + i * .039, .469, .263), .012)
    for h in (.424, .518):
        m.box(DARK, (x, h, .247), (.199, .007, .01))


def siebtraeger(m):
    m.box(DEEP, (0, .058, 0), (.869, .074, .532))
    for x in (-.367, .367):
        for z in (-.182, .182):
            m.disc(DARK, (x, .017, z), .041, .034, 8)
    m.box(DARK, (0, .233, -.137), (.843, .291, .234), front=STEEL)
    m.box(PETROL, (0, .47825, -.011), (.913, .1555, .519))
    m.box(GOLD, (0, .381, -.007), (.925, .039, .527))
    m.box(STEEL, (0, .569, 0), (.903, .026, .503))
    m.box(SILVER, (0, .098, .111), (.802, .013, .293))
    if m.lod == 2:
        return
    m.panel(label("K & K", DEEP, PAPER, (96, 48)), (0, .469, .252), .162, .086)
    for s in (-1, 1):
        group(m, s * .204)
        m.bar(DARK, (s * .382, .469, .226), (s * .382, .469, .292), .046, 12)
        m.bar(GOLD, (s * .382, .469, .291), (s * .382, .469, .298), .027, 12)
        m.rail(SILVER, [(s * .346, .395, .132), (s * .397, .304, .094), (s * .408, .159, .161)], .013)
        m.bar(GOLD, (s * .376, .584, .155), (s * .376, .656, .155), .011)
    m.bar(GOLD, (-.387, .657, .155), (.387, .657, .155), .012, 8)
    if not m.lod:
        for i in range(19):
            m.box(DARK, ((i - 9) * .039, .105, .121), (.012, .002, .227))
        for i in range(4):
            x = (i - 1.5) * .183
            m.profile(WHITE, (x, .582, -.012), ((0, .067), (.08, .062), (.11, .047)), 12)
            m.bar(PAPER, (x + .052, .606, -.012), (x + .084, .644, -.012), .014)

"""A 2.44 m fitted range with a real sink cut-out, separate tap, oven and ceramic hob."""

from finishes import ASH, BRASS, DARK, GLOW, GREEN, INK, IRON, MILK, OAK, ROSE, SAGE, TEAL, ZINC


def sink(m):
    """The worktop stops at the four sides of the enamel basin."""
    m.box(IRON, (.603, -.014, .888), (.698, .425, .024))
    for x in (.249, .957):
        m.box(ZINC, (x, -.014, .927), (.029, .453, .066))
    for y in (-.226, .198):
        m.box(ZINC, (.603, y, .925), (.679, .029, .059))
    if m.near:
        m.rail(BRASS, [(.673, .265, .938), (.673, .265, 1.20), (.673, .014, 1.20),
                       (.673, .014, 1.128)], .023, .044, sides=10)
        m.disc(INK, (.598, .029, .902), .052, .004, sides=12)
    if m.fine:
        for x, colour in ((.524, ROSE), (.823, TEAL)):
            m.disc(BRASS, (x, .272, .988), .035, .098, sides=10)
            m.disc(colour, (x, .272, 1.038), .024, .012, sides=10)


def oven(m):
    m.box(INK, (-.827, -.318, .524), (.62, .062, .691))
    m.box(IRON, (-.827, .012, .947), (.657, .515, .018), .006)
    if m.near:
        m.box("#49616A", (-.827, -.355, .491), (.511, .012, .403))
        m.box(BRASS, (-.827, -.382, .723), (.559, .066, .029))
        for x in (-.985, -.669):
            for y in (-.119, .137):
                m.disc(ZINC, (x, y, .958), .109, .004, sides=18)
                m.disc(INK, (x, y, .962), .099, .004, sides=18)
    if m.fine:
        for i in range(4):
            m.disc(ZINC, (-1.038+i*.14, -.368, .814), .031, .041, "+y", 10)
        m.box(GLOW, (-.882, -.354, .269), (.257, .016, .013))


def kitchen(m):
    m.solid("zeile", (0, 0, .469), (2.44, .68, .938))
    m.box(DARK, (0, 0, .068), (2.272, .506, .136))
    m.box(TEAL, (0, .016, .51), (2.387, .62, .748))
    for x0, x1, y0, y1 in ((-1.22, .25, -.34, .34), (.956, 1.22, -.34, .34),
                           (.25, .956, -.34, -.227), (.25, .956, .199, .34)):
        m.box(ASH, ((x0+x1)/2, (y0+y1)/2, .911), (x1-x0, y1-y0, .054))
    m.box(OAK, (0, .325, .996), (2.418, .03, .116))
    sink(m)
    oven(m)
    if not m.near:
        return
    for i in range(3):
        z = .263 + .248*i
        m.box(SAGE, (-.199, -.313, z), (.574, .038, .223), .008)
        m.box(BRASS, (-.199, -.349, z+.047), (.231, .034, .022))
    for x in (.374, .907):
        m.box(GREEN, (x, -.316, .507), (.509, .044, .702), .011)
        m.box(BRASS, (x, -.353, .779), (.188, .032, .017))
    if m.fine:
        m.box(MILK, (-.199, -.354, .429), (.342, .042, .237), .013)
        for z in (.343, .371):
            m.box(ROSE, (-.199, -.378, z), (.335, .007, .01))

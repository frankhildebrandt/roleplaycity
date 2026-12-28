"""Powder-coated street furniture, low impact guards and twin LED fixtures."""

from examples.baudi.hof.druck import ALU, AMBER, CREAM, DARK, GOLD, INK, PETROL, STEEL
from examples.glow import lamp


def poller(m):
    m.solid("rohr", (0, 0, .466), (.215, .215, .932))
    if m.lod == 2:
        m.disc(GOLD, (0, 0, .466), .11, .932, sides=24)
        return
    m.lathe(GOLD, (0, 0, 0), [(.144, 0), (.144, .068), (.105, .094), (.105, .893), (.082, .926)], 16)
    for z in (.567, .787):
        m.disc(DARK, (0, 0, z), .109, .114, sides=16)
    if m.fine:
        m.disc(CREAM, (0, 0, .794), .111, .032, sides=16)
        m.disc(INK, (0, 0, .044), .148, .048, sides=16)
        m.disc(PETROL, (0, 0, .922), .086, .022, sides=16)


def leitplanke(m):
    """Keep the low guard outside the truck's swept path."""
    m.box(STEEL, (0, 0, .594), (3.49, .113, .303), .024)
    m.solid("planke", (0, 0, .379), (3.49, .20, .758))
    for s in (-1, 1):
        x = s*1.35
        m.box(PETROL, (x, 0, .385), (.117, .148, .77))
        if m.near:
            m.box(DARK, (x, 0, .037), (.24, .216, .074), .011)
            m.box(GOLD, (s*1.663, 0, .597), (.156, .202, .356), .028)
            m.box(ALU, (0, 0, .594+s*.089), (3.224, .155, .077), .017)
        if m.fine:
            m.box(CREAM, (s*1.663, 0, .59), (.128, .215, .126))
            for y in (-.084, .084):
                for z in (.507, .684):
                    m.disc(INK, (x, y, z), .025, .023, "+y", 8)


def leuchte(m):
    """Two downward-facing strips share a warm point source at 4.63 m."""
    m.box(DARK, (0, 0, .267), (.316, .316, .534), .033)
    m.box(PETROL, (0, 0, 2.591), (.162, .162, 4.385), .012)
    m.solid("mast", (0, 0, 2.396), (.255, .255, 4.792))
    m.solid("kopf", (0, 0, 4.837), (2.662, .471, .242))
    m.box(DARK, (0, 0, 4.835), (2.662, .443, .174), .035)
    if m.lod == 2:
        m.box(lamp(CREAM), (0, 0, 4.74), (2.519, .391, .042))
        return
    m.box(GOLD, (0, 0, .57), (.278, .278, .098), .016)
    m.box(INK, (0, 0, 4.512), (.24, .24, .48), .014)
    for s in (-1, 1):
        m.box(lamp(CREAM), (s*.771, 0, 4.734), (.961, .365, .063), .012)
        m.box(GOLD, (s*1.29, 0, 4.842), (.127, .452, .149), .021)
        if m.fine:
            m.rail(ALU, [(s*.091, 0, 4.196), (s*.417, 0, 4.745)], .031)
            m.box(STEEL, (s*.082, 0, 1.024), (.019, .113, .348), .007)
            for i in range(7):
                m.box(AMBER, (s*(.426+i*.119), 0, 4.701), (.027, .266, .013))
    if m.fine:
        m.box(INK, (0, 0, .03), (.398, .398, .06), .011)
        for x in (-.157, .157):
            for y in (-.157, .157):
                m.disc(ALU, (x, y, .069), .023, .027, sides=6)

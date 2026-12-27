"""Mobile colour trolleys and loose linen for the stations and wash area."""

from material import BLACK, BRASS, CHARCOAL, CHROME, CORAL, CREAM, DEEP, GOLD, LINEN, MINT, STEEL, TEAL, WALNUT


def rollwagen(m):
    """Twin drawers, a towel shelf, swivel wheels and a raised push rail."""
    m.solid("wagen", (0, 0, .442), (.502, .404, .884))
    m.box(DEEP, (0, 0, .661), (.477, .392, .338), .021)
    m.box(WALNUT, (0, 0, .846), (.526, .427, .044), .011)
    m.box(TEAL, (0, 0, .184), (.498, .399, .055), .012)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx*.205, sy*.155
            if not m.near:
                m.box(BRASS, (x, y, .304), (.042, .042, .608))
                continue
            m.box(BRASS, (x, y, .333), (.029, .029, .55))
            m.disc(BLACK, (x, y, .057), .057, .045, "+x", 12)
            if m.fine:
                m.disc(STEEL, (x+sx*.023, y, .057), .024, .012, "+x", 10)
                m.box(CHROME, (x-sx*.029, y, .099), (.018, .051, .114))
    if m.near:
        for z in (.584, .743):
            m.box(TEAL, (0, -.2, z), (.426, .024, .139), .009)
            m.box(BRASS, (0, -.227, z+.012), (.133, .038, .017))
        m.rail(BRASS, [(-.195, .178, .856), (-.195, .193, .969),
                       (.195, .193, .969), (.195, .178, .856)], .016, .029)
    if m.fine:
        for side in (-1, 1):
            m.box(BRASS, (side*.246, .003, .889), (.023, .408, .054))
        m.box(GOLD, (0, .205, .884), (.477, .019, .038))


def farbschale(m):
    """A wide tint bowl with a resting brush. The base sits flat on the trolley."""
    m.lathe(CHARCOAL, (0, 0, 0), [(.066, 0), (.108, .077), (.106, .087),
                                  (.099, .086), (.087, .054)], sides=24)
    if m.near:
        m.disc(CORAL, (0, 0, .055), .088, .003, sides=20)
        m.box(BRASS, (.076, 0, .128), (.014, .022, .185), .004, (0, 41, 0))
        m.box(BLACK, (.033, 0, .078), (.022, .069, .067), .005, (0, 41, 0))
        if m.fine:
            for i in range(-4, 5):
                m.box(STEEL, (.007, i*.007, .063), (.008, .004, .031), turn=(0, 41, 0))


def tuecher(m):
    """Three face towels rolled around their width, ends facing the guest."""
    if not m.near:
        m.box(CREAM, (0, 0, .103), (.269, .254, .206))
        return
    for x, z, colour, piping in ((-.061, .059, LINEN, MINT), (.061, .059, MINT, TEAL),
                                 (0, .162, CREAM, BRASS)):
        m.disc(colour, (x, 0, z), .059, .232, "+y", 12)
        if m.fine:
            m.disc(piping, (x, -.082, z), .06, .016, "+y", 12)
            m.disc(piping, (x, -.117, z), .026, .004, "+y", 8)
            m.disc(colour, (x, -.12, z), .019, .004, "+y", 8)

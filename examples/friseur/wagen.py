"""Mobile colour trolleys and loose linen for the stations and wash area."""

from PIL import Image, ImageDraw

from material import BLACK, BRASS, CHARCOAL, CHROME, CORAL, CREAM, DEEP, GOLD, LINEN, MINT, STEEL, TEAL, WALNUT, veneer


def rollwagen(m):
    """Twin drawers, a towel shelf, swivel wheels and a raised push rail."""
    m.solid("wagen", (0, 0, .442), (.502, .404, .884))
    m.box(DEEP, (0, 0, .661), (.477, .392, .338), .021)
    top = m.box(WALNUT, (0, 0, .846), (.526, .427, .044), .011)
    if m.fine:
        m.top(top, veneer)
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
            m.box(BRASS, (0, -.227, z+.012), (.133, .038, .017), .006)
        m.rail(BRASS, [(-.195, .178, .856), (-.195, .193, .969),
                       (.195, .193, .969), (.195, .178, .856)], .016, .029)
    if m.fine:
        for side in (-1, 1):
            m.box(BRASS, (side*.246, .003, .889), (.023, .408, .054))
        m.box(GOLD, (0, .205, .884), (.477, .019, .038))


def farbschale(m):
    """A wide tint bowl with a resting brush. The base sits flat on the trolley."""
    lip = [(.108, .077), (.109, .084), (.106, .087)] if m.fine else [(.106, .087)]
    m.lathe(CHARCOAL, (0, 0, 0), [(.066, 0), *lip, (.099, .086), (.087, .054)], sides=32 if m.fine else 24)
    if m.near:
        m.disc(CORAL, (0, 0, .055), .088, .003, sides=20)
        m.box(BRASS, (.076, 0, .128), (.014, .022, .185), .004, (0, 41, 0))
        m.box(BLACK, (.033, 0, .078), (.022, .069, .067), .005, (0, 41, 0))
        if m.fine:
            for i in range(-4, 5):
                m.box(STEEL, (.007, i*.007, .063), (.008, .004, .031), turn=(0, 41, 0))


def roll():
    """A cross section of folded terry cloth, viewed from the open end."""
    image = Image.new("RGB", (80, 80), LINEN)
    d = ImageDraw.Draw(image)
    for radius in (36, 24, 12):
        d.arc((40-radius, 40-radius, 40+radius, 40+radius), 0, 180, MINT, 3)
        d.arc((46-radius, 46-radius, 34+radius, 34+radius), 180, 360, TEAL, 2)
    return image


def tuecher(m):
    """Three face towels rolled around their width, ends facing the guest."""
    if not m.near:
        m.box(CREAM, (0, 0, .103), (.269, .254, .206))
        return
    for x, z, colour, piping in ((-.061, .059, LINEN, MINT), (.061, .059, MINT, TEAL),
                                 (0, .162, CREAM, BRASS)):
        m.disc(colour, (x, 0, z), .059, .232, "+y", 20 if m.fine else 12)
        if m.fine:
            m.disc(piping, (x, -.082, z), .06, .016, "+y", 20)
            m.panel(roll, (x, -.117, z), .106, .106, circle=True)

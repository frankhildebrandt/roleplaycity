"""Small goods sized to their shelves. All pivots are at the bottom of the product."""

from houses import COAL, CREAM, GOLD, LEATHER


def carton(m, colour):
    m.box(colour, (0, 0, .076), (.373, .289, .152))
    if m.near:
        m.box(CREAM, (0, 0, .144), (.391, .304, .028))
        m.box(CREAM, (-.086, -.147, .078), (.143, .008, .067))
    if m.fine:
        m.disc(COAL, (.076, -.151, .087), .021, .014, "+y", 10)
        m.box(COAL, (-.111, -.153, .084), (.067, .005, .012))


def stack(m, palette, count, drape=.067):
    """Fold a pile of garments, then turn the upper cuff over the stack."""
    for i in range(count):
        colour = palette[i % len(palette)]
        h = (i+.5)*drape
        at = ((i % 3-1)*.018, (i % 2)*.014, h)
        m.box(colour, at, (.401, .335, drape-.002), .012)
        if m.fine:
            m.box(CREAM, (.119, at[1]-.169, h), (.047, .008, .024))
    if m.near:
        m.box(palette[(count-1) % len(palette)], (.105, .02, count*drape+.009),
              (.174, .254, .022), turn=(0, 0, -13))


def handbag(m, colour):
    m.drape(colour, [(0, .192, .096), (.074, .2, .103), (.247, .169, .059)], 16)
    if not m.near:
        return
    m.box(colour, (0, -.076, .194), (.316, .063, .095), .015)
    m.box(GOLD, (0, -.112, .155), (.043, .014, .039))
    m.rail(LEATHER, [(-.09, 0, .23), (-.089, 0, .364), (.089, 0, .364), (.09, 0, .23)], .015, .062)
    if m.fine:
        for x in (-.09, .09):
            m.disc(GOLD, (x, 0, .251), .022, .019, sides=8)


def pack(m, colour):
    """A top-loading hiking pack with compression webbing and a front map pocket."""
    m.drape(colour, [(0, .179, .119), (.073, .198, .141), (.391, .187, .123),
                     (.446, .157, .098)], 14)
    if not m.near:
        return
    m.slab(COAL, (0, 0, .431), (.399, .282, .08), .052)
    m.box(colour, (0, -.131, .154), (.261, .078, .174), .023)
    m.box(COAL, (0, -.169, .216), (.239, .011, .018))
    for sign in (-1, 1):
        m.box(COAL, (sign*.104, -.131, .334), (.029, .028, .179))
        m.box(GOLD, (sign*.104, -.149, .312), (.041, .013, .043))
    if m.fine:
        m.rail(COAL, [(-.062, 0, .457), (-.062, 0, .518), (.062, 0, .518), (.062, 0, .457)], .011, .024)
        m.box(CREAM, (0, -.174, .136), (.044, .013, .044), turn=(0, 45, 0))


def shirt(m, colour):
    """A buttoned, folded shirt with a standing collar in a shallow gift box."""
    m.box("#38313a", (0, 0, .2), (.33, .122, .4), .011)
    m.box(colour, (0, -.081, .193), (.305, .076, .356), .014)
    if not m.near:
        return
    for s in (-1, 1):
        m.box(CREAM, (s*.052, -.13, .334), (.096, .022, .089), turn=(0, s*33, 0))
    m.box(CREAM, (0, -.127, .155), (.02, .014, .281))
    if m.fine:
        for z in (.082, .156, .23):
            m.disc(GOLD, (0, -.139, z), .009, .008, "+y", 8)
        m.box(GOLD, (0, -.14, .097), (.309, .009, .02))

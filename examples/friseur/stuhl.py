"""Hydraulic cutting chair with a footboard, adjustable neck roll and stitched leather."""

from math import cos, radians, sin

from examples.friseur.polster import pad

from material import BLACK, BRASS, BRONZE, CHROME, DEEP, GOLD, INK, LINEN, OAK, STEEL, TEAL, WALNUT


def lift(m):
    """Turned pump housing, chrome piston and a rear hydraulic pedal."""
    if not m.near:
        m.disc(BRASS, (0, 0, .036), .37, .072, sides=32)
        m.disc(STEEL, (0, 0, .192), .093, .262, sides=24)
        return
    m.lathe(INK, (0, 0, 0), [(.351, 0), (.381, .014), (.375, .034), (.309, .071),
                             (.201, .083), (.117, .118), (.105, .229)], sides=32 if m.fine else 24)
    m.disc(BRASS, (0, 0, .043), .37, .023, sides=32 if m.fine else 24)
    m.disc(CHROME, (0, 0, .268), .071, .128)
    m.disc(BRASS, (0, 0, .222), .113, .026)
    if m.fine:
        m.disc(BRONZE, (0, 0, .103), .165, .023)
        m.disc(GOLD, (0, 0, .124), .112, .012)
        for s in (-1, 1):
            m.rail(STEEL, [(s*.082, .041, .17), (s*.104, .31, .092),
                           (s*.089, .405, .119)], .014, sides=6)
        m.disc(BLACK, (0, .404, .122), .026, .206, "+x", 10)


def armrests(m, finish):
    for s in (-1, 1):
        x = .353*s
        if not m.near:
            m.box(finish, (x, -.014, .696), (.126, .527, .081))
            m.box(BRASS, (x, -.007, .513), (.065, .348, .29))
            continue
        pad(m, finish, (x, -.014, .6555), (.126, .527, .081), .052)
        m.box(BRASS, (x, -.014, .647), (.114, .506, .025))
        m.box(WALNUT, (x, .017, .421), (.081, .454, .154), .019)
        for sign in (-1, 1):
            y = .023 + sign*.164
            m.box(BRASS, (x, y, .548), (.053, .052, .207), turn=(sign*13, 0, 0))
            if m.fine:
                m.disc(GOLD, (x+s*.04, y, .435), .024, .023, "+x", 10)
        if m.fine:
            m.box(OAK, (x+s*.043, .017, .477), (.01, .387, .01))
            m.slab(LINEN, (x, -.014, .68), (.128, .529, .006), .053)


def footboard(m):
    """Keep the non-slip tread above the 19 mm floor mats in the Klint salons."""
    m.box(BLACK, (0, -.611, .013), (.608, .443, .026), .005)
    m.box(INK, (0, -.862, .051), (.611, .112, .032), .009, (-32, 0, 0))
    if m.near:
        for x in (-.305, .305):
            m.rail(BRASS, [(x, -.191, .376), (x, -.307, .317), (x, -.484, .028),
                           (x, -.808, .026), (x, -.904, .077)], .019, .036, 6)
        m.disc(BRASS, (0, -.905, .079), .019, .617, "+x", 12)
    else:
        for x in (-.305, .305):
            m.box(BRASS, (x, -.337, .197), (.039, .039, .475), turn=(-40, 0, 0))
    if m.fine:
        for i in range(-5, 6):
            m.panel(STEEL, (0, -.609+i*.036, .027), .558, .009, (-90, 0, 0))


def back(m):
    """The back leans seven degrees, including its channels and the headrest stem."""
    angle = radians(7)

    def point(x, y, h):
        return x, .261+y*cos(angle)+h*sin(angle), .716-y*sin(angle)+h*cos(angle)

    turn = (-7, 0, 0)
    if not m.near:
        m.box(TEAL, point(0, 0, 0), (.625, .19, .524), turn=turn)
        m.box(BRASS, point(0, .063, .277), (.063, .034, .109), turn=turn)
        m.box(TEAL, point(0, .037, .389), (.331, .148, .155), turn=turn)
        return
    m.box(WALNUT, point(0, .043, 0), (.61, .095, .512), .039, turn)
    pad(m, DEEP, point(0, .015, 0), (.625, .524, .106), .092, turn)
    m.box(BRASS, point(0, .095, .008), (.061, .031, .644), .012, turn)
    pad(m, TEAL, point(0, .105, .389), (.331, .155, .148), .063, turn)
    if m.fine:
        for i in range(-3, 4):
            pad(m, TEAL, point(i*.078, -.069, .015), (.075, .403, .043), .032, turn)
        for sign in (-1, 1):
            m.box(BRASS, point(sign*.25, .094, 0), (.027, .018, .387), .005, turn)
            for h in (-.151, .151):
                m.disc(GOLD, point(sign*.25, .106, h), .016, .017, "+y", 8)
        m.box(BRONZE, point(0, .117, .206), (.163, .027, .049), .01, turn)


def stuhl(m):
    """Seat surface at 46 cm, with the sitting point 6 cm ahead of the lift."""
    m.solid("sitz", (0, .008, .529), (.825, .767, 1.058))
    m.solid("fuss", (0, -.65, .063), (.639, .549, .126))
    lift(m)
    if m.near:
        m.slab(WALNUT, (0, -.021, .35), (.677, .621, .061), .102)
        m.slab(BRASS, (0, -.021, .383), (.665, .61, .018), .097)
        pad(m, TEAL, (0, -.032, .388), (.629, .603, .072), .09)
        if m.fine:
            m.slab(LINEN, (0, -.032, .408), (.633, .606, .008), .091)
    else:
        m.box(TEAL, (0, -.028, .388), (.673, .616, .144))
    armrests(m, DEEP)
    back(m)
    footboard(m)

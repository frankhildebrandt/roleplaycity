"""Outdoor furniture inspired by the slatted chairs and sail shades on the Atlantic coast."""

from finishes import ASH, BRASS, CORAL, FOAM, INK, LINEN, NAVY, OAK, SLATE, WHITE


def chair(m):
    m.solid("chair", (0, .042, .482), (.779, .881, .964))
    for side in (-1, 1):
        x = side*.314
        m.box(NAVY, (x, -.223, .309), (.079, .092, .618))
        m.box(NAVY, (x, .098, .239475), (.07, .849, .077), turn=(-29, 0, 0))
        m.box(WHITE, (x, .014, .644), (.137, .722, .052), .014)
    for y in (-.221, .224):
        m.box(NAVY, (0, y, .389), (.639, .072, .063))
    count = 5 if m.near else 1
    for i in range(count):
        m.box(FOAM, (0, (i-(count-1)/2)*.557/count, .447), (.543, .557/count-.008, .053), .012)
    count = 7 if m.near else 3
    for i in range(count):
        x = (i-(count-1)/2)*.738/count
        h = .756-1.24*x*x
        m.box(WHITE, (x, .275+.113*h, .385+.482*h), (.738/count-.012, .054, h), .012, (-13, 0, 0))
        if m.fine:
            m.disc(BRASS, (x, .292, .592), .01, .023, "+y", 7)
    if m.near:
        m.box(NAVY, (0, .389, .696), (.733, .053, .067), turn=(-13, 0, 0))
        m.box(CORAL, (0, .193, .621), (.427, .166, .284), .041, (-14, 0, 0))


def shade(m):
    """Three strips of sailcloth alternate with open sky above the dining table."""
    for x in (-2.32, 2.32):
        for y in (-1.525, 1.525):
            m.box(OAK, (x, y, 1.321), (.143, .143, 2.642))
            m.solid(f"post_{x}_{y}", (x, y, 1.321), (.143, .143, 2.642))
            if m.near:
                m.box(INK, (x, y, .109), (.17, .17, .217))
                if m.fine:
                    m.box(ASH, (x-(.277 if x > 0 else -.277), y, 2.41),
                          (.749, .074, .089), turn=(0, 41 if x > 0 else -41, 0))
    for y in (-1.525, 1.525):
        m.box(OAK, (0, y, 2.729), (5.186, .155, .174))
    m.solid("canopy", (0, 0, 2.826), (5.182, 3.527, .15))
    for x in (-2.34, -.78, .78, 2.34):
        m.box(ASH, (x, 0, 2.878), (.134, 3.544, .124))
    for x in (-1.56, 0, 1.56):
        m.box(LINEN if x else WHITE, (x, 0, 2.829), (1.397, 3.373, .026))
        if m.near:
            for side in (-1, 1):
                m.box(SLATE, (x+side*.617, 0, 2.802), (.042, 2.891, .028))


def washing(m):
    """The hanging towels occupy the line at chest height between two solid posts."""
    for side in (-1, 1):
        x = side*1.943
        m.disc(INK, (x, 0, .995), .041, 1.99, sides=10)
        m.solid(f"post_{side}", (x, 0, .995), (.082, .082, 1.99))
        if m.near:
            m.disc(ASH, (x, 0, 2.013), .064, .052, sides=10)
    m.disc(INK, (0, 0, 1.89), .012, 3.904, "+x", 8)
    m.solid("line", (0, 0, 1.658), (3.81, .057, .505))
    for i, colour in enumerate((LINEN, CORAL, WHITE, NAVY)):
        x = (i-1.5)*.844
        height = (.768, 1.021, .879, .71)[i]
        m.box(colour, (x, 0, 1.912-height/2), (.701, .053, height), .014)
        if m.near:
            for side in (-1, 1):
                m.box(ASH, (x+.27*side, 0, 1.926), (.022, .072, .096), .004)
                for j in range(2):
                    m.box(FOAM, (x, side*.03, 1.993-height+j*.071), (.686, .007, .034))

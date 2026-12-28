"""White-oak and teak pieces for reading, dressing and listening to records."""

from functools import partial

from finishes import (ASH, BLACK, BRASS, CLAY, CORAL, FOAM, GOLD, INK, LINEN, MINT, NAVY, OAK, SEA,
                      SLATE, TEAL, TIN, WALNUT, WHITE, timber)

CEDAR = partial(timber, (183, 118, 76), True)
PALE = partial(timber, (219, 180, 134))


def wardrobe(m):
    m.solid("armoire", (0, 0, 1.084), (1.54, .615, 2.168))
    m.box(WALNUT, (0, 0, .064), (1.44, .527, .128))
    m.box(OAK, (0, .018, 1.117), (1.503, .552, 1.978))
    m.box(WALNUT, (0, .005, 2.137), (1.541, .622, .062), .018)
    for side in (-1, 1):
        x = side*.37
        m.framed(ASH, (x, -.279, 1.117), (.721, .042, 1.944), CEDAR, (.624, 1.828), .011)
        if m.near:
            m.box(BRASS, (side*.073, -.334, 1.161), (.025, .068, .348), .008)
            m.box(WALNUT, (x, -.311, .475), (.695, .022, .027))
        if m.fine:
            for i in range(4):
                m.box(INK, (x, -.309, 1.737+i*.059), (.344, .018, .027), .007)


def bookcase(m):
    """Closed backs and plinth carry most of the silhouette at distance."""
    m.solid("case", (0, 0, 1.099), (1.36, .362, 2.198))
    m.box(WALNUT, (0, .153, 1.1), (1.246, .055, 2.2))
    for side in (-1, 1):
        m.box(OAK, (side*.652, 0, 1.10), (.058, .362, 2.20))
    for row in range(6):
        z = .097+row*.415
        m.box(ASH, (0, -.021, z), (1.246, .292, .049))
        if row == 5:
            break
        if not m.near:
            m.box((NAVY, SEA, CLAY, INK, MINT)[row], (0, 0, z+.169), (1.15, .235, .289))
            continue
        for i in range(13):
            h = .217 + .021*((i*11+row*5) % 7)
            x = -.538+i*.089
            if (row, i) in ((1, 9), (3, 0), (3, 1), (3, 2)):
                continue
            colour = (CORAL, LINEN, SEA, FOAM, TEAL, NAVY, GOLD, WALNUT)[(i*5+row*9) % 8]
            m.box(colour, (x, -.011, z+.0245+h/2), (.084, .231, h))
            if m.fine:
                m.box(WHITE, (x, -.131, z+h-.025), (.065, .009, .013))


def console(m):
    m.solid("lowboard", (0, 0, .308), (2.04, .478, .616))
    for side in (-1, 1):
        m.box(WALNUT, (side*.842, 0, .084), (.094, .39, .168))
    m.box(OAK, (0, 0, .364), (2.014, .445, .392), .014)
    m.top(m.box(ASH, (0, 0, .588), (2.04, .478, .056), .012), PALE)
    m.box(INK, (0, -.236, .367), (.701, .032, .355))
    if m.near:
        for side in (-1, 1):
            m.framed(WALNUT, (side*.675, -.24, .365), (.611, .035, .362), CEDAR, (.572, .321))
            m.box(BRASS, (side*.675, -.269, .465), (.126, .023, .017))
        m.box(BLACK, (.129, -.268, .278), (.391, .032, .109))
        if m.fine:
            m.disc(TIN, (.266, -.29, .281), .026, .016, "+y", 12)
            for i in range(8):
                m.box((CORAL, SEA, WHITE, GOLD)[i % 4], (-.304+i*.029, -.266, .361), (.019, .028, .276))


def tv(m):
    m.box(INK, (0, .009, .515), (1.463, .063, .833), .018)
    m.box(BLACK, (0, -.03, .52), (1.392, .015, .768))
    m.solid("panel", (0, 0, .514), (1.463, .077, .833))
    for side in (-1, 1):
        m.box(INK, (side*.466, 0, .053), (.059, .193, .106))
    if m.near:
        m.box(SLATE, (-.432, -.041, .54), (.105, .007, .72), turn=(0, 26, 0))
        if m.fine:
            m.box(SLATE, (-.316, -.041, .487), (.023, .007, .699), turn=(0, 26, 0))
            m.disc(CORAL, (.626, -.028, .116), .006, .015, "+y", 8)

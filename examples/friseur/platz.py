"""One mirror bay. Both the console and the lit arch mount at the back edge."""

from material import BRASS, BRONZE, CREAM, DEEP, GOLD, INK, LINEN, OPAL, TEAL, WALNUT, silver, veneer


def wall_light(m, x):
    """Opal tube with a pair of spun brass ferrules and a fluted wall plate."""
    sides = 20 if m.fine else 12
    depth = .064 if m.near else .093
    m.box(DEEP, (x, -depth/2, .662), (.116, depth, .911), .022)
    m.disc(OPAL, (x, -.136, .662), .059, .672, sides=sides)
    if m.near:
        for s in (-1, 1):
            z = .662+s*.333
            m.box(BRONZE, (x, -.084, z), (.064, .128, .06))
            m.disc(BRASS, (x, -.136, z), .071, .063, sides=sides)
            if m.fine:
                m.disc(GOLD, (x, -.136, z-s*.034), .065, .012, sides=sides)
                m.disc(BRASS, (x, -.136, z+s*.057), .035, .066, sides=8)
        if m.fine:
            m.box(LINEN, (x-.012, -.192, .662), (.017, .007, .595))


def spiegel(m):
    """The silvered insert fills the head of the arch, including its curved top."""
    m.arch(DEEP, (0, 0, 0), 1.159, 1.538, .067)
    if m.near:
        m.arch(BRASS, (0, -.067, .019), 1.118, 1.495, .024)
        m.arch(INK, (0, -.091, .043), 1.063, 1.44, .012)
        if m.fine:
            m.arch(GOLD, (0, -.103, .052), 1.043, 1.421, .009)
    m.arch(silver, (0, -.114, .064), 1.021, 1.4)
    for x in (-.697, .697):
        wall_light(m, x)
    if m.fine:
        m.box(BRASS, (0, -.098, .032), (1.207, .083, .041), .008)


def konsole(m):
    """A drawer bridge over a free knee space. Worktop at 0.932 m."""
    m.solid("platte", (0, -.266, .809), (1.675, .532, .246))
    m.solid("stock", (.553, -.232, .344), (.501, .464, .688))
    m.box(WALNUT, (.553, -.236, .398), (.49, .448, .773), .013)
    m.box(WALNUT, (0, -.237, .788), (1.605, .461, .203), .012)
    m.box(CREAM, (0, -.266, .899), (1.685, .532, .066), .014)
    if not m.near:
        return
    m.box(INK, (.553, -.222, .051), (.449, .403, .102))
    m.box(BRASS, (0, -.26, .859), (1.659, .514, .022))
    m.box(BRASS, (-.693, -.039, .537), (.067, .072, .359))
    m.rail(BRONZE, [(-.693, -.056, .393), (-.693, -.371, .689)], .023, sides=8)
    for x, z, width, h in ((-.254, .773, 1.066, .142), (.553, .773, .452, .142),
                           (.553, .555, .452, .261), (.553, .258, .452, .271)):
        m.panel(veneer, (x, -.47, z), width, h)
        m.box(BRASS, (x, -.498, z+.01), (.215, .021, .021), .007)
        if m.fine:
            for dx in (-.088, .088):
                m.box(BRONZE, (x+dx, -.482, z+.01), (.018, .031, .018))
    if m.fine:
        m.box(TEAL, (0, -.026, .964), (1.62, .047, .081), .009)
        m.box(GOLD, (0, -.052, .997), (1.62, .012, .013))


def regal(m):
    """Glazed retail shelves inside a walnut arch. The back is flush to the wall."""
    m.solid("regal", (0, -.191, 1.171), (1.613, .382, 2.342))
    m.arch(WALNUT, (0, 0, .012), 1.613, 2.366, .075)
    m.arch(TEAL, (0, -.075, .05), 1.482, 2.249, .016)
    m.box(DEEP, (0, -.219, .322), (1.603, .426, .644), .012)
    for z in (.646, 1.026, 1.406, 1.786):
        w = 1.607 if z < 1.6 else 1.44
        m.box(WALNUT, (0, -.237, z-.026), (w, .365, .052))
        if m.near:
            m.box(BRASS, (0, -.42775, z-.016), (w, .0165, .014))
    if m.near:
        for s in (-1, 1):
            m.disc(BRASS, (s*.728, -.363, 1.217), .016, 1.177, sides=16 if m.fine else 12)
            m.panel(veneer, (s*.393, -.435, .322), .737, .521)
            m.box(BRASS, (s*.113, -.467, .316), (.018, .064, .161), .006)
        if m.fine:
            for x, h in ((0, .279), (.09, .205), (.18, .133), (-.09, .205), (-.18, .133)):
                m.box(GOLD, (x, -.101, 2.032+h/2), (.033, .023, h))


def wandbord(m):
    """Wall-hung shampoo shelf with two triangular braces. Top at 0.248 m."""
    m.box(WALNUT, (0, -.172, .224), (1.499, .344, .048), .009)
    for x in (-.591, .591):
        m.box(BRONZE, (x, -.023, .1), (.061, .043, .2), .008)
        if m.fine:
            m.disc(BRASS, (x, -.047, .108), .012, .012, "+y", 12)
        if m.near:
            m.rail(BRASS, [(x, -.038, .034), (x, -.237, .202)], .012)
    if m.near:
        m.box(BRASS, (0, -.346, .215), (1.483, .014, .016))
        if m.fine:
            m.panel(veneer, (0, -.172, .249), 1.467, .314, (-90, 0, 0))

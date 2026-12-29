"""Portable garment rail, collared shirts and a pressing table for finishing dry linen."""

from math import cos, sin, tau

import greenware as gw

from paint import BRASS, CORAL, GOLD, INK, IVORY, OAK, SEA, STEEL, TEAL, WHITE


def rail(m):
    """The rail takes three separate broadside hangers, or a full row facing sideways."""
    m.solid("rack", (0, 0, .955), (2.18, .56, 1.91))
    m.disc(BRASS, (0, 0, 1.91), .024, 2.26, "+x", 16)
    m.box(TEAL, (0, 0, .258), (2.144, .444, .051), .012)
    for x in (-1.059, 1.059):
        m.box(INK, (x, 0, .124), (.069, .56, .046))
        m.disc(TEAL, (x, 0, 1.013), .029, 1.856, sides=12)
        for y in (-.212, .212):
            m.disc(INK, (x, y, .056), .056, .052, "+x", 16)
            if m.near:
                m.disc(STEEL, (x, y, .056), .028, .063, "+x", 12)
        if m.near:
            for z in (.449, 1.813):
                m.disc(BRASS, (x, 0, z), .035, .106, sides=12)
            if m.fine:
                m.oval(GOLD, (x, 0, 1.956), (.042, .042, .042))


def cloth(m, paint, rows):
    """Taper a cloth tube through horizontal rings. Short ripples break the hemline."""
    points, faces = [], []
    n = m.sides(24)
    for row, (x, z, width, depth) in enumerate(rows):
        for i in range(n):
            angle = i * tau / n
            wave = .006 * sin(5 * angle) if m.fine else 0
            points.append((x + width * cos(angle), depth * sin(angle) + wave, z + wave))
            j, k = row * n + i, row * n + (i + 1) % n
            if row:
                faces.extend(((j - n, k - n, k), (j - n, k, j)))
    last = len(points) - n
    for i in range(1, n - 1):
        faces.extend(((0, i + 1, i), (last, last + i, last + i + 1)))
    m.put(paint, gw.mesh(points, faces, crease_deg=40))


def shirt(m, colour):
    """The hook sits 92 cm above the hem. A contrasting collar frames the button placket."""
    m.rail(BRASS, [(0, 0, .782), (0, 0, .854), (0, .038, .911), (0, .025, .952),
                   (0, -.024, .952), (0, -.037, .921)], .008, .015, 6)
    if not m.near:
        m.box(colour, (0, 0, .39), (.574, .092, .774))
        return
    m.rail(OAK, [(-.219, 0, .689), (0, 0, .804), (.219, 0, .689)], .016, .026, 6)
    cloth(m, colour, [(0, .01, .237, .071), (0, .346, .198, .064), (0, .59, .208, .074),
                       (0, .708, .187, .063), (0, .772, .085, .047)])
    for s in (-1, 1):
        cloth(m, colour, [(.26*s, .108, .042, .046), (.245*s, .436, .053, .057),
                           (.221*s, .633, .065, .061), (.164*s, .724, .036, .045)])
        m.box(IVORY, (.26*s, 0, .108), (.088, .093, .074), .012)
        m.box(WHITE, (.054*s, -.049, .738), (.088, .038, .103), .008, (0, 29*s, 0))
    m.box(IVORY, (0, -.076, .356), (.025, .012, .68))
    if m.fine:
        m.box(WHITE, (.112, -.071, .532), (.104, .012, .118), .004)
        for i in range(6):
            m.disc(INK, (0, -.089, .093 + i * .109), .009, .008, "+y", 8)


def table(m):
    m.solid("table", (0, 0, .458), (2.135, .91, .916))
    m.box(TEAL, (0, 0, .855), (2.12, .884, .058), .014)
    m.box(IVORY, (0, 0, .884), (2.18, .94, .072), .027)
    m.box(OAK, (0, 0, .254), (1.934, .747, .036), .012)
    for x in (-.937, .937):
        for y in (-.342, .342):
            m.box(TEAL, (x, y, .419), (.068, .068, .838))
            if m.near:
                m.box(INK, (x, y, .042), (.083, .083, .084), .009)
        if m.fine:
            m.box(BRASS, (x, 0, .635), (.038, .678, .037))


def iron(m):
    """A low steam iron with a polished sole and coiled lead, nose to the left."""
    sole = [(-.169, 0), (-.049, -.062), (.131, -.072), (.139, 0), (.131, .072), (-.049, .062)]
    m.put(STEEL, gw.loft([sole], .018))
    m.put(WHITE, gw.loft([sole], .041, at=(0, 0, .018)))
    m.box(SEA, (.041, 0, .074), (.188, .117, .056), .022)
    m.box(TEAL, (.094, 0, .116), (.052, .093, .097), .015)
    m.rail(TEAL, [(-.108, 0, .043), (-.054, 0, .15), (.092, 0, .15)], .022, .053)
    if m.near:
        m.disc(IVORY, (.008, 0, .107), .033, .018, sides=16)
        m.box(CORAL, (-.044, 0, .176), (.044, .026, .017), .006)
        if m.fine:
            m.rail(INK, [(.124, 0, .116), (.177, 0, .12), (.204, 0, .008),
                         (.245, .119, .008), (.173, .172, .008), (.116, .14, .008),
                         (.202, .095, .009), (.274, .134, .009)], .005, .011, 6)

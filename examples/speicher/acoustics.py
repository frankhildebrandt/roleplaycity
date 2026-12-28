"""Portable studio fittings, modelled around their wall or ceiling mounting planes."""

from math import cos, radians, sin

import greenware as gw

from examples.cladding import open_box
from examples.glow import lamp
from finishes import ASH, BRASS, COCOA, FELT, GOLD, INK, IRON, IVORY, NUT, OAK, SLATE, STEEL


def absorber(m):
    """Linen over mineral wool, divided by oak fins of alternating depth."""
    m.box(INK, (0, -.047, 1.06), (1.22, .094, 2.12))
    m.box(SLATE, (0, -.104, 1.06), (1.14, .02, 2.024))
    count = (13, 7, 3)[m.lod]
    for i in range(count):
        x = (i-(count-1)/2)*1.13/count
        depth = .028 if i % 2 else .057
        m.put(ASH if i % 3 else OAK, open_box((.59/count, depth, 1.989), "+y", at=(x, -.114-depth/2, 1.06)))
    if m.fine:
        m.box(BRASS, (0, -.098, .027), (.182, .008, .035))


def diffuser(m):
    """Shallow and deep wells in a two-dimensional quadratic residue pattern."""
    m.box(COCOA, (0, -.044, .628), (2.47, .088, 1.256))
    rows = (8, 4, 2)[m.lod]
    step = 1.2/rows
    for i in range(2*rows):
        for j in range(rows):
            residue = (i*i+j*j) % 7
            d = .027+residue*.029
            colour = (NUT, ASH, OAK, BRASS)[(i+j+residue) % 4]
            at = ((i+.5)*step-1.2, -.088-d/2, .028+(j+.5)*step)
            m.put(colour, open_box((step-.011, d, step-.011), "+y", at=at))


def cloud(m):
    """Twin diffusers underneath a cable-suspended felt cloud."""
    m.box(IRON, (0, 0, -.586), (2.08, .894, .122))
    m.box(FELT, (0, 0, -.659), (1.998, .814, .024))
    for sign in (-1, 1):
        m.box(lamp(IVORY), (0, .292*sign, -.686), (1.882, .089, .03))
        m.box(STEEL, (.866*sign, 0, -.2625), (.024, .024, .525))
        if m.near:
            m.box(OAK, (0, .454*sign, -.586), (2.1, .014, .124))
            if m.fine:
                for i in range(6):
                    m.box(SLATE, ((i+.5)*.164*sign, 0, -.682), (.044, .427, .022))


def truss(m):
    """A triangular aluminium truss and four downward-angled cans with different gels."""
    for y, z in ((-.17, -.51), (.17, -.51), (0, -.226)):
        m.disc(STEEL, (0, y, z), .035, 5.67, "+x", 10)
    for x in (-2.52, 2.52):
        m.disc(INK, (x, 0, -.113), .024, .226, sides=8)
    if m.near:
        for i in range(10):
            x = (i-4.5)*.56
            for y in (-.17, .17):
                m.rail(STEEL, [(x-.28, y, -.51), (x, 0, -.226), (x+.28, y, -.51)], .018, sides=5)
    for i, colour in enumerate(("#FF7855", "#89DBF5", GOLD, "#66CED1")):
        x = (i-1.5)*1.427
        tilt = radians(-25)
        m.box(INK, (x, 0, -.525), (.093, .403, .058))
        for sign in (-1, 1):
            m.box(IRON, (x+sign*.181, 0, -.672), (.033, .067, .313))
        for z, r, h, tone in ((-.173, .158, .36, INK), (-.2, .182, .055, STEEL), (-.224, .156, .024, colour)):
            at = (x, -z*sin(tilt), -.813+z*cos(tilt))
            m.put(tone, gw.cylinder(r, h, sides=m.sides(16), at=at, turn=(-25, 0, 0)))
        if m.fine:
            m.disc(BRASS, (x, 0, -.801), .04, .424, "+x", 12)
            for sign in (-1, 1):
                m.box(INK, (x+sign*.171, -.128, -1.061), (.012, .178, .186), turn=(-25, -19*sign, 0))

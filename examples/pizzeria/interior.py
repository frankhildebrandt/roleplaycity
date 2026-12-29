"""Kitchen pass, stair enclosure and service rooms. Keep adjacent skins clear of sliding panels."""

from examples.cladding import open_box
from palette import (BACK, BRASS, COFFEE, CREAM, GOLD, HALF, HEIGHT, ICE, IRON,
                     MOSS, OAK, PASS, PINE, PLASTER, RUN, SALT, SERVICE, STAIRS, STEEL, cotto, tiles)

JAMB, HEAD = .608, 2.45


def slab(m, x1, x2, a, b, finish, clearance=0):
    """Stop the top collision short of the stair nosing by one player radius."""
    w, d = x2-x1, b-a
    x, y = (x1+x2)/2, (a+b)/2
    m.put(CREAM, open_box((w, d, .20), "+z", at=(x, y, -.088)))
    m.solid(f"slab_{len(m.boxes)}", (x, y-clearance/2, -.088), (w, d-clearance, .20))
    if finish == cotto:
        m.panel(cotto, (x, y, .012), w, d, (-90, 0, 0), (w/.82, d/.82))
    else:
        m.panel(finish, (x, y, .012), w, d, (-90, 0, 0))


def deck(m):
    slab(m, -HALF, HALF, .15, PASS, cotto)
    slab(m, -HALF, -6, PASS, BACK, ICE)
    slab(m, -6, -4, PASS, STAIRS-RUN, COFFEE, .415)
    slab(m, -6, -4, STAIRS, BACK, ICE)
    for edge in (-5.957, -4.043):
        m.box(OAK, (edge, STAIRS-RUN/2, -.09), (.157, RUN, .245))
        m.box(BRASS, (edge, STAIRS-RUN/2, -.026), (.168, RUN, .017))
    slab(m, -4, HALF, PASS, SERVICE, SALT)
    slab(m, -4, 4.55, SERVICE, BACK, ICE)
    slab(m, 4.55, HALF, SERVICE, BACK, OAK)
    if m.near:
        for i in range(-4, 11):
            x = i*.76
            m.box(STEEL, (x, 9.55, .013), (.009, 4.5, .002))
        for i in range(1, 6):
            m.box(STEEL, (2.35, PASS+i*.75, .014), (12.68, .01, .002))


def panel(m, x, y, w, d, colour=CREAM, bottom=0):
    at, size = (x, y, (bottom+HEIGHT)/2), (w, d, HEIGHT-bottom)
    m.solid(f"partition_{len(m.boxes)}", at, size)
    m.put(colour, open_box(size, "+z", at=at))


def portal(m, a, b, x, y, colour=CREAM):
    """A 16 cm void between two wall skins takes the panel and both recessed pulls."""
    for left, right in ((a, x-JAMB), (x+JAMB, b)):
        u, w = (left+right)/2, right-left
        m.solid(f"pier_{len(m.boxes)}", (u, y, HEIGHT/2), (w, .24, HEIGHT))
        for side in (-1, 1):
            m.box(colour, (u, y+side*.10, HEIGHT/2), (w, .04, HEIGHT))
            if m.near:
                m.box(PINE, (u, y+side*.126, .102), (w, .012, .18))
    panel(m, x, y, 2*JAMB, .24, colour, HEAD)
    for sign in (-1, 1):
        m.box(PINE, (x+sign*(JAMB+.051), y, HEAD/2), (.102, .31, HEAD))
        if m.fine:
            m.box(BRASS, (x+sign*(JAMB+.052), y-.165, HEAD/2), (.025, .02, HEAD))
    m.box(PINE, (x, y, HEAD+.06), (1.51, .31, .12))


def splashbacks(m):
    """Glazed strips above the prep run, the cooker and the basin."""
    m.panel(tiles, (8.695, 9.55, 1.447), 4.26, 1.074, (0, 0, -90), (4, 1))
    m.panel(tiles, (6.15, 7.426, 1.447), 5.10, 1.074, (0, 0, 180), (4.75, 1))
    m.panel(tiles, (1.01, 11.674, 1.447), 3.40, 1.074, tiles=(3.17, 1))
    m.panel(tiles, (-6.107, 9.936, .93), 5.053, 1.83, (0, 0, -90), (4.75, 1.7))
    m.panel(tiles, (-4.574, 15.093, 1.513), 8.243, 2.996, tiles=(7, 2.5))


def partitions(m):
    deck(m)
    portal(m, -HALF, -6, -7.95, PASS)
    panel(m, -6, 9.92, .20, 5.48, PLASTER)
    panel(m, -4, 9.55, .20, 4.74, PLASTER)
    panel(m, -5, PASS, 1.80, .24, PLASTER, 2.57)
    panel(m, -6.29, 12.57, 4.82, .24, ICE)
    panel(m, -4, 12.185, .20, .53, ICE)
    portal(m, -3.90, -1.02, -2.98, PASS)
    panel(m, 1.29, PASS, 4.62, .24, PINE, 2.70)
    panel(m, 6.15, PASS, 5.10, .24, CREAM)
    portal(m, -3.90, -.35, -2.83, SERVICE, ICE)
    portal(m, -.35, 4.55, 3.40, SERVICE)
    portal(m, 4.55, HALF, 5.75, SERVICE)
    for x in (-.35, 4.55):
        panel(m, x, (SERVICE+.12+BACK)/2, .20, BACK-SERVICE-.12)
    if m.near:
        splashbacks(m)
        for side in (-1, 1):
            for z, h, finish in ((.42, .80, PINE), (.88, .12, MOSS), (.96, .04, GOLD)):
                m.box(finish, (side*8.669, 3.66, z), (.062, 7.015, h))
            for i in range(1, 15):
                m.box(MOSS, (side*8.63, i*.49, .425), (.024, .065, .74))
        m.box(BRASS, (1.29, PASS-.144, 2.744), (4.62, .048, .052))
        m.box(COFFEE, (1.29, PASS, 2.82), (4.74, .44, .092))
        for x in (-5.85, -4.15):
            m.box(PINE, (x, PASS-.166, 1.285), (.10, .092, 2.57))
        m.box(PINE, (-5, PASS-.166, 2.63), (1.97, .118, .12))


def slider(m):
    """A single painted leaf with brass pulls, centred on the track."""
    size = 2*JAMB, .082, 2.42
    m.box(PINE, (0, 0, 1.21), size)
    m.solid("leaf", (0, 0, 1.21), size)
    for s in (-1, 1):
        m.box(MOSS, (0, s*.045, 1.25), (1.08, .008, 2.18))
        m.box(BRASS, (0, s*.047, .072), (1.18, .012, .096))
        if m.near:
            for z, height in ((.62, .80), (1.73, 1.08)):
                m.box(PINE, (0, s*.052, z), (.92, .008, height))
            for x in (-.482, .482):
                m.box(IRON, (x, s*.056, 1.11), (.09, .012, .294))
                m.box(GOLD, (x, s*.064, 1.11), (.035, .012, .225), .005)
            if m.fine:
                for x in (-.25, 0, .25):
                    m.box(MOSS, (x, s*.061, 1.73), (.203, .010, .96))

"""Showroom envelope. The threshold is at (0, 0), the rear wall at Y=16."""

from dach import roof
from examples.cladding import open_box
from oberflaechen import brick, cladding, limestone


def windows(m, name, centre, length, bays, side=0):
    """The camera can see through the openings above the low sills."""
    x0, y0 = centre

    def point(u, v, z):
        return (x0+side*v, y0+u, z) if side else (x0+u, y0-v, z)

    def size(w, d, h):
        return (d, w, h) if side else (w, d, h)

    span = length - (.46 if side else .45)
    m.box("petrol", point(0, 0, .233), size(span, .318, .466))
    m.box("navy", point(0, 0, 3.927), size(span, .33, .85))
    m.solid(name, point(0, 0, .279), size(length, .398, .558))
    m.solid(name+"_sturz", point(0, 0, 3.927), size(length, .33, .85))
    for j in range(1, bays):
        u = length*(j/bays-.5)
        m.box("navy", point(u, 0, 1.995), size(.103, .153, 3.067))
        m.solid(f"{name}_{j}", point(u, 0, 1.985), size(.103, .153, 3.06))
        if not m.lod:
            m.box("turquoise", point(u, .085, 1.987), size(.045, .032, 2.934))
    if m.lod == 2:
        return
    for z, paint, w, h in ((.09, "navy", .38, .166), (.45, "gold", .355, .036),
                           (.51, "cream", .456, .098), (3.025, "navy", .124, .102),
                           (3.495, "oak", .39, .119), (4.146, "turquoise", .369, .053)):
        m.box(paint, point(0, 0, z), size(span, w, h))
    if not m.lod:
        for i in range(2*bays):
            u = length*((i+.5)/(2*bays)-.5)
            m.box("lagoon", point(u, .16, .298), size(length/(2*bays)-.09, .031, .207))
            m.box("petrol", point(u, .18, .298), size(length/(2*bays)-.139, .021, .147))
        for i in range(bays):
            u = length*((i+.5)/bays-.5)
            m.box("lagoon", point(u, 0, 3.259), size(.053, .077, .403))
            m.box("petrol", point(u, .194, 3.83), size(length/bays-.047, .084, .49))


def pier(m, x, y, name, width=.505):
    m.box("cream", (x, y, 2.18), (.454, .461, 4.36))
    m.solid(name, (x, y, 2.17), (width, .505, 4.34))
    if m.lod < 2:
        for z, w, h, paint in ((.266, .54, .532, "navy"), (.56, .545, .069, "gold"),
                               (3.46, .525, .135, "oak"), (4.154, .55, .243, "cream")):
            m.box(paint, (x, y, z), (w, w, h))
    if not m.lod:
        for dx in (-.12, 0, .12):
            m.box("ash", (x+dx, y-.241, 1.99), (.053, .041, 2.75))


def entrance(m):
    m.box("navy", (0, 0, 3.697), (3.491, .405, 1.316))
    m.solid("eingang", (0, 0, 3.697), (3.946, .405, 1.316))
    m.slab("lagoon", (0, -.685, 3.168), (5.892, 1.865, .243), .482)
    m.solid("vordach", (0, -.685, 3.154), (5.86, 1.865, .393))
    if m.lod == 2:
        return
    m.slab("gold", (0, -.685, 3.05), (5.904, 1.875, .064), .482)
    m.slab("cream", (0, -.685, 2.99), (5.765, 1.801, .083), .476)
    for s in (-1, 1):
        m.box("petrol", (s*1.723, 0, 1.48), (.097, .365, 2.96))
        if m.lod == 0:
            m.box("gold", (s*1.738, -.186, 1.485), (.023, .017, 2.898))
            m.rail("gold", [(s*2.35, -1.407, 3.259), (s*2.346, -.145, 3.558)], .024)
            for x in (.47, 1.61):
                m.disc("gold", (s*x, -1.172, 2.943), .116, .03, sides=12)
                m.disc("white", (s*x, -1.172, 2.921), .088, .023, sides=12)


def rear(m):
    """Recess the masonry behind the annex trim. The finished openings stay 1.36 × 2.44 m."""
    recess = .02 if m.lod < 2 else 0
    for name, x, w in (("links", -8.76, 6.56), ("mitte", 0, 8.24), ("rechts", 8.76, 6.56)):
        m.solid("nord_"+name, (x, 16, 2.185), (w, .321, 4.37))
        m.box("cream", (x, 16, 2.185), (w-2*recess, .321, 4.37))
        if m.lod < 2:
            m.box("petrol", (x, 15.78, .491), (w-.12, .135, .965))
            m.box("ash", (x, 15.765, .979), (w-.08, .205, .082))
    for s in (-1, 1):
        x = s*4.8
        m.box("cream", (x, 16, 3.405+recess/2), (1.36+2*recess, .321, 1.93-recess))
        m.solid(f"durchgang_{s}", (x, 16, 3.405), (1.36, .321, 1.93))
        if m.lod < 2:
            m.panel("klinker", (s*9.41, 16.185, 2.162), 5.22, 4.303, turn=(0, 0, 180), repeat=(3.5, 3))
            m.box("cream", (s*8, 16.197, 2.136), (.25, .093, 4.272))
    if m.lod < 2:
        m.panel("holz", (0, 15.817, 2.14), 7.98, 4.28, repeat=(9, 2))
        m.panel("klinker", (0, 16.185, 3.892), 13.6, .84, turn=(0, 0, 180), repeat=(9, .58))


def walls(m):
    for s, label in ((-1, "west"), (1, "ost")):
        pier(m, s*1.9725, 0, "tuer_"+label, .595)
        pier(m, s*11.833, 0, "ecke_"+label)
        windows(m, "front_"+label, (s*6.903, 0), 9.858, 3)
    windows(m, "west", (-11.835, 6), 12, 4, -1)
    windows(m, "ost", (11.835, 4.48), 8.96, 3, 1)
    pier(m, -11.835, 12, "westwand")
    pier(m, 11.835, 8.891, "tor_sued")
    pier(m, 11.835, 14.11, "tor_nord")
    m.box("petrol", (11.835, 11.5, 3.865), (.444, 5.2, .953))
    m.solid("torsturz", (11.835, 11.5, 3.865), (.444, 5.2, .953))
    for s, y, length, name in ((-1, 14, 4, "lagerwand"), (1, 15, 2, "torwand")):
        m.box("cream", (s*11.835, y, 2.169), (.334, length, 4.338))
        m.solid(name, (s*11.835, y, 2.169), (.334, length, 4.338))
    if m.lod < 2:
        m.images.update(klinker=brick(), holz=cladding())
        for s, length in ((-1, 4), (1, 2)):
            m.panel("klinker", (s*12.029, 16.11-length/2, 2.147), length+.12, 4.27,
                    turn=(0, 0, 90*s), repeat=(length/1.5, 3))
            m.box("cream", (s*11.953, 16.06, 2.136), (.232, .361, 4.272))
        for y in (8.98, 14.031):
            m.box("gold", (12.073, y, 1.954), (.065, .13, 2.84))
            m.box("gold", (11.59, y, 1.954), (.065, .13, 2.84))
    rear(m)


def halle(m):
    m.add("sand", open_box((24.05, 16.32, .126), "+z"), (0, 8, -.051))
    m.images["platten"] = limestone()
    m.panel("platten", (0, 8, .012), 24.05, 16.32, turn=(-90, 0, 0), repeat=(6, 4))
    if m.lod < 2:
        for s in (-1, 1):
            for x, w, paint in ((1.404, .068, "lagoon"), (1.51, .022, "honey")):
                m.box(paint, (s*x, 5.12, .014), (w, 10.245, .002))
    entrance(m)
    walls(m)
    roof(m)

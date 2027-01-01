"""The open garage beside the annexe: 6.2 m wide, 8.4 m deep. The guest arrives at -Y, the brick wall stands at +X."""

from colours import ALU, ANTHRACITE, CHARCOAL, SOOT, SPOT, SPRUCE, WHITE, ZINC
from cloth import sheet
from prints import black_tarp, blocks, blue_tarp, brick, cladding, green_tarp, slats

LEFT, RIGHT, FRONT, BACK = -3.04, 3.1, -4.14, 4.14
CLEAR, POSTS = 2.5, (-4.14, -2.1, 0, 2.1, 4.14)


def roof(m):
    """A flat roof behind a deep metal fascia, with a gutter on the flag side."""
    m.box(CHARCOAL, (.02, 0, 2.66), (6.56, 8.86, .3), .01)
    m.box(ANTHRACITE, (.02, -4.47, 2.68), (6.64, .07, .42), .012)
    m.box(ANTHRACITE, (.02, 4.47, 2.68), (6.64, .07, .42), .012)
    m.box(ANTHRACITE, (-3.28, 0, 2.68), (.05, 8.9, .42), .012)
    m.box(ZINC, (.02, -4.47, 2.9), (6.68, .13, .03), .008)
    m.box(ZINC, (.02, 4.47, 2.9), (6.68, .13, .03), .008)
    m.panel(cladding, (0, 0, CLEAR+.005), 6.1, 8.3, (90, 0, 0), (6, 8))
    if m.near:
        m.rail(ZINC, [(-3.39, -4.5, 2.74), (-3.39, 4.5, 2.74)], .07, sides=12)
        for i in range(12 if m.fine else 6):
            x, y = ((i % 3)-1)*1.9, (i//3-1.5)*2.05
            m.disc(WHITE, (x, y, CLEAR-.004), .062, .012, sides=16)
            m.disc(SPOT, (x, y, CLEAR-.011), .04, .006, sides=12)
    if m.fine:
        for i in range(7):
            m.disc(ALU, (-2.8+i*.93, -4.51, 2.62), .009, .01, "+y", 6)


def downpipe(m):
    """The zinc pipe leaves the gutter with an offset bend and runs to the ground."""
    path = [(-3.39, -4.42, 2.7), (-3.3, -4.5, 2.5), (-3.02, -4.56, 2.28), (-3.02, -4.56, .06)]
    m.rail(ZINC, path, .05, .09 if m.near else 0, 14)
    if m.fine:
        for z in (2.05, 1.05, .16):
            m.disc(ALU, (-3.02, -4.56, z), .057, .035, sides=14)


def frame(m):
    """Charcoal posts and beams carry the ceiling."""
    for y in POSTS:
        m.box(CHARCOAL, (LEFT, y, 1.25), (.13, .13, 2.5), .006)
    for x in (-1.1, 1.66, 2.96):
        m.box(CHARCOAL, (x, BACK, 1.25), (.13, .13, 2.5), .006)
    m.box(CHARCOAL, (1.66, FRONT, 1.25), (.12, .13, 2.5), .006)
    m.box(CHARCOAL, (LEFT, 0, 2.4), (.15, 8.4, .2), .006)
    for y in (FRONT, BACK):
        m.box(CHARCOAL, (0, y, 2.4), (6.1, .15, .2), .006)
    m.box(CHARCOAL, (0, 0, 2.43), (6.1, .12, .14), .006)


def walls(m):
    """White boards between the posts, upright ones behind the screen and a strip of daylight above them."""
    for a, b in zip(POSTS, POSTS[1:]):
        m.box(WHITE, (LEFT, (a+b)/2, 1.03), (.04, b-a-.16, 1.94), .004)
        m.panel(slats, (LEFT+.023, (a+b)/2, 1.03), b-a-.17, 1.93, (0, 0, 90), (2, 2))
    sheet(m, blue_tarp, (LEFT+.005, 0, 2.31), (8.2, .33), (0, 0, 90), 9, .012, cells=(44, 3), tiles=(6, .25))
    m.box(WHITE, (-.72, BACK, 1.19), (4.62, .04, 2.34), .004)
    m.panel(cladding, (-.72, BACK-.023, 1.19), 4.61, 2.33, None, (5, 1))
    m.panel(cladding, (-.72, BACK+.023, 1.19), 4.61, 2.33, (0, 0, 180), (5, 1))
    m.solid("slats", (LEFT, 0, 1.25), (.14, 8.4, 2.5))
    m.solid("back", (-.69, BACK, 1.25), (4.82, .14, 2.5))
    m.solid("front", (-.7, FRONT, 1.25), (4.82, .14, 2.5))
    m.solid("roof", (.02, 0, 2.69), (6.6, 9, .42))


def annexe(m):
    """The brick wall of the annexe runs past the carport and ends in a pier on both sides."""
    wall = (RIGHT+.17, 0, 1.52)
    m.box("#B9795C", wall, (.3, 9.2, 3.04))
    for side in (-1, 1):
        m.panel(brick, (wall[0]+side*.153, 0, 1.52), 9.2, 3.04, (0, 0, 90*side), (9.2, 5))
        m.panel(brick, (wall[0], side*4.603, 1.52), .3, 3.04, (0, 0, 0 if side < 0 else 180), (.3, 5))
    m.box(ANTHRACITE, (wall[0], 0, 3.07), (.42, 9.34, .06), .01)
    m.solid("brick", wall, (.3, 9.2, 3.04))


def tarps(m):
    """Black inside and green outside. Spruce battens press both tarps against the beam."""
    sheet(m, green_tarp, (-.72, FRONT-.1, 2.34), (4.66, 2.28), None, 7, .03, .05, tiles=(3, 1.5))
    sheet(m, black_tarp, (-.72, FRONT+.09, 2.34), (4.66, 2.3), (0, 0, 180), 8, .035, .03, tiles=(3, 1.5))
    sheet(m, blue_tarp, (2.98, FRONT-.03, 2.3), (.34, 2.24), None, 2, .03, .02, cells=(12, 10), tiles=(.25, 1.5))
    for x, w in ((-2.1, 1.8), (.55, 2.1), (2.35, 1.16)):
        m.box(SPRUCE, (x, FRONT-.125, 2.31), (w, .03, .06), .004)
    m.box(SPRUCE, (-2.99, FRONT-.13, 1.16), (.06, .03, 2.3), .004)
    m.box(SPRUCE, (1.68, FRONT-.13, 1.16), (.05, .03, 2.28), .004)
    m.box(SPRUCE, (-.72, FRONT+.13, .05), (4.5, .05, .05), .004)


def yard(m):
    """Grey block paving from the terrace of the villa to the fence. It shares the origin of the carport."""
    for x, y, w, d in ((-2, .3, 11.4, 9.8), (-6.3, -7.9, 2.8, 6.6), (-.6, -9.6, 8.6, 3.2), (3, -6.3, 1.4, 3.4)):
        m.box("#6E6E6C", (x, y, -.041), (w, d, .08))
        m.panel(blocks, (x, y, 0), w, d, (-90, 0, 0), (w/.8, d/.8))


def carport(m):
    roof(m)
    downpipe(m)
    frame(m)
    walls(m)
    annexe(m)
    tarps(m)
    m.box(SOOT, (-.02, 0, 2.545), (6.1, 8.3, .05))

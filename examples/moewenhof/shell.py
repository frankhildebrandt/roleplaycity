"""Four flats, two entrance halls and a covered walk across a pair of open courts."""

from exterior import gallery, portal, roof, street
from finishes import ASH, GREEN, MILK, SAGE, SAND, TEAL, WHITE, ZINC, boards, brick, tiles
from plan import BATH, BEDROOM, DIVIDER, FLATS, HALL, HEIGHT
from walls import Wall, door, window


def floor(m, paint, left, right, start, end):
    width, length = abs(right-left), end-start
    at = ((left+right)/2, (start+end)/2, .012)
    w, h = {boards: (2.56, 1.28), brick: (2.4, 1.2)}.get(paint, (.8, .8))
    repeat = width/w, length/h
    m.panel(paint, at, width, length, (-90, 0, 0), repeat)


def flat(m, home):
    side = home.side
    outer = abs(home.edge)
    front, back, split = home.front, home.back, home.partition
    living = (home.paint, home.accent)
    bath = (tiles, TEAL)
    inner, edge = HALL+.15, outer-.3
    floor(m, boards, side*HALL, home.edge, front+.3, split)
    floor(m, tiles, side*HALL, side*DIVIDER, split, back-.3)
    floor(m, boards, side*DIVIDER, home.edge, split, back-.3)

    def across(y, a, b, near, far, *openings):
        wall = Wall(m, near, far, y=y)
        wall.run(*sorted((a*side, b*side)), *openings)

    def along(x, start, end, inside, outside, *openings):
        faces = (inside, outside) if side > 0 else (outside, inside)
        Wall(m, *faces, x=x*side).run(start, end, *openings)

    entry = 0 if front == 0 else .3
    exit = 0 if back == 23.8 else .3
    along(HALL, front+.3-entry, back-.3+exit, (SAGE, GREEN), living, door(home.door))
    along(DIVIDER, split+.15, back-.3, bath, home.paint)
    across(split, inner, DIVIDER, living, bath, door(side*BATH))
    across(split, DIVIDER, edge, home.accent, MILK, door(side*BEDROOM))

    glazing = 2 if not front else 3
    across(front+.15, HALL if not front else inner, outer, brick, MILK,
           window(side*4.43, 1.94, 2, 1.23), window(*home.living_window, glazing))
    across(back-.15, inner if exit else HALL, DIVIDER, bath, brick,
           window(side*3.68, 1.19, 2, 1.98, 2.62))
    across(back-.15, DIVIDER, outer, home.paint, brick, window(*home.bedroom_window, glazing))

    flank = [window(front+2.46, 1.69)]
    if home.number in (2, 3):
        flank.append(window(back-1.92, 1.60))
    along(outer-.15, front+.3, back-.3, living, brick, *flank)
    for y in (front, back-.3):
        Wall(m, brick, brick, x=home.edge-.15*side).face(side, brick, y, y+.3, 0, HEIGHT)
    end = back if exit else front
    m.panel(ASH, (side*HALL, end, HEIGHT/2), .3, HEIGHT, (0, 0, 180 if exit else 0))
    roof(m, home)


def paving(m):
    floor(m, brick, -2.22, 2.22, -1.72, 0)
    for side in (-1, 1):
        for x in (2.22, 10.78):
            floor(m, SAND, side*x, side*(x+.088), 10.46, 12.14)
        floor(m, brick, side*HALL, side*2.22, 10.46, 12.14)
        floor(m, brick, side*2.308, side*10.78, 10.46, 12.14)
        for y in (10.38, 12.14):
            floor(m, SAND, side*HALL, side*10.868, y, y+.08)
        for i in range(3):
            floor(m, SAND, side*5.26, side*7.99, 8.44+i*.645, 9.049+i*.645)


def shell(m):
    paving(m)
    floor(m, tiles, -HALL, HALL, .3, 23.5)
    for home in FLATS:
        flat(m, home)
    Wall(m, TEAL, MILK, y=.15).run(-HALL, HALL, door(0, 2.2, 2.544))
    Wall(m, (SAGE, GREEN), brick, y=23.65).run(-HALL, HALL, window(0, 2.37, 3))
    m.box(ZINC, (0, .15, .009), (2.2, .3, .018))
    for label, x0, x1, y0, y1 in (("front", -9.75, 10.65, 0, 8.4),
                                   ("back", -11.65, 12.85, 14.2, 23.8),
                                   ("walk", -HALL, HALL, 8.4, 14.2)):
        at, size = ((x0+x1)/2, (y0+y1)/2, HEIGHT+.085), (x1-x0, y1-y0, .17)
        m.box(WHITE, at, size)
        m.solid(label, at, size)
    gallery(m)
    portal(m)
    street(m)
    for _, part in m.parts:
        part.positions[:] = part.positions.astype(float).round(5)

"""East annex. Its local origin meets the existing east threshold at (8.66, 3.12)."""

from facade import Wall, portal, window
from shell import run

WEST, EAST, END = .43, 5.60, 4.15
HALL = 1.12
OFFICE, WC = 1.69, 3.65
# The office looks east and north. Centre along the wall and clear width.
LOOKOUTS = {EAST: (3.06, 1.04), END: (2.93, 2.684)}


def outer_walls(m):
    """Continue the old passage through both end walls to the new side exit."""
    for side, x in ((3, WEST), (1, EAST)):
        for s in (-1, 1):
            run(m, f"Side{side}_{s}", (x, s * (END + HALL - .14) / 2), END - .14 - HALL,
                side, jambs=(s > 0, s < 0), windows=[LOOKOUTS[x]] if s > 0 and x == EAST else ())
        run(m, f"SideLintel{side}", (x, 0), 2 * HALL, side, base=2.56)
        portal(Wall(m, x, 0, side), HALL, 2.56, "petrol", glass=side == 1)
    start, stop = WEST - .14, EAST + .14
    for s in (-1, 1):
        run(m, f"End{s}", ((start + stop) / 2, s * END), stop - start, s + 1,
            windows=[LOOKOUTS[END]] if s > 0 else ())
    if m.lod == 2:
        return
    for s in (-1, 1):
        m.box("cream", (5.64, s * 4.12, 1.91), (.306, .324, 3.17))
        m.box("cream", (.309, s * 4.12, 1.91), (.327, .324, 3.17))
        m.box("klinker" if not m.lod else "brick", (.222, s * 3.62, 1.82), (.161, 1.312, 3.64))
        if not m.lod:
            m.box("sand", (5.64, s * 4.12, .36), (.344, .367, .25))
            m.disc("ridge", (5.827, s * 3.797, 1.809), .057, 3.618, 10)
            for z in (.38, 2.15, 3.34):
                m.disc("brass", (5.827, s * 3.797, z), .07, .054, 10)


def track(m, x, y, colour):
    """Close the latch jamb and cover the sliding edge without obstructing the handle."""
    direction = 1 if y > 0 else -1
    centre = y - direction * .30
    m.box(colour, (x - direction * .648, y - direction * .271, 1.23), (.08, .184, 2.46))
    m.box(colour, (x + direction * .648, y - direction * .214, 1.23), (.079, .066, 2.46))
    m.box("marine", (x + direction * .643, centre, 2.498), (2.688, .236, .145))
    if not m.lod:
        m.box("brass", (x + direction * .643, centre - direction * .12, 2.477), (2.591, .012, .023))
        m.box(colour, (x, y, .024), (1.36, .409, .009))


def rooms(m):
    """Both doors have 1.20 m of clear width between their jambs."""
    for name, x, y, colour in (("Office", OFFICE, HALL, "lagoon"), ("WC", WC, -HALL, "shadeblue")):
        left, right = WEST + .14, EAST - .14
        a, b = x - .68, x + .68
        run(m, name + "A", ((left + a) / 2, y), a - left, inner=True, jambs=(0, 1))
        run(m, name + "B", ((right + b) / 2, y), right - b, inner=True, jambs=(1, 0))
        run(m, name + "Top", (x, y), 1.36, inner=True, base=2.50)
        portal(Wall(m, x, y), .68, 2.50, colour)
        track(m, x, y, colour)


def windows(m):
    """Keep the office sill clear of the retracted exit door and its rail."""
    y, width = LOOKOUTS[EAST]
    window(Wall(m, EAST + .14, y, 1), width)
    window(Wall(m, EAST - .16, y, 3), width, True)
    x, width = LOOKOUTS[END]
    window(Wall(m, x, END + .14, 2), width)
    window(Wall(m, x, END - .16), width, True)
    for x in (1.84, 4.173):
        for y, side in ((-END - .14, 0), (-END + .16, 2)):
            frame = Wall(m, x, y, side)
            frame.layer("cream", 0, 2.755, 1.926, .962, .046, .105)
            frame.layer("harbour" if not side else "ice", 0, 2.755, 1.78, .803, .108, .034)
            frame.layer("birch" if side else "sand", 0, 2.262, 2.016, .093, .113, .175)
            if not m.lod:
                for u in (-.445, 0, .445):
                    frame.layer("snow", u, 2.755, .043, .83, .134, .042)
                frame.layer("snow", 0, 2.755, 1.81, .043, .137, .044)


def ostfluegel(m):
    outer_walls(m)
    if m.lod == 2:
        return
    rooms(m)
    windows(m)
    m.box("terrazzo" if not m.lod else "floor", (2.945, 0, -.052), (5.58, 8.561, .14))
    if m.lod:
        return
    m.box("dielen", (3.01, 2.609, .018), (4.883, 2.779, .01))
    m.box("fliesen", (3.01, -2.609, .018), (4.883, 2.779, .01))
    for x in (.608, 5.422):
        m.box("fliesen", (x, -2.612, .702), (.022, 2.744, 1.19))
        m.box("lagoon", (x, -2.612, 1.314), (.039, 2.744, .053))
    m.box("fliesen", (3.014, -3.973, .702), (4.844, .023, 1.19))
    m.box("lagoon", (3.014, -3.973, 1.314), (4.844, .036, .053))

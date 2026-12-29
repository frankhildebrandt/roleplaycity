"""17.6 × 12.48 m shell. Local origin at the middle of the main threshold."""

from math import cos, pi, sin

from facade import Wall, portal, window

HEIGHT = 3.64
FRONT, REAR, HALF = 0, 12.2, 8.66
ROOMS = 6.10
# Centre along the wall, clear width and frosted film of each window.
FACADE = (-6.99, 1.83, False), (-4.57, 1.83, False), (4.57, 1.83, False), (6.99, 1.83, True)
BACK = (-6.63, 1.81, True), (-2.04, 1.81, True), (4.43, 1.81, True)
WEST, EAST = ((3.10, 2.36, False), (9.18, 2.83, True)), ((9.18, 2.83, True),)


def run(m, name, centre, length, side=0, inner=False, base=0, jambs=(0, 0), windows=()):
    """Drive visible masonry, impact rails and its upright collision from one span."""
    depth = .20 if inner else .28
    w, d = (length, depth) if side % 2 == 0 else (depth, length)
    x, y = centre
    h = HEIGHT - base
    point = (x, y, base + h / 2)
    if m.lod or not windows:
        m.box("wall" if inner else ("klinker" if m.lod == 0 else "brick"), point, (w, d, h))
    else:
        Wall(m, x, y, side).pierced("klinker", length, base, HEIGHT, -depth / 2, depth / 2, windows)
    # Each jamb projects 79.5 mm into its opening. Include it without extra solids.
    left, right = jambs
    along = length + .08 * (left + right)
    shift = .04 * (right - left)
    bottom = base - .06 if base else 0
    proxy = (x, y + shift) if side % 2 else (x + shift, y)
    width, lengthwise = (.37, along) if side % 2 else (along, .37)
    m.collision(name, (*proxy, (HEIGHT + bottom) / 2), (width, lengthwise, HEIGHT - bottom))
    if m.lod == 2:
        return
    wall = Wall(m, x, y, side)
    off = depth / 2
    if not inner:
        wall.band("cream", length, 3.36, 3.58, off, .206)
        if not base:
            wall.band("rust", length, 0, .477, off, .207)
            wall.band("sand", length, .477, .567, off, .235)
    if m.lod:
        return
    if not inner and not base and side % 2 == 0:
        # Stop the lining at each return wall without shortening a doorway.
        x += (right - left) * depth / 2
        length -= (2 - left - right) * depth
    for face in ([side] if not inner else [side, (side + 2) % 4]):
        inside = Wall(m, x, y, (face + 2) % 4)
        start = off if inner else off + .016
        if not inner:
            inside.pierced("wall", length, base, HEIGHT, off, start, windows)
        if not base:
            inside.band("petrol", length, 0, .171, start, off + .055)
            inside.band("haze", length, .171, .893, start, off + .032)
            inside.pierced("birch", length, .893, .98, start, off + .07, windows)
            inside.pierced("foam", length, .988, 1.023, start, off + .047, windows)


def envelope(m):
    for s in (-1, 1):
        run(m, f"Front{s}", (s * 5.11, FRONT), 7.38, jambs=(s > 0, s < 0),
            windows=[row for row in FACADE if s * row[0] > 0])
    run(m, "Lintel", (0, FRONT), 2.84, base=2.76)
    run(m, "North", (0, REAR), 17.6, 2, windows=BACK)
    run(m, "West", (-HALF, 6.1), 11.92, 3, windows=WEST)
    run(m, "EastA", (HALF, 1.07), 1.86, 1, jambs=(0, 1))
    run(m, "EastB", (HALF, 8.15), 7.82, 1, jambs=(1, 0), windows=EAST)
    run(m, "EastLintel", (HALF, 3.12), 2.24, 1, base=2.56)
    portal(Wall(m, 0, 0), 1.42, 2.76, "petrol", glass=True)
    portal(Wall(m, HALF, 3.12, 1), 1.12, 2.56, "petrol", glass=True)
    if m.lod < 2:
        for x in (-8.63, -3.09, 3.09, 8.63):
            m.box("cream", (x, -.133, 1.96), (.4, .25, 3.10))
            if not m.lod:
                for z in (.36, 3.31):
                    m.box("sand", (x, -.14, z), (.43, .32, .25))
        if not m.lod:
            for x in (-8.3, 8.3):
                m.disc("ridge", (x, -.264, 1.83), .059, 3.66, 10)
                for z in (.39, 2.15, 3.36):
                    m.disc("brass", (x, -.264, z), .073, .059, 10)


def glazing(m):
    def pair(x, y, side, w, film):
        outside = Wall(m, x, y, side)
        ox, oy, _ = outside.position(0, 0, .14)
        ix, iy, _ = outside.position(0, 0, -.16)
        window(Wall(m, ox, oy, side), w, film=film)
        window(Wall(m, ix, iy, (side + 2) % 4), w, True)

    for x, w, film in FACADE:
        pair(x, FRONT, 0, w, film)
    for x, w, film in BACK:
        pair(x, REAR, 2, w, film)
    for y, w, film in WEST:
        pair(-HALF, y, 3, w, film)
    for y, w, film in EAST:
        pair(HALF, y, 1, w, film)


def partitions(m):
    run(m, "Reception", (0, ROOMS), 5.86, inner=True, jambs=(1, 1))
    run(m, "Divider", (0, 9.13), 5.86, 1, inner=True)
    for s, accent in ((-1, "coral"), (1, "shadeblue")):
        run(m, f"Room{s}", (s * 6.815, ROOMS), 3.41, inner=True, jambs=(s > 0, s < 0))
        run(m, f"RoomLintel{s}", (s * 4.02, ROOMS), 2.18, inner=True, base=2.48)
        if not m.lod:
            portal(Wall(m, s * 4.02, ROOMS), 1.09, 2.48, accent)
            m.box(accent, (s * 4.02, ROOMS, .018), (2.18, .36, .009))


def inlay(m, side, colour):
    """A single continuous quarter-turn from the check-in queue to each room."""
    m.box(colour, (side * 1.02, .545, .016), (.058, 1.37, .004))
    m.box(colour, (side * 2.11, 1.20, .016), (2.12, .058, .004))
    m.box(colour, (side * 4.02, 4.025, .016), (.058, 3.95, .004))
    for i in range(12):
        points = [(side * (3.17 + r * sin(n * pi / 24)), 2.05 - r * cos(n * pi / 24), .018)
                  for r, n in ((.821, i), (.879, i), (.879, i + 1), (.821, i + 1))]
        m.part(colour, points, [(0, 1, 2, 3) if side == 1 else (3, 2, 1, 0)])


def haus(m):
    envelope(m)
    glazing(m)
    if m.lod < 2:
        partitions(m)
        m.box("terrazzo" if not m.lod else "floor", (0, 6.1, -.063), (17.59, 12.47, .15))
    if not m.lod:
        m.box("dielen", (4.30, 9.16, .010), (8.39, 5.81, .014))
        m.box("ice", (-4.30, 9.16, .010), (8.39, 5.81, .014))
        for s, colour in ((-1, "coral"), (1, "shadeblue")):
            inlay(m, s, colour)
        m.box("marine", (0, .515, .018), (1.86, .98, .011))
        for x in range(-8, 9):
            m.box("ridge", (x * .10, .515, .025), (.048, .87, .004))

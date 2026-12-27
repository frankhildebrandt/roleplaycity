"""Windowed duty and conference floors. All bays use the same return stair."""

from roofs import hip
from stairs import HEIGHT, enclosure, floor, slab
from walls import JAMB, LINTEL, masonry, paneling, portal, wall


def divider(m, name, start, end, doors=()):
    """Keep the original clear spans. Each casing owns the entire reveal and lintel."""
    def piece(index, a, b):
        m.solid(name+str(index), ((a+b)/2, 0, HEIGHT/2), (b-a, .20, HEIGHT))
        if index:
            a += JAMB
        if index < len(doors):
            b -= JAMB
        if m.lod == 2 or b <= a:
            return
        x, w = (a+b)/2, b-a
        m.box("lime", (x, 0, HEIGHT/2), (w, .20, HEIGHT))
        for face in (-1, 1):
            with m.frame((x, -face*.02, 0), 90-90*face):
                paneling(m, w, 0, "spruce")

    for i, (x, w) in enumerate(doors):
        piece(i, start, x-w/2)
        start = x+w/2
        m.solid(f"{name}_beam{i}", (x, 0, 3.05), (w, .30, 1.26))
        if m.lod < 2:
            bottom = 2.42+LINTEL
            m.box("lime", (x, 0, (bottom+HEIGHT)/2), (w+2*JAMB, .20, HEIGHT-bottom))
            portal(m, x, w, 2.42, "navy", handles=False)
    piece(len(doors), start, end)


def exterior(m, level, front, back, east):
    def facade(name, span, openings, high=()):
        wall(m, name, span, HEIGHT, "brick", "spruce", "ivory", openings, high=high)
        if m.lod < 2:
            for x in (-span/2+.106, span/2-.106):
                m.box("ivory", (x, -.054, HEIGHT/2), (.231, .281, HEIGHT))
            m.box("sand", (0, -.114, 3.51), (span+.134, .168, .083))

    staff = level == 1
    facade("front", 16, front, high=((3.61, 1.58), (6.25, 1.68)) if staff else ())
    with m.frame((0, 11.2, 0), 180):
        facade("rear", 16, back, high=((2.51, 1.84), (5.85, 1.84)) if staff else ())
    with m.frame((-7.88, 5.6, 0), -90):
        rear, stairs = (-2.85, 2.34), (2.76, 1.84)
        facade("west", 10.96, (stairs,) if staff else (rear, stairs), high=(rear,) if staff else ())
    with m.frame((7.88, 5.6, 0), 90):
        facade("east", 10.96, east)
    floor(m, level)
    enclosure(m, level)
    slab(m, top=level == 2)
    if not m.lod:
        for x, y in ((-7.43, -.229), (7.43, -.229), (-7.43, 11.429)):
            m.disc("zinc", (x, y, 1.92), .068, 3.84, sides=8)
            m.disc("ink", (x, y, 1.322), .088, .122, sides=8)


def dienstetage(m):
    exterior(m, 1, ((-6.02, 2.14), (-3.38, 1.24), (.05, 2.27)),
             ((-5.01, 2.37), (-1.84, 2.08)), ((-.46, 1.05), (2.83, 2.57)))
    with m.frame((0, 6.05, 0)):
        divider(m, "back", -7.76, 7.76, ((-3.10, 1.54), (1.74, 1.74)))
    with m.frame((-.69, 0, 0), 90):
        divider(m, "change", 6.15, 11.08)
    with m.frame((-2.18, 0, 0), 90):
        divider(m, "staff", .12, 3.98, ((2.34, 1.43),))
    for i, x in enumerate((2.34, 5.05)):
        with m.frame((x, 0, 0), 90):
            divider(m, f"booth{i}", .12, 3.98)
    with m.frame((0, 4.08, 0)):
        divider(m, "service", -2.28, 7.76, ((.09, 2.14), (4.34, 1.2), (7.05, 1.2)))


def leitungsetage(m):
    exterior(m, 2, ((-6.02, 2.14), (-3.38, 1.24), (6.25, 1.68)),
             ((-5.63, 2.44), (-1.42, 2.48), (4.85, 2.63)),
             ((-3.40, 2.1), (0, 2.1), (3.4, 2.1)))
    with m.frame((0, 6.05, 0)):
        divider(m, "office", -7.76, -2.35, ((-3.27, 1.51),))
    with m.frame((-2.25, 0, 0), 90):
        divider(m, "briefing", .12, 11.08, ((2.76, 1.62),))
    hip(m, 16, 11.2, 3.91)
    m.box("sand", (0, 5.6, 3.787), (16.41, 11.83, .25))
    m.box("ink", (0, 5.6, 3.925), (16.59, 11.95, .15))
    with m.frame((0, -.192, -3.77)):
        tower(m)
    for side in (-1, 1):
        m.box("brick", (side*5.45, 7.14, 5.84), (.87, .78, 1.21))
        m.box("sand", (side*5.45, 7.14, 6.378), (1, .9, .164))
        if m.lod < 2:
            for dx in (-.185, .185):
                m.disc("rust", (side*5.45+dx, 7.14, 6.61), .14, .32)


def tower(m):
    """The clock itself is a reusable, Lua-mounted model."""
    for i in range(5):
        w = 4.82-.89*i
        low, h = (3.77, 3.53) if i == 0 else (7.30+(i-1)*.52, .52)
        masonry(m, "brick", 0, low+h/2, w, h, y=-.094, depth=.75)
        m.box("ivory", (0, -.102, low+h-.047), (w+.16, .858, .115))
    if m.lod < 2:
        m.disc("sand", (0, -.52, 5.639), 1.254, .128, "+y", 48)
        m.disc("ivory", (0, -.6, 5.639), 1.152, .134, "+y", 48)
        for side in (-1, 1):
            m.box("ivory", (side*2.235, -.464, 5.51), (.267, .224, 3.44))
            m.box("sand", (side*2.235, -.511, 5.51), (.118, .225, 3.38))
        if not m.lod:
            for i in range(-2, 3):
                m.box("wine", (i*.40, -.49, 7.65), (.204, .081, .54+.19*(2-abs(i))))
            m.disc("brass", (0, -.558, 8.54), .241, .123, "+y", 16)
            m.disc("gold", (0, -.612, 8.54), .168, .053, "+y", 16)

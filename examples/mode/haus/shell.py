"""Level floor, side lights and private rooms. The street is at Y = 0, facing -Y."""

from examples.cladding import open_box
from finishes import CLADDING, FLOORS, FUND, HAVN, LIGHT, MILK, SEIDE, WIND, porcelain
from frontage import frontage
from roofs import roof

DOORS = -8.25, -5.25, -2.25, 0.75, 4.5, 8.25
PARTITIONS = -6.75, -3.75, -0.75, 2.25, 6.75
JAMB = 0.086
BACK_PLINTH = 18 - 0.122


def wall(m, name, colour, at, size):
    m.box(colour, at, size)
    m.solid(name, at, size)


def siding(m, design, side, y, depth, low, high):
    """Run the boards between the plinth, window rails and cornice."""
    boards = ((0.275, 2.725), (2.855, 3.6075), (3.7125, 4)) if m.near else ((0.012, 4),)
    for bottom, top in boards:
        start, end = max(bottom, low), min(top, high)
        if end > start:
            at = side * 9.97, y, (start + end) / 2
            m.panel(CLADDING[design], at, depth, end - start, (0, 0, 90 * side), (depth / 2.4, (end - start) / 3))


def outer_wall(m, design, side):
    """Keep tall clerestories above the sales displays, never in the private wing."""
    x = side * 9.86
    inward = (0, 0, -90 * side)
    for i, (y, depth, h, height) in enumerate(((0.8, 1.6, 2, 4), (14.775, 5.95, 2, 4),
                                               (6.7, 10.2, 1.4, 2.8), (6.7, 10.2, 3.83, 0.34))):
        m.solid(f"side_{side}_{i}", (x, y, h), (0.22, depth, height))
        if i == 0:
            y += 0.108
            depth -= 0.216
        face = "+x" if side == 1 else "-x"
        m.put(design.plaster, open_box((0.22, depth, height), face, at=(x, y, h)))
        siding(m, design, side, y, depth, h - height / 2, h + height / 2)
    m.box(design.dark, (side * 9.853, 0.108, 2), (0.287, 0.216, 4))
    for i in range(1, 6):
        y = 1.6 + i * 1.7
        m.box(design.dark, (x, y, 3.23), (0.215, 0.086, 0.86))
        if m.fine and design == FUND:
            m.box(design.trim, (x, y - 0.85, 3.23), (0.13, 0.04, 0.86))
    if not m.near:
        return
    for z, h, end in ((0.1435, 0.263, BACK_PLINTH), (2.79, 0.13, 18), (3.66, 0.105, 18)):
        m.box(design.dark, (side * 9.815, 6.18, z), (0.37, 12.36, h))
        m.box(design.dark, (side * 9.94, (12.36 + end) / 2, z), (0.12, end - 12.36, h))
    m.box(design.accent, (side * 9.805, 6.7, 2.7155), (0.37, 10.34, 0.019))
    for y in (1.6, 5, 8.4, 11.8, 15.2, 17.84):
        m.box(design.dark, (side * 9.936, y, 2.115), (0.124, 0.139, 3.68))
        if m.fine:
            start, end = y - 0.1045, min(y + 0.1045, BACK_PLINTH)
            m.box(design.trim, (side * 9.948, (start + end) / 2, 0.37725), (0.104, end - start, 0.2045))
    if design in (WIND, HAVN):
        m.panel(CLADDING[design], (side * 9.735, 6.58, 1.44), 11.84, 2.48, inward, (5, 1))
    for i in range(5):
        y = 1.6 + 2.55 * i
        m.box(design.body, (side * 9.673, y, 1.405), (0.16, 0.198, 2.81))
        if m.fine:
            m.box(design.accent, (side * 9.585, y, 1.46), (0.026, 0.041, 2.45))
            m.box(design.dark, (side * 9.668, y, 0.22), (0.184, 0.247, 0.388))
    if design == SEIDE and m.fine:
        for i in range(4):
            y = 2.875 + 2.55 * i
            for sign in (-1, 1):
                m.box(design.body, (side * 9.718, y + sign, 1.44), (0.084, 0.037, 1.97))
                m.box(design.body, (side * 9.718, y, 1.44 + sign * 0.985), (0.084, 2.035, 0.037))


def facing(m, design, left, right, i):
    """The jambs replace the pocket ends. The sliding leaves retain their clear opening."""
    x, width = (right + left) / 2, right - left
    m.solid(f"pocket_{i}", (x, 12.64, 1.23), (width, 0.22, 2.46))
    if not m.near:
        m.box(design.plaster, (x, 12.64, 1.23), (width, 0.22, 2.46))
        return
    for u in (left + JAMB / 2, right - JAMB / 2):
        m.box(design.dark, (u, 12.64, 1.23), (JAMB, 0.28, 2.46))
    width -= 2 * JAMB
    m.put(design.plaster, open_box((width, 0.22, 2.46), "-y", at=(x, 12.64, 1.23)))
    m.panel(design.plaster, (x, 12.53, 1.77), width, 1.38)
    m.box(design.dark, (x, 12.516, 0.065), (width, 0.028, 0.13))
    m.box(design.body, (x, 12.519, 0.586), (width, 0.022, 0.912))
    m.box(design.accent, (x, 12.516, 1.061), (width, 0.028, 0.038))


def rooms(m, design):
    m.solid("header", (0, 12.64, 3.23), (19.5, 0.22, 1.54))
    if m.near:
        m.put(design.body, open_box((19.5, 0.22, 1.54), "-y", "-z", at=(0, 12.64, 3.23)))
        m.panel(design.body, (0, 12.53, 2.7985), 19.5, 0.677)
        m.panel(CLADDING[design], (0, 12.53, 3.5685), 19.5, 0.863, tiles=(8, 0.4))
    else:
        m.box(design.body, (0, 12.64, 3.23), (19.5, 0.22, 1.54))
    wall(m, "ceiling", design.plaster, (0, 15.25, 3.16), (19.5, 5, 0.16))
    start = -9.75
    for i, x in enumerate(DOORS):
        facing(m, design, start, x - 0.6, i)
        start = x + 0.6
        if m.near:
            m.box(design.dark, (x, 12.64, 2.484), (1.2 + 2 * JAMB, 0.28, 0.048))
    facing(m, design, start, 9.75, len(DOORS))
    for i, x in enumerate(PARTITIONS):
        wall(m, f"divider_{i}", design.plaster, (x, 15.25, 1.54), (0.16, 5, 3.08))
    if not m.near:
        return
    m.box(design.dark, (0, 12.42, 3.076), (19.5, 0.49, 0.122))
    m.box(design.accent, (0, 12.17, 3.087), (19.5, 0.022, 0.051))
    m.box(LIGHT, (0, 12.264, 3.006), (19.3, 0.063, 0.022))
    for x in DOORS[1:4]:
        m.box(design.body, (x, 17.748, 1.54), (2.83, 0.018, 3.08))
        m.box(design.dark, (x, 17.703, 0.085), (2.83, 0.072, 0.16))
        for sign in (-1, 1):
            m.box(design.accent, (x + sign * 1.204, 17.728, 1.54), (0.042, 0.028, 3.08))
            m.box(design.body, (x + sign * 1.395, 15.25, 0.08), (0.055, 4.99, 0.16))
    for x in (-8.25, 8.25):
        m.panel(porcelain, (x, 17.736, 1.152), 2.935, 2.27, tiles=(1.4, 1.1))
        for sign in (-1, 1):
            at = x + sign * 1.412
            m.panel(porcelain, (at, 15.25, 1.152), 5, 2.27, (0, 0, -90 * sign), (2.5, 1.1))
            m.box(design.body, (at, 15.25, 2.3), (0.059, 5, 0.078))


def flooring(m, design):
    """Tile the two washrooms in place of the sales floor, flush at the doors."""
    m.put(design.trim, open_box((20, 18, 0.146), "+z", at=(0, 9, -0.061)))
    up = (-90, 0, 0)
    pitch = 2 if design == WIND else 3
    if not m.near:
        m.panel(FLOORS[design], (0, 9, 0.012), 20, 18, up, (6, 18 / pitch))
        return
    m.panel(FLOORS[design], (0, 6.375, 0.012), 20, 12.75, up, (6, 12.75 / pitch))
    m.panel(FLOORS[design], (0, 15.375, 0.012), 13.5, 5.25, up, (4.05, 5.25 / pitch))
    for x in (-8.375, 8.375):
        m.panel(porcelain, (x, 15.375, 0.012), 3.25, 5.25, up, (1.55, 2.625))


def shell(m, design):
    flooring(m, design)
    m.solid("back", (0, 17.87, 2), (19.98, 0.24, 4))
    m.put(design.plaster, open_box((19.98, 0.24, 4), "+y", at=(0, 17.87, 2)))
    base = 0.42 if m.near else 0
    m.panel(CLADDING[design], (0, 17.99, 2 + base / 2), 19.98, 4 - base, (0, 0, 180), (8, 1.4))
    if m.near:
        m.box(design.dark, (0, (18 + BACK_PLINTH) / 2, 0.216), (20, 18 - BACK_PLINTH, 0.408))
    for side in (-1, 1):
        outer_wall(m, design, side)
    m.solid("roof", (0, 9.09, 4.09), (19.94, 17.82, 0.18))
    cornice = ("-y", "+y", "+x", "-x") if m.near else ("-y", "+x", "-x")
    m.put(MILK, open_box((19.94, 17.82, 0.18), *cornice, at=(0, 9.09, 4.09)))
    if not m.near:
        for side in (-1, 1):
            m.panel(MILK, (side * 9.97, 9.1945, 4.09), 17.611, 0.18, (0, 0, 90 * side))
    rooms(m, design)
    frontage(m, design)
    roof(m, design)

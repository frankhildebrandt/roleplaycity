"""Level floor, side lights and private rooms. The street is at Y = 0, facing -Y."""

from finishes import CLADDING, FLOORS, FUND, HAVN, LIGHT, MILK, SEIDE, WIND, porcelain
from frontage import frontage
from roofs import roof

DOORS = -8.25, -5.25, -2.25, 0.75, 4.5, 8.25
PARTITIONS = -6.75, -3.75, -0.75, 2.25, 6.75


def wall(m, name, colour, at, size):
    m.box(colour, at, size)
    m.solid(name, at, size)


def outer_wall(m, design, side):
    """Keep tall clerestories above the sales displays, never in the private wing."""
    x = side * 9.86
    inward, outward = (0, 0, -90 * side), (0, 0, 90 * side)
    cladding = CLADDING[design]
    for i, (y, depth, h, height) in enumerate(((0.8, 1.6, 2, 4), (14.775, 5.95, 2, 4),
                                               (6.7, 10.2, 1.4, 2.8), (6.7, 10.2, 3.83, 0.34))):
        wall(m, f"side_{side}_{i}", design.plaster, (x, y, h), (0.22, depth, height))
        m.panel(cladding, (side * 9.981, y, h), depth, height, outward, (depth / 2.4, height / 3))
    m.box(design.dark, (side * 9.853, 0.108, 2), (0.287, 0.216, 4))
    for i in range(1, 6):
        y = 1.6 + i * 1.7
        m.box(design.dark, (x, y, 3.23), (0.215, 0.086, 0.86))
        if m.fine and design == FUND:
            m.box(design.trim, (x, y - 0.85, 3.23), (0.13, 0.04, 0.86))
    if not m.near:
        return
    for z, h in ((0.145, 0.26), (2.79, 0.13), (3.66, 0.105)):
        m.box(design.dark, (side * 9.815, 6.18, z), (0.37, 12.36, h))
        m.box(design.dark, (side * 9.94, 15.18, z), (0.12, 5.64, h))
    m.box(design.accent, (side * 9.805, 6.7, 2.72), (0.37, 10.34, 0.028))
    for y in (1.6, 5, 8.4, 11.8, 15.2, 17.84):
        m.box(design.dark, (side * 9.936, y, 1.979), (0.124, 0.139, 3.952))
        if m.fine:
            m.box(design.trim, (side * 9.948, y, 0.376), (0.104, 0.209, 0.207))
    if design in (WIND, HAVN):
        m.panel(cladding, (side * 9.735, 6.58, 1.44), 11.84, 2.48, inward, (5, 1))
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
    """The wall pockets hold the entire sliding leaves, pulls included."""
    x, width = (right + left) / 2, right - left
    wall(m, f"pocket_{i}", design.plaster, (x, 12.64, 1.23), (width, 0.22, 2.46))
    if m.near:
        m.box(design.body, (x, 12.52, 0.53), (width, 0.025, 1.06))
        m.box(design.dark, (x, 12.518, 0.065), (width, 0.033, 0.13))
        m.box(design.accent, (x, 12.519, 1.061), (width, 0.035, 0.035))
    if m.fine:
        for sign in (-1, 1):
            m.box(design.dark, (x + sign * (width / 2 - 0.043), 12.64, 1.229), (0.086, 0.28, 2.458))


def rooms(m, design):
    wall(m, "header", design.body, (0, 12.64, 3.23), (19.5, 0.22, 1.54))
    wall(m, "ceiling", design.plaster, (0, 15.25, 3.16), (19.5, 5, 0.16))
    start = -9.75
    for i, x in enumerate(DOORS):
        facing(m, design, start, x - 0.6, i)
        start = x + 0.6
        if m.near:
            m.box(design.dark, (x, 12.64, 2.484), (1.372, 0.28, 0.048))
    facing(m, design, start, 9.75, len(DOORS))
    for i, x in enumerate(PARTITIONS):
        wall(m, f"divider_{i}", design.plaster, (x, 15.25, 1.54), (0.16, 5, 3.08))
    if not m.near:
        return
    m.box(design.dark, (0, 12.42, 3.076), (19.5, 0.49, 0.122))
    m.box(design.accent, (0, 12.17, 3.087), (19.5, 0.022, 0.051))
    m.box(LIGHT, (0, 12.264, 3.006), (19.3, 0.063, 0.022))
    m.panel(CLADDING[design], (0, 12.51, 3.567), 19.5, 0.86, tiles=(8, 0.4))
    for x in DOORS[1:4]:
        m.box(design.body, (x, 17.748, 1.54), (2.83, 0.018, 3.08))
        m.box(design.dark, (x, 17.703, 0.085), (2.83, 0.072, 0.16))
        for sign in (-1, 1):
            m.box(design.accent, (x + sign * 1.204, 17.728, 1.54), (0.042, 0.028, 3.08))
            m.box(design.body, (x + sign * 1.395, 15.25, 0.08), (0.055, 4.99, 0.16))
    for x in (-8.25, 8.25):
        m.panel(porcelain, (x, 15.25, 0.017), 2.94, 5, (-90, 0, 0), (1.4, 2.5))
        m.panel(porcelain, (x, 17.736, 1.152), 2.935, 2.27, tiles=(1.4, 1.1))
        for sign in (-1, 1):
            at = x + sign * 1.412
            m.panel(porcelain, (at, 15.25, 1.152), 5, 2.27, (0, 0, -90 * sign), (2.5, 1.1))
            m.box(design.body, (at, 15.25, 2.3), (0.059, 5, 0.078))


def shell(m, design):
    m.box(design.trim, (0, 9, -0.064), (20, 18, 0.14))
    m.panel(FLOORS[design], (0, 9, 0.012), 20, 18, (-90, 0, 0), (6, 9) if design == WIND else (6, 6))
    wall(m, "back", design.plaster, (0, 17.87, 2), (19.98, 0.24, 4))
    m.panel(CLADDING[design], (0, 17.998, 2), 19.98, 4, (0, 0, 180), (8, 1.4))
    if m.near:
        m.box(design.dark, (0, 17.939, 0.21), (20, 0.122, 0.42))
    for side in (-1, 1):
        outer_wall(m, design, side)
    wall(m, "roof", MILK, (0, 9.09, 4.09), (19.94, 17.82, 0.18))
    rooms(m, design)
    frontage(m, design)
    roof(m, design)

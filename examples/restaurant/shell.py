"""An empty three-bay net loft. Origin at the public threshold, depth along +Y."""

from colour import CEDAR, CREAM, GOLD, INK, NAVY, NUT, OAK, RUST, SEA
from roof import roof
from surfaces import backsplash, brick, compass, floorboards, galley_floor

WIDTH = 15.6
DEPTH = 13.8


def floor(m):
    m.box(NUT, (0, 6.9, -0.046), (WIDTH, 14.06, 0.104))
    if m.near:
        m.panel(floorboards, (0, 4.93, 0.009), 15.24, 10.1, (-90, 0, 0), (5, 6))
        m.panel(galley_floor, (0, 11.88, 0.01), 15.24, 3.86, (-90, 0, 0), (12, 3))
        m.panel(compass, (0, 4.69, 0.012), 2.16, 9.56, (-90, 0, 0), (3, 13))
        for side in (-1, 1):
            m.box(INK, (side * 1.13, 4.69, 0.011), (0.1, 9.56, 0.006))
            m.box(GOLD, (side * 1.15, 4.69, 0.015), (0.018, 9.56, 0.003))
        m.box(INK, (0, 9.5, 0.012), (2.36, 0.1, 0.007))
        m.box(CEDAR, (0, 9.95, 0.011), (15.24, 0.12, 0.009))


def ceiling(m):
    m.box(CREAM, (0, 6.88, 4.15), (WIDTH, 14.1, 0.2))
    m.solid("ceiling", (0, 6.88, 4.15), (WIDTH, 14.1, 0.2))
    if m.near:
        for x in (-5.2, -2.6, 0, 2.6, 5.2):
            m.box(OAK, (x, 6.9, 4.007), (0.1, 13.72, 0.12))
        for y in (0.32, 4.47, 8.92, 13.37):
            m.box(NUT, (0, y, 3.87), (15.41, 0.18, 0.24))
            m.box(CEDAR, (0, y, 3.75), (15.41, 0.2, 0.055))
            if m.fine:
                for x in (-7.36, 7.36):
                    m.box(NUT, (x, y, 3.66), (0.56, 0.24, 0.15), 0.023)


def west(m):
    """Keep the passage open at every detail level, including the low panelling."""
    for name, lo, hi in (("lobby_front", 0, 4.3), ("lobby_back", 5.9, DEPTH)):
        at, size = (-7.66, (lo + hi) / 2, 2.04), (0.28, hi - lo, 4.08)
        m.solid(name, at, size)
        m.box(CREAM, at, size)
    m.box(CREAM, (-7.66, 5.1, 3.36), (0.28, 1.6, 1.44))
    m.solid("lobby_header", (-7.66, 5.1, 3.36), (0.28, 1.6, 1.44))
    if not m.near:
        return
    for lo, hi in ((0, 0.5), (9.7, DEPTH)):
        m.panel(brick, (-7.805, (lo + hi) / 2, 2.04), hi - lo, 4.08, (0, 0, -90), (hi - lo, 4))
    for y in (4.224, 5.976):
        m.box(NAVY, (-7.66, y, 1.32), (0.466, 0.166, 2.64))
        if m.fine:
            m.box(GOLD, (-7.42, y, 1.32), (0.024, 0.023, 2.64))
    m.box(NAVY, (-7.66, 5.1, 2.703), (0.476, 1.93, 0.142))
    m.box(GOLD, (-7.66, 5.1, 2.786), (0.494, 1.99, 0.024))
    m.panel(backsplash, (-7.514, 11.78, 1.86), 3.9, 3.68, (0, 0, 90), (3, 3))
    panelling(m, -1, 0.03, 4.148)
    panelling(m, -1, 6.052, 9.93)


def east(m):
    x = 7.66
    m.solid("east", (x, 6.9, 2.04), (0.28, DEPTH, 4.08))
    if not m.near:
        m.box(RUST, (x, 6.9, 2.04), (0.28, DEPTH, 4.08))
        return
    inner, outer = (0, 0, -90), (0, 0, 90)
    for begin, end in ((0, 1.06), (4.24, 5.94), (8.58, DEPTH)):
        centre, span = (begin + end) / 2, end - begin
        m.box(CREAM, (x, centre, 2.04), (0.28, span, 4.08))
        m.panel(brick, (7.805, centre, 2.04), span, 4.08, outer, (span, 4))
    m.panel(backsplash, (7.514, 11.78, 1.86), 3.9, 3.68, inner, (3, 3))
    for begin, end in ((1.06, 4.24), (5.94, 8.58)):
        centre, span = (begin + end) / 2, end - begin
        m.box(NAVY, (x, centre, 0.62), (0.28, span, 1.24))
        m.box(CREAM, (x, centre, 3.77), (0.28, span, 0.62))
        for z, h in ((1.23, 0.135), (2.95, 0.09), (3.45, 0.16)):
            m.box(CREAM, (x, centre, z), (0.41, span + 0.13, h))
        for i in range(-2, 3):
            y = centre + span * i / 4
            m.box(NAVY, (x, y, 2.35), (0.17, 0.086, 2.16))
            if m.fine:
                m.box(CREAM, (x + 0.109, y, 2.35), (0.057, 0.055, 2.16))
    panelling(m, 1, 0.03, 9.93)
    if m.fine:
        for y in (0.23, 4.47, 8.92, 13.45):
            m.box(CREAM, (7.81, y, 1.98), (0.14, 0.23, 3.96))


def panelling(m, side, lo, hi):
    centre, span = (lo + hi) / 2, hi - lo
    m.box(NAVY, (7.5 * side, centre, 0.58), (0.12, span, 1.16))
    for z, height, colour in ((0.09, 0.16, INK), (1.13, 0.065, GOLD), (1.19, 0.092, CEDAR)):
        m.box(colour, (7.431 * side, centre, z), (0.15, span, height))
    if m.fine:
        count = round(span / 0.76)
        for i in range(count):
            y = lo + (i + 0.5) * span / count
            m.box(INK, (7.43 * side, y, 0.61), (0.039, 0.655, 0.78))
            m.box(NAVY, (7.4 * side, y, 0.61), (0.04, 0.574, 0.695))


def service(m):
    for name, lo, hi in (("rear", -7.52, 4.45), ("corner", 6.45, 7.52)):
        x, width = (lo + hi) / 2, hi - lo
        m.box(RUST, (x, 13.66, 2.04), (width, 0.28, 4.08))
        m.solid(name, (x, 13.66, 2.04), (width, 0.28, 4.08))
        if m.near:
            m.panel(backsplash, (x, 13.513, 2), width, 4.02, tiles=(width / 1.13, 3.55))
            m.panel(brick, (x, 13.806, 2.04), width, 4.08, (0, 0, 180), (width, 4))
            m.box(SEA, (x, 13.49, 3.51), (width, 0.06, 0.127))
    m.box(CREAM, (5.45, 13.66, 3.32), (2, 0.28, 1.52))
    m.solid("service_header", (5.45, 13.66, 3.32), (2, 0.28, 1.52))
    if m.near:
        for x in (4.38, 6.52):
            m.box(SEA, (x, 13.66, 1.28), (0.14, 0.4, 2.56))
        m.box(SEA, (5.45, 13.66, 2.64), (2.28, 0.4, 0.16))
        m.box(INK, (5.45, 14.13, 2.83), (2.76, 1.36, 0.11), turn=(-9, 0, 0))
        m.box(NAVY, (0, 13.866, 3.93), (WIDTH, 0.18, 0.234))
        for x in (-7.57, -2.6, 2.6, 7.57):
            m.box(CREAM, (x, 13.858, 1.924), (0.23, 0.216, 3.848))
        for x, width in ((-1.534, 11.967), (6.985, 1.067)):
            m.box(NAVY, (x, 13.84, 0.289), (width, 0.163, 0.578))
            m.box(CREAM, (x, 13.855, 0.603), (width, 0.198, 0.074))
        for x in (-5.11, 0):
            m.box(CREAM, (x, 13.854, 2.553), (3.569, 0.122, 1.092))
            m.box(INK, (x, 13.926, 2.553), (3.342, 0.052, 0.893))
            for i in range(-2, 3):
                m.box(SEA, (x + i * 0.656, 13.968, 2.553), (0.586, 0.055, 0.764))
            m.box(CREAM, (x, 13.931, 1.985), (3.811, 0.321, 0.108))
            if m.fine:
                for i in range(-3, 4):
                    m.box(NAVY, (x, 14.027, 2.553 + i * 0.106), (3.27, 0.11, 0.049), turn=(-21, 0, 0))


def window(m, side):
    x = side * 5.2
    m.box(NAVY, (x, 0, 0.344), (4.88, 0.33, 0.688))
    m.box(CREAM, (x, -0.058, 0.718), (4.91, 0.553, 0.121))
    m.box(INK, (x, 0, 2.76), (4.9, 0.18, 0.121))
    if not m.near:
        m.box(SEA, (x, 0, 2.04), (4.82, 0.09, 2.55))
        return
    for i in range(-2, 3):
        px = x + 0.948 * i
        m.box(INK, (px, -0.191, 0.376), (0.899, 0.05, 0.431))
        m.box(NAVY, (px, -0.228, 0.376), (0.808, 0.038, 0.341))
        if m.fine:
            m.box(CREAM, (px, 0, 3.04), (0.049, 0.096, 0.49))
    for i in (-1.5, -0.5, 0.5, 1.5):
        px = x + 0.948 * i
        m.box(INK, (px, 0, 2.02), (0.079, 0.16, 2.58))
        if m.fine:
            m.box(CREAM, (px, -0.087, 2.02), (0.035, 0.024, 2.58))


def facade(m):
    m.box(NAVY, (0, -0.046, 3.67), (WIDTH, 0.448, 0.824))
    m.solid("front_header", (0, -0.046, 3.67), (WIDTH, 0.448, 0.824))
    for z, depth, h, finish in ((3.28, 0.57, 0.126, INK), (4.035, 0.67, 0.132, CREAM)):
        m.box(finish, (0, -0.064, z), (WIDTH, depth, h))
    for side in (-1, 1):
        m.solid("front_w" if side < 0 else "front_e", (side * 4.5, 0, 1.63), (6.6, 0.39, 3.26))
        m.box(RUST, (side * 1.94, 0, 1.63), (1.48, 0.33, 3.26))
        window(m, side)
        for column in (1.311, 2.61, 7.59):
            x = side * column
            m.box(NAVY, (x, -0.045, 1.64), (0.222 if column < 2 else 0.36, 0.484, 3.28))
            if m.near:
                m.box(CREAM, (x, -0.308, 1.68), (0.16, 0.055, 2.87))
                for z, w, h, paint in ((0.13, 0.42, 0.26, INK), (0.3, 0.39, 0.061, GOLD),
                                        (3.055, 0.39, 0.09, GOLD), (3.16, 0.43, 0.14, CREAM)):
                    m.box(paint, (x, -0.053, z), (min(0.222, w) if column < 2 else w, 0.607, h))
        if m.near:
            m.panel(brick, (side * 1.94, -0.17, 1.634), 1.24, 3.25, tiles=(1.1, 3))
    m.box(INK, (0, 0, 2.79), (2.43, 0.29, 0.15))
    m.solid("transom", (0, 0, 2.987), (2.4, 0.29, 0.544))
    if m.near:
        for i in range(-2, 3):
            m.box(CREAM, (i * 0.413, -0.024, 3.05), (0.044, 0.093, 0.424))


def haus(m):
    floor(m)
    ceiling(m)
    east(m)
    west(m)
    service(m)
    facade(m)
    roof(m)

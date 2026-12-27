"""Kuttermond service wing. The origin fits the pub's 1.20 m rear threshold."""

from walls import doorway, pier, wainscot, window


def outside(m):
    """Match the old brick and transoms. Keep the west exit clear of the house to the north."""
    with m.at((-1.32, 0, 0), yaw=-90):
        pier(m, -4.64, -1.54, lined=True)
        pier(m, -.34, -.12)
        doorway(m, -.94, 1.2)
    with m.at((7.72, 0, 0), yaw=90):
        pier(m, .12, 2.28)
        window(m, 3.27, 1.98)
        pier(m, 4.26, 4.64)
        wainscot(m, .12, 4.64)
    with m.at((0, 0, -4.76), yaw=180):
        pier(m, -7.84, 1.44, lined=True)
        wainscot(m, -7.6, -2.57, inset=(.084, 0))
    m.solid("West", (-1.32, 1.68, -3.15), (.24, 3.36, 3.22))
    m.solid("Ecke", (-1.32, 1.68, -.23), (.24, 3.36, .22))
    m.solid("Sturz_Kai", (-1.32, 2.88, -.94), (.45, .96, 1.2))
    m.solid("Ost", (7.72, 1.68, -2.44), (.24, 3.36, 4.64))
    m.solid("Nord", (3.2, 1.68, -4.76), (9.28, 3.36, .24))


def pocket(m, finish, x, y, w, h, depth, gap=.12, *, lined=False):
    """Keep a clear track for the leaf, with the jamb covering the cut edges of the wall."""
    for side in (-1, 1):
        z = -1.85 + side * (depth + gap) / 4
        omit = ("back",) if m.near and lined and side < 0 else ()
        m.box(finish, (x, y, z), (w, h, (depth - gap) / 2), omit=omit)


def partitions(m):
    """Both thresholds are independent of their movable leaves and signs."""
    for name, a, b in (("Links", -1.2, -.97), ("Mitte", .25, 3.05), ("Rechts", 4.27, 7.6)):
        x, w = (a + b) / 2, b - a
        pocket(m, "ivory", x, 1.55, w, 3.1, .16, gap=.14, lined=a < 2.44)
        m.solid(name, (x, 1.55, -1.85), (w, 3.1, .16))
        if m.near:
            m.box("paint", (x, .484, -1.749), (w, .968, .044))
            m.box("beam", (x, .957, -1.723), (w, .078, .094))
            m.box("night", (x, .069, -1.721), (w, .138, .071))
            if m.close:
                m.box("honey", (x, .904, -1.722), (w, .019, .025))
                for i in range(1, round(w / .35)):
                    m.box("night", (a + i * .35, .511, -1.719), (.039, .74, .024))
    for name, x in (("WC", -.36), ("Buero", 3.66)):
        m.box("night", (x, 2.762, -1.85), (1.22, .676, .18))
        m.solid("Sturz_" + name, (x, 2.762, -1.85), (1.22, .676, .32))
        m.box("night", (x - .637, 1.21, -1.85), (.052, 2.42, .122))
        if m.near:
            for s in (-1, 1):
                u = x + s * .663
                pocket(m, "night", u, 1.201, .127, 2.402, .278)
                if m.close:
                    m.box("teal", (u, 1.279, -1.699), (.088, 2.194, .028))
                    pocket(m, "brass", u, .091, .162, .182, .33, gap=.118)
            pocket(m, "beam", x, 2.456, 1.54, .108, .361)
            m.box("gold", (x, 2.511, -1.85), (1.56, .023, .368))
            m.box("brass", (x, .012, -1.85), (1.22, .014, .264))
    m.box("ivory", (2.52, 1.55, -3.285), (.16, 3.1, 2.71), omit=("left",) if m.near else ())
    m.solid("Trennwand", (2.52, 1.55, -3.285), (.16, 3.1, 2.71))


def washroom(m):
    """Replace the inside wall faces with adjoining tile and plaster panels."""
    for x, z, w, yaw, height, left, right in (
            (.62, -4.64, 3.64, 0, 3.36, .24, 5.4), (2.44, -3.285, 2.71, -90, 3.1, 0, 0),
            (-1.2, -3.285, 2.71, 90, 3.36, .39, 0), (1.345, -1.93, 2.19, 180, 3.1, .61, 0),
            (-1.085, -1.93, .23, 180, 3.1, 0, 0)):
        with m.at((x, 0, z), yaw=yaw):
            for side, extra in ((-1, left), (1, right)):
                if extra:
                    m.panel("ivory", (side * (w + extra) / 2, height / 2, 0), extra, height)
            m.panel("ivory", (0, (height + 1.376) / 2, 0), w, height - 1.376)
            end = round(w / .228) / 16
            m.face("glaze", [(u, y, 0) for u, y in ((-w/2, 0), (w/2, 0), (w/2, 1.376), (-w/2, 1.376))],
                   ((0, 1), (end, 1), (end, 0), (0, 0)))
            m.box("teal", (0, 1.377, .012), (w, .048, .042))
            if m.close:
                m.box("gold", (0, 1.333, .007), (w, .018, .014))
                m.box("night", (0, .058, .009), (w, .116, .025))


def floor(m):
    m.box("walnut", (3.2, -.045, -2.48), (9.16, .11, 4.76), omit=("top",) if m.near else ())
    if m.near:
        for left, right, back, front in ((-1.38, 7.78, -1.85, -.10), (2.52, 7.78, -4.86, -1.85)):
            corners = ((left, front), (right, front), (right, back), (left, back))
            m.face("planks", [(x, .011, z) for x, z in corners],
                   [((x + 1.38) / 9.16, (z + 4.86) / 9.56) for x, z in corners])
        with m.at((.62, .014, -3.285), pitch=-90):
            m.panel("mosaic", (0, 0, 0), 3.64, 2.71)


def anbau(m):
    outside(m)
    partitions(m)
    floor(m)
    m.box("ivory", (3.2, 3.193, -2.38), (8.8, .218, 4.52))
    m.solid("Decke", (3.2, 3.19, -2.495), (9.04, .22, 4.53))
    m.box("night", (3.2, 3.289, -2.57), (9.646, .192, 4.94))
    if m.near:
        washroom(m)
        m.box("teal", (3.2, 3.388, -2.574), (9.591, .053, 4.902))
        m.box("brass", (3.2, 3.22, -2.579), (9.671, .046, 4.95))
        for x in (-1.38, 7.78):
            m.box("night", (x, 1.617, -4.78), (.256, 3.234, .325))
            m.box("beam", (x, 3.085, -2.47), (.216, .261, 4.71))
        if m.close:
            for i in range(-9, 10):
                m.box("night", (3.2 + i * .5, 3.419, -2.583), (.04, .041, 4.868))
            for z in (-1.85, -4.518):
                m.box("beam", (3.2, 3.021, z), (8.85, .139, .19))

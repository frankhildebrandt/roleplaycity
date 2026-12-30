"""Maritime dressing. Everything except the heavy half-barrel stays passable."""

from math import cos, sin, tau


def rettungsring(m):
    n, sections = m.detail(48, 20, 12), m.detail(10, 5, 4)
    for i in range(n):
        paint = "red" if int((i + .5) * 8 / n) % 2 else "ivory"
        for j in range(sections):
            def point(a, b):
                major, minor = tau * (a % n) / n, tau * (b % sections) / sections
                r = .356 + .087 * cos(minor)
                return r * cos(major), r * sin(major), .108 + .087 * sin(minor)
            m.face(paint, [point(i, j), point(i + 1, j), point(i + 1, j + 1), point(i, j + 1)], smooth=True)
    if m.near:
        for i in range(8):
            with m.at((0, 0, .101), roll=45 * i):
                m.rod("gold", (.419, 0, 0), (.426, .176, 0), .014, n=5)
                m.rod("gold", (.426, .176, 0), (.296, .296, 0), .014, n=5)
                if m.close:
                    m.box("brass", (.439, 0, 0), (.05, .048, .095))


def wimpelkette(m):
    """Two equal span lines can be hung end to end using their centred pivots."""
    def drop(x):
        return .082 * x * x - .512
    for i in range(10):
        x = i * .5 - 2.25
        color = ("red", "honey", "teal", "ivory", "blue")[i % 5]
        a, b = (x - .205, drop(x - .205), 0), (x + .205, drop(x + .205), 0)
        tip = (x, drop(x) - .412, 0)
        if m.close:
            fold = (x, drop(x) + .003, .023)
            tip = (x + .024 * sin(i * 2), tip[1], .05 * cos(i * 2))
            m.face(color, [a, tip, fold])
            m.face(color, [fold, tip, b])
        else:
            m.face(color, [a, tip, b])
        if m.near:
            m.rod("walnut", (x - .25, drop(x - .25), 0), (x + .25, drop(x + .25), 0), .009, n=4)
            if m.close:
                for s in (-1, 1):
                    with m.at((x, drop(x) - .106, .016 + tip[2] * .26 + s * .009), yaw=90 - 90 * s, roll=45):
                        m.panel("red" if color == "ivory" else "ivory", (0, 0, 0), .096, .096)


def pflanzfass(m):
    m.turn(["beam", "upright", "oak", "walnut"], (0, 0, 0),
           [(0, .269), (.192, .312), (.54, .332), (.54, .298), (.51, .297)])
    if m.near:
        for y, r in ((.055, .287), (.211, .318), (.483, .337)):
            m.turn("iron", (0, 0, 0), [(y - .023, r - .002), (y + .023, r + .002)], caps=False)
            if m.close:
                for i in range(10):
                    with m.at((0, y, 0), yaw=36 * i):
                        m.rod("gold", (0, 0, r), (0, 0, r + .01), .011, n=5)
    m.solid("Fass", (0, .269, 0), (.603, .538, .603))


def strandhafer(m):
    """Bending, double-faced leaves rooted at the soil surface."""
    for i in range(m.detail(43, 18, 8)):
        a = i * 2.4
        height = .44 + .49 * (.5 + .5 * cos(i * 4.77))
        base = .145 * sin(a * 7)
        lean = .74 - .5 * height
        with m.at((base * sin(a), 0, base * cos(a)), yaw=i * 137.5):
            color = ("olive", "sage", "reed", "green")[i % 4]
            root, left, tip, right = ((0, 0, 0), (-.038, height * .63, lean * .33),
                                      (.014, height, lean), (.038, height * .63, lean * .33))
            m.face(color, [root, left, tip])
            m.face(color, [root, tip, right])
            if m.close and i % 6 == 2:
                m.rod("olive", (0, 0, 0), (0, height + .05, .224), .006, n=4)
                m.rod("honey", (0, height, .215), (0, height + .183, .269), .026, .009, 5)

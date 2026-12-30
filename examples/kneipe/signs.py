"""Wall-mounted signs pivot at the centre of their back. All prints face +Z."""


def framed(m, paint, w, h, frame="beam"):
    m.box("night", (0, 0, .035), (w, h, .07), omit=("front",))
    margin = .058 if m.near else 0
    m.panel(paint, (0, 0, .07), w - margin, h - margin)
    if m.near:
        for s in (-1, 1):
            m.box(frame, (s * w / 2, 0, .04), (.08, h + .093, .092))
            m.box(frame, (0, s * h / 2, .04), (w - .08, .08, .092))
            if m.close:
                m.box("gold", (s * (w / 2 - .039), 0, .085), (.012, h - .064, .011))
                m.box("gold", (0, s * (h / 2 - .039), .085), (w - .09, .012, .011))
                for end in (-1, 1):
                    m.rod("honey", (s * w / 2, end * h / 2, .085), (s * w / 2, end * h / 2, .1), .019, n=14)


def hausschild(m):
    framed(m, "title", 6.34, .919, "brass")


def getraenkekarte(m):
    framed(m, "menu", 1.723, 1.103)


def kuestenbild(m):
    framed(m, "seascape", 1.857, 1.16)


def tafel(m):
    framed(m, "slate", .426, .693)


def stammschild(m):
    framed(m, "reserve", 1.156, .335, "brass")


def medallion(m, r):
    with m.at((0, 0, 0), pitch=90):
        n = m.detail(44, 20, 10)
        if m.near:
            m.turn(["night", "night", "brass", "brass"], (0, 0, 0),
                   [(0, r), (.1, r), (.1, r * .975), (.117, r * .975), (.117, r * .934)], n, top="badge")
        else:
            m.turn("night", (0, 0, 0), [(0, r), (.117, r), (.117, r * .934)], n, top="badge")
        if m.close:
            for i in range(12):
                with m.at((0, 0, 0), yaw=30 * i):
                    m.disk("milk", (0, .116, r * .953), r * .013, .012, 6)


def wappen(m):
    medallion(m, .774)


def ausleger(m):
    """The mounting plate fixes the projecting, two-sided pub sign to the wall."""
    m.box("iron", (0, 0, .046), (.136, .699, .093))
    m.box("iron", (0, .286, .66), (.101, .091, 1.34))
    m.rod("gold", (0, -.268, .065), (0, .281, .513), .03)
    if m.near:
        for z in (.581, 1.071):
            m.rod("brass", (0, .28, z), (0, -.136, z), .018)
        if m.close:
            m.disk("honey", (0, .281, 1.326), .073, .161, 10)
            m.disk("gold", (0, .399, 1.326), .039, .094, 10)
    for s in (-1, 1):
        with m.at((0, -.464, .826), yaw=90 * s):
            medallion(m, .482)


def dartscheibe(m):
    with m.at((0, 0, 0), pitch=90):
        m.disk("beam", (0, .035, 0), .445, .07, m.detail(56, 20, 10))
        m.disk("wine", (0, .07, 0), .421, .028, m.detail(40, 18, 8))
        m.turn("ink", (0, 0, 0), [(.084, .321), (.131, .321), (.131, .312)],
               m.detail(56, 20, 10), top="darts")
        if m.close:
            rim = [(.082, .418), (.089, .418), (.089, .407), (.082, .407)]
            m.turn("gold", (0, 0, 0), rim, 56, caps=False)
            for i in range(8):
                with m.at((0, 0, 0), yaw=i * 45):
                    m.disk("brass", (0, .084, .368), .014, .011, 7)


def dartpfeil(m):
    m.rod("steel", (0, 0, 0), (0, 0, .11), .002, .005, m.detail(8, 5, 4))
    if m.near:
        m.rod("gold", (0, 0, .026), (0, 0, .067), .006, n=7)
        for angle in (0, 90):
            with m.at((0, 0, 0), roll=angle):
                m.box("coral", (0, 0, .123), (.03, .002, .033))
                if m.close:
                    m.box("ivory", (0, 0, .128), (.031, .0024, .006))


def wurflinie(m):
    m.slab("night", (0, .002, 0), (.906, .004, .098), .022, steps=3)
    if m.near:
        m.slab("gold", (0, .004, 0), (.89, .002, .056), .014, steps=3)
        if m.close:
            for i in range(-5, 6):
                with m.at((i * .075, .005, 0), yaw=30):
                    m.box("ink", (0, 0, 0), (.026, .002, .067))

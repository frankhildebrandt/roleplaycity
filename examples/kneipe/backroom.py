"""Individually placeable props for the office, hall and washroom."""

from signs import framed


def wc_schild(m):
    framed(m, "toilet", 1.074, .334, "brass")


def bueroschild(m):
    framed(m, "office", 1.074, .334, "brass")


def dienstplan(m):
    """Cork board with a rota, a supplier note and a postcard from the coast."""
    framed(m, "noticeboard", 1.436, .874)
    if m.close:
        for x, y in ((-.587, .303), (.048, .303), (.394, .267), (.3, -.075)):
            m.rod("red", (x, y, .069), (x, y, .098), .016)
            m.rod("coral", (x, y, .096), (x, y, .109), .022)
        m.box("oak", (0, -.42, .138), (1.435, .044, .111))


def reservierungsbuch(m):
    """An open, cloth-bound booking ledger, with a red ribbon in the gutter."""
    m.slab("night", (0, .009, 0), (.542, .018, .348), .017)
    if m.near:
        for s, page in ((-1, "book_left"), (1, "book_right")):
            x = s * .129
            m.box("ivory", (x, .033, 0), (.253, .03, .32), omit=("top",))
            with m.at((x, .048, 0), pitch=-90):
                m.panel(page, (0, 0, 0), .253, .32)
            if m.close:
                m.box("milk", (x, .036, 0), (.254, .003, .322))
                m.box("brass", (s * .262, .013, .164), (.018, .015, .019))
        m.box("red", (0, .051, .022), (.012, .003, .348))


def seifenspender(m):
    """Countertop ceramic pump, standing on the right rim of the sink."""
    m.turn(["teal", "celadon", "teal"], (0, 0, 0),
           [(0, .031), (.01, .037), (.124, .037), (.134, .023)], m.detail(24, 8, 5))
    if m.near:
        m.disk("brass", (0, .14, 0), .024, .022, 10)
        m.disk("gold", (0, .162, 0), .011, .032, 8)
        m.slab("gold", (0, .18, .018), (.029, .012, .069), .01, steps=3)
        if m.close:
            with m.at((0, .073, .036), pitch=90):
                m.turn("brass", (0, 0, 0), [(-.006, .021), (.003, .021)], 20, top="stamp")
            m.disk("honey", (0, .036, 0), .038, .006, 24)

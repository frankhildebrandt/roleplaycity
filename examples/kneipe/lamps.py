"""Enamel and brass fittings. Light sources are placed alongside their models in Lua."""


def haengelampe(m):
    """Origin at the ceiling rose. Lowest point 0.884 m below the beam."""
    neck = -.024 if m.near else 0
    m.turn("iron", (0, 0, 0), [(-.448, .018), (neck, .018)], m.detail(12, 7, 5))
    shade = [(-.713, .345), (-.67, .348), (-.536, .186), (-.505, .091), (-.422, .071)]
    finishes = ["gold", "teal", "teal", "brass"]
    if m.close:
        shade.insert(1, (-.686, .352))
        finishes.insert(1, "honey")
    m.turn(finishes, (0, 0, 0), shade, m.detail(36, 12, 6))
    m.turn(["light", "milk"], (0, 0, 0), [(-.848, .089), (-.787, .151), (-.708, .151)], m.detail(28, 10, 6))
    if m.near:
        m.disk("gold", (0, -.022, 0), .106, .044)
        m.disk("honey", (0, -.387, 0), .039, .089, 9)
        m.disk("ivory", (0, -.718, 0), .31, .016, m.detail(40, 12, 6))
        m.disk("brass", (0, -.858, 0), .096, .051, 12)
        if m.close:
            for i in range(6):
                with m.at((0, 0, 0), yaw=i * 60):
                    m.rod("gold", (0, -.853, .086), (0, -.778, .166), .009, n=6)
                    m.rod("gold", (0, -.778, .166), (0, -.711, .166), .009, n=6)
            m.disk("night", (0, -.502, 0), .117, .041, 16)


def wandlaterne(m):
    """Wall anchor behind the centre of the glowing cylinder."""
    m.box("night", (0, 0, .045), (.145, .483, .09))
    m.box("brass", (0, .233, .192), (.057, .053, .372))
    m.disk("light", (0, 0, .321), .119, .315, m.detail(12, 8, 5))
    m.turn("iron", (0, 0, .321), [(.148, .18), (.184, .164), (.225, .053)], m.detail(12, 8, 5))
    m.disk("brass", (0, -.178, .321), .152, .049, m.detail(12, 8, 5))
    if m.near:
        m.disk("honey", (0, .15, .321), .172, .026, 12)
        m.disk("iron", (0, -.214, .321), .092, .043, 12)
        for i in range(6):
            with m.at((0, 0, .321), yaw=60 * i):
                m.rod("gold", (0, -.159, .126), (0, .149, .126), .011, n=5)
        if m.close:
            m.disk("brass", (0, .284, .321), .047, .078, 10)
            for y in (-.078, .081):
                m.turn("brass", (0, 0, .321), [(y - .007, .132), (y + .007, .132)], 12, caps=False)


def windlicht(m):
    m.disk("copper", (0, .021, 0), .082, .042)
    glass = [(.04, .057), (.107, .069), (.173, .06)]
    if m.close:
        glass = [(.04, .057), (.066, .066), (.107, .069), (.148, .066), (.173, .06)]
    m.turn("light", (0, 0, 0), glass)
    m.disk("brass", (0, .179, 0), .077, .021)
    if m.near:
        m.disk("gold", (0, .043, 0), .079, .012)
        for i in range(m.detail(8, 4, 0)):
            with m.at((0, 0, 0), yaw=360 * i / m.detail(8, 4, 1)):
                m.rod("brass", (0, .039, .073), (0, .172, .073), .004, n=5)
        if m.close:
            m.turn("ivory", (0, 0, 0), [(.183, .041), (.213, .011), (.241, .004)], 9)

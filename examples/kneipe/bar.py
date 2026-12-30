"""Modular stepped bar. The 90 cm grid continues around an outside corner."""


def cupboards(m, width):
    """Keep the back usable as a service counter even in a freestanding run."""
    for i in range(round(width / .45)):
        x = (i + .5) * .45 - width / 2
        m.box("paint", (x, .424, -.45), (.411, .522, .025))
        if m.close:
            m.box("night", (x, .424, -.462), (.323, .424, .008))
            m.box("paint", (x, .424, -.467), (.301, .4, .008))
            m.box("gold", (x + (-.109 if i % 2 else .109), .561, -.486), (.043, .048, .038))
            m.box("beam", (x, .895, -.444), (.412, .127, .02))
            m.box("brass", (x, .895, -.465), (.134, .026, .035))


def front(m, width):
    m.box("night", (0, .36, -.17), (width, .72, .54))
    m.box("beam", (0, .074, -.17), (width - .008, .115, .56))
    if m.near:
        cupboards(m, width)
        m.box("teal", (0, .43, .102), (width - .12, .51, .018))
        m.box("brass", (0, .691, .123), (width, .037, .046))
        m.box("brass", (0, .167, .123), (width, .037, .046))
        for side in (-1, 1):
            m.box("upright", (side * (width / 2 - .055), .43, .123), (.094, .594, .064))
        if m.close:
            for i in range(round(width / .15)):
                x = (i + .5) * (width - .2) / round(width / .15) - width / 2 + .1
                m.box("paint", (x, .43, .12), (.115, .47, .026))
            for x in (-width * .36, width * .36):
                m.rod("brass", (x, .175, .1), (x, .175, .246), .024)
            m.rod("gold", (-width / 2, .175, .246), (width / 2, .175, .246), .021, n=16)
            for x in (-width * .36, width * .36):
                m.rod("honey", (x - .029, .175, .246), (x + .029, .175, .246), .03)
            m.box("gold", (0, .74, .451), (width - .012, .017, .008))
            m.box("brass", (0, .99, .096), (width, .02, .012))
    m.box("beam", (0, .756, 0), (width, .072, .898))
    m.box("oak", (0, .801, 0), (width, .018, .90))
    m.box("night", (0, .895, -.198), (width, .17, .48))
    m.box("beam", (0, 1.009, -.18), (width, .058, .54))
    m.box("oak", (0, 1.047, -.18), (width, .018, .54))
    m.solid("Bar", (0, .528, 0), (width, 1.056, .9))


def tresen(m):
    front(m, 1.8)


def tresen_kurz(m):
    front(m, .9)


def tresenecke(m):
    """Connect a straight run on the left to a -Z return on the right."""
    m.box("night", (0, .39, 0), (.88, .78, .88))
    m.box("beam", (0, .076, 0), (.9, .112, .9))
    m.box("oak", (0, .775, 0), (.9, .07, .9))
    m.box("night", (-.198, .903, -.198), (.48, .186, .48))
    m.box("beam", (-.18, 1.009, -.18), (.54, .058, .54))
    m.box("oak", (-.18, 1.047, -.18), (.54, .018, .54))
    if m.near:
        for yaw in (0, 90):
            with m.at((0, 0, 0), yaw=yaw):
                m.box("paint", (0, .43, .44), (.744, .524, .014))
                for h in (.155, .704):
                    m.box("gold", (0, h, .441), (.822, .026, .022))
                if m.close:
                    with m.at((0, .43, .454), pitch=90):
                        m.turn("brass", (0, 0, 0), [(-.012, .218), (.013, .218), (.013, .202)], top="badge")
    m.solid("Ecke", (0, .528, 0), (.9, 1.056, .9))


def regal(m):
    """Bottle dresser. Shelf tops are at 0.98, 1.46, 1.94 and 2.42 m."""
    m.box("walnut", (0, .475, 0), (1.6, .95, .48))
    m.box("night", (0, 1.814, -.182), (1.59, 1.75, .062))
    m.box("oak", (0, .947, 0), (1.68, .066, .542))
    m.box("beam", (0, 2.733, -.02), (1.7, .114, .46))
    for side in (-1, 1):
        m.box("upright", (side * .755, 1.84, -.03), (.092, 1.72, .38))
        if m.near:
            m.box("paint", (side * .389, .475, .25), (.71, .783, .032))
            m.box("night", (side * .389, .475, .268), (.59, .66, .017))
            with m.at((side * .092, .64, .294), pitch=90):
                m.turn(["brass", "gold", "honey"], (0, 0, 0),
                       [(-.024, .016), (.003, .014), (.008, .024), (.023, .017)], m.detail(14, 6, 4))
            m.box("gold", (side * .755, 1.84, .164), (.023, 1.65, .022))
            if m.close:
                for i in range(5):
                    m.box("paint", (side * (.161 + i * .114), .47, .28), (.105, .61, .022))
                for h in (1, 2.61):
                    m.box("brass", (side * .755, h, .154), (.138, .061, .092))
    for h in (1.46, 1.94, 2.42):
        m.box("beam", (0, h - .03, -.015), (1.47, .06, .365))
        if m.close:
            m.box("honey", (0, h - .017, .173), (1.47, .014, .011))
            m.rod("gold", (-.735, h + .077, .115), (.735, h + .077, .115), .009, n=6)
    if m.near:
        m.box("gold", (0, 2.68, -.021), (1.74, .026, .475))
        m.box("teal", (0, 2.816, -.02), (1.78, .057, .51))
    m.solid("Schrank", (0, 1.395, 0), (1.62, 2.79, .51))


def zapfanlage(m):
    """Cast twin risers, a polished header and three ceramic pump handles."""
    m.slab("iron", (0, .016, .051), (.936, .032, .372), .055, steps=4)
    if m.near:
        m.slab("steel", (0, .036, .13), (.809, .014, .18), .03, steps=3)
        if m.close:
            for i in range(18):
                m.box("ink", ((i - 8.5) * .043, .044, .13), (.019, .004, .129))
    for side in (-1, 1):
        x = side * .333
        m.turn(["brass", "gold", "brass"], (x, 0, -.045),
               [(.027, .073), (.093, .066), (.336, .045), (.382, .064)], m.detail(22, 8, 5))
        if m.close:
            for h in (.109, .323):
                m.disk("honey", (x, h, -.045), .075, .024, 14)
    m.rod("gold", (-.418, .397, -.045), (.418, .397, -.045), .066, n=m.detail(24, 9, 6))
    if not m.near:
        return
    for side in (-1, 1):
        m.rod("brass", (side * .394, .397, -.045), (side * .431, .397, -.045), .083, n=12)
    for i, paint in enumerate(("teal", "red", "night")):
        x = (i - 1) * .243
        m.rod("brass", (x, .395, .01), (x, .395, .131), .032)
        m.disk("gold", (x, .399, .137), .04, .124, 10)
        m.disk("steel", (x, .319, .137), .02, .068, 8)
        m.turn(paint, (x, .45, .137), [(0, .023), (.13, .043), (.176, .037)], m.detail(18, 7, 5))
        if m.close:
            m.disk("honey", (x, .621, .137), .041, .018, 12)
            m.disk("honey", (x, .493, .137), .032, .018, 12)
            with m.at((x, .412, .18), pitch=90):
                m.turn("brass", (0, 0, 0), [(-.011, .073), (.012, .073), (.012, .065)], 28, top="stamp")

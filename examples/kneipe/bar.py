"""Modular stepped bar. The 90 cm grid continues around an outside corner."""

from joinery import board
from taps import bridge, faucet, grate


def cupboards(m, width):
    """Keep the back usable as a service counter even in a freestanding run."""
    for i in range(round(width / .45)):
        x = (i + .5) * .45 - width / 2
        m.box("paint", (x, .424, -.45), (.411, .522, .025), omit=("front",))
        if m.close:
            m.box("night", (x, .424, -.462), (.323, .424, .008), omit=("front",))
            m.box("paint", (x, .424, -.467), (.301, .4, .008), omit=("front",))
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
                m.box("paint", (x, .43, .12), (.115, .47, .026), omit=("back",))
            for x in (-width * .36, width * .36):
                m.rod("brass", (x, .175, .1), (x, .175, .246), .024, n=6)
            m.rod("gold", (-width / 2, .175, .246), (width / 2, .175, .246), .021, n=12)
            for x in (-width * .36, width * .36):
                m.rod("honey", (x - .029, .175, .246), (x + .029, .175, .246), .03, n=6)
    board(m, width, .81, .45, -.45, .09)
    m.box("night", (0, .895, -.198), (width, .17, .48))
    board(m, width, 1.056, .09, -.45, .076)
    m.solid("Bar", (0, .528, 0), (width, 1.056, .9))


def tresen(m):
    front(m, 1.8)


def tresen_kurz(m):
    front(m, .9)


def tresenecke(m):
    """Connect a straight run on the left to a -Z return on the right."""
    m.box("night", (-.005, .36, -.005), (.89, .72, .89))
    m.box("beam", (0, .076, 0), (.9, .112, .9))
    board(m, .9, .81, .45, -.45, .09, corner=True)
    m.box("night", (-.204, .895, -.204), (.492, .17, .492))
    board(m, .9, 1.056, .09, -.45, .076, corner=True)
    if m.near:
        for yaw in (0, 90):
            with m.at((0, 0, 0), yaw=yaw):
                m.box("paint", (0, .43, .44), (.744, .524, .014))
                for h in (.155, .704):
                    m.box("gold", (0, h, .441), (.822, .026, .022))
                if m.close:
                    with m.at((0, .43, .454), pitch=90):
                        m.turn("brass", (0, 0, 0), [(-.012, .218), (.013, .218), (.013, .202)], 16, caps=False)
                        m.circle("badge", (0, .013, 0), .202, 16)
    m.solid("Ecke", (0, .528, 0), (.9, 1.056, .9))


def regal(m):
    """Bottle dresser. Shelf tops are at 0.98, 1.46, 1.94 and 2.42 m."""
    m.box("walnut", (0, .475, 0), (1.6, .95, .48))
    m.box("night", (0, 1.814, -.182), (1.59, 1.75, .062))
    board(m, 1.68, .98, .271, -.271, .066, shelf=True)
    m.box("beam", (0, 2.733, -.02), (1.7, .114, .46))
    for side in (-1, 1):
        m.box("upright", (side * .755, 1.84, -.03), (.092, 1.72, .38))
        if m.near:
            m.box("paint", (side * .389, .475, .25), (.71, .783, .032), omit=("back",))
            m.box("night", (side * .389, .475, .268), (.59, .66, .017), omit=("back",))
            with m.at((side * .092, .64, .294), pitch=90):
                m.turn(["brass", "gold", "honey"], (0, 0, 0),
                       [(-.024, .016), (.003, .014), (.008, .024), (.023, .017)], m.detail(10, 6, 4))
            m.box("gold", (side * .755, 1.84, .164), (.023, 1.65, .022), omit=("back",))
            if m.close:
                for i in range(5):
                    m.box("paint", (side * (.161 + i * .114), .47, .28), (.105, .61, .022), omit=("back",))
                for h in (1, 2.61):
                    m.box("brass", (side * .755, h, .154), (.138, .061, .092))
    for h in (1.46, 1.94, 2.42):
        board(m, 1.47, h, .1675, -.1975, .06, shelf=True)
        if m.close:
            m.box("honey", (0, h - .017, .173), (1.47, .014, .011))
            m.rod("gold", (-.735, h + .077, .115), (.735, h + .077, .115), .009, n=6)
    if m.near:
        m.box("gold", (0, 2.7, -.021), (1.74, .026, .475))
        m.box("teal", (0, 2.816, -.02), (1.78, .057, .51))
    m.solid("Schrank", (0, 1.395, 0), (1.62, 2.79, .51))


def zapfanlage(m):
    """Keep the tap order and colours in step with the drinks board and bottle labels."""
    grate(m)
    bridge(m)
    for x, glaze in ((-.232, "kai"), (0, "priel"), (.232, "dorn")):
        faucet(m, x, glaze)

"""Former net loft, exterior shade and individually mountable door leaf."""

from math import atan2, degrees, hypot

from walls import exterior

SPAN, RISE = 6.28, 3.28


def gable(m):
    m.face("night", [(-5.96, 3.3, 0), (5.96, 3.3, 0), (0, 6.51, 0)])
    m.box("night", (0, 3.279, 0), (11.96, .312, .31))
    if m.near:
        m.box("teal", (0, 3.203, .163), (11.98, .089, .059))
        m.box("ivory", (0, 3.326, .148), (11.97, .055, .113))
        if m.close:
            for i in range(-19, 20):
                x = i * .294
                h = 2.934 - abs(x) * .514
                m.box("paint", (x, 3.36 + h / 2, .017), (.278, h, .049))
            for s in (-1, 1):
                for i in range(1, 4):
                    x = s * 1.345 * i
                    h = 2.97 - abs(x) * .52
                    m.box("night", (x, 3.363 + h / 2, .049), (.146, h, .147))
                    m.box("brass", (x, 3.539, .129), (.174, .063, .043))
        m.box("night", (0, 4.824, .05), (.161, 2.88, .153))
        m.box("beam", (0, 4.252, .066), (7.7, .126, .184))


def roof(m):
    angle = degrees(atan2(RISE, SPAN))
    length = hypot(SPAN, RISE)
    for s in (-1, 1):
        with m.at((s * SPAN / 2, 4.85, -4.8), roll=-s * angle):
            m.box("rust", (0, 0, 0), (length, .215, 10.64), omit=("top",) if m.near else ())
            if m.near:
                for i in (-1, 0, 1):
                    for j in (-1, 0, 1):
                        with m.at((i * length / 3, .1075, j * 10.64 / 3), pitch=-90, roll=-s * 90):
                            m.panel("tiles", (0, 0, 0), 10.64 / 3, length / 3)
                for k in (-1, 1):
                    m.box("night", (0, -.071, k * 5.339), (length + .145, .338, .173))
                    m.box("ivory", (0, .029, k * 5.434), (length + .205, .12, .064))
                    if m.close:
                        m.box("gold", (0, -.109, k * 5.44), (length + .126, .05, .041))
            if m.close:
                for i in range(23):
                    m.box("rust", ((i - 11) * length / 23, .106, 0), (.026, .049, 10.61))
        m.box("night", (s * 6.265, 3.123, -4.8), (.145, .254, 10.72))
        if m.near:
            m.box("brass", (s * 6.361, 3.191, -4.8), (.123, .14, 10.755))
        with m.at((0, 0, .136 if s == 1 else -9.736), yaw=90 - 90 * s):
            gable(m)
    m.box("rust", (0, 6.568, -4.8), (.327, .189, 10.826))
    m.box("brick", (-3.83, 5.342, -6.84), (.821, 2.008, .722))
    m.box("night", (-3.83, 6.352, -6.84), (.944, .171, .854))
    if m.near:
        m.box("ivory", (-3.83, 6.223, -6.84), (.89, .088, .784))
        for x in (-4.037, -3.623):
            m.disk("rust", (x, 6.59, -6.84), .151, .321, 10)
            m.disk("copper", (x, 6.754, -6.84), .169, .08, 10)


def haus(m):
    exterior(m)
    roof(m)
    m.box("walnut", (0, -.043, -4.8), (11.77, .106, 9.78), omit=("top",) if m.near else ())
    m.box("ivory", (0, 3.41, -4.8), (11.59, .131, 9.52))
    m.solid("Decke", (0, 3.4, -4.8), (11.62, .24, 9.59))
    if m.near:
        with m.at((0, .011, -4.8), pitch=-90):
            m.panel("planks", (0, 0, 0), 11.77, 9.78)
        for z in (-.344, -2.16, -4.64, -6.72, -9.327):
            m.box("beam", (0, 3.241, z), (11.56, .248, .199))
            if m.close:
                m.box("brass", (0, 3.116, z), (11.475, .018, .116))
                for s in (-1, 1):
                    with m.at((s * 5.303, 2.837, z), roll=-s * 46):
                        m.box("beam", (0, 0, 0), (.837, .155, .191))
                    m.box("night", (s * 5.568, 2.885, z), (.22, .647, .216))
                    m.box("gold", (s * 5.568, 2.59, z), (.24, .062, .243))
        for x in (-5.548, 5.548):
            m.box("beam", (x, 3.245, -4.8), (.186, .176, 9.45))


def tuer(m):
    """Hinge at (0,0,0). The leaf extends in +X and swings inward at yaw 90."""
    m.box("teal", (.491, 1.176, 0), (.982, 2.352, .083))
    if m.near:
        for s in (-1, 1):
            with m.at((.491, 0, 0), yaw=90 - 90 * s):
                for h, height in ((.475, .617), (1.552, 1.293)):
                    m.box("night", (0, h, .046), (.764, height, .021))
                    m.box("paint", (0, h, .061), (.682, height - .085, .019))
                m.box("brass", (0, .063, .055), (.981, .126, .038))
                m.box("gold", (s * .348, .932, .118), (.038, .303, .052))
                for h in (.822, 1.041):
                    m.box("brass", (s * .348, h, .09), (.052, .026, .1))
                if m.close:
                    with m.at((0, 1.647, .083), pitch=90):
                        m.disk("brass", (0, .004, 0), .276, .043)
                        m.disk("gold", (0, .03, 0), .241, .023)
                        m.disk("glass", (0, .043, 0), .201, .012)
                        for i in range(8):
                            with m.at((0, 0, 0), yaw=45 * i):
                                m.disk("ivory", (0, .04, .252), .012, .011, 6)
    m.solid("Blatt", (.491, 1.176, 0), (.982, 2.352, .135))


def wetterdach(m):
    """Shallow copper canopies over the front windows, mounted at the top rear edge."""
    with m.at((0, 0, 0), pitch=19):
        m.box("rust", (0, -.042, .456), (3.642, .084, .912))
        if m.near:
            for i in range(-6, 7):
                m.box("copper" if i % 2 else "coral", (i * .278, 0, .457), (.273, .023, .913))
                if m.close:
                    m.box("gold", (i * .278 - .137, .027, .461), (.026, .045, .926))
    m.box("night", (0, -.393, .839), (3.646, .175, .094))
    if m.near:
        m.box("gold", (0, -.481, .839), (3.671, .039, .114))
        for side in (-1, 1):
            x = side * 1.584
            m.box("night", (x, -.423, .05), (.104, .846, .1))
            m.rod("brass", (x, -.764, .063), (x, -.377, .802), .036, n=m.detail(14, 8, 5))
            if m.close:
                m.rod("gold", (x, -.552, .049), (x, -.415, .486), .019, n=12)
                for z in (.055, .834):
                    m.disk("honey", (x, -.507, z), .07, .049, n=16)

"""Short-wheelbase shop van. The unbadged body and all lettering are local artwork."""

from math import cos, pi, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from examples.autohaus.karosserie import reflection, skin

from examples.baudi.hof.druck import ALU, AMBER, ASH, CREAM, DARK, GOLD, INK, OAK, PETROL, STEEL, brand

AXLES = (-1.463, 1.468)
RUBBER, GLASS, RED = "#18282F", "#345465", "#E3422E"


def livery():
    image = Image.new("RGB", (704, 288), PETROL)
    d = ImageDraw.Draw(image)
    d.polygon([(0, 257), (704, 165), (704, 288), (0, 288)], fill=DARK)
    d.polygon([(0, 0), (90, 0), (0, 216)], fill=GOLD)
    d.polygon([(614, 288), (704, 72), (704, 288)], fill=GOLD)
    brand(image, 92, 83, 520)
    return image


def body(m):
    """Keep actual recesses over all four tyre crowns, including the distant mesh."""
    stations = [(-2.307, .41), (-2.218, .29)]
    n = (12, 7, 4)[m.lod]
    for y in AXLES:
        stations.append((y-.408, .29))
        stations.extend((y-.39*cos(i*pi/n), .342+.39*sin(i*pi/n)) for i in range(n+1))
        stations.append((y+.408, .29))
    stations.extend([(2.192, .29), (2.281, .365)])
    loops = []
    for y, low in stations:
        width = .935 if abs(y) < 2.2 else .872
        top = 1.013 if y > -1.85 else 1.013+.272*(y+1.85)
        edge = [(width, y, low), (width, y, top-.087), (width-.062, y, top)]
        loops.append([(-x, y, z) for x, y, z in edge] + edge[::-1])
    m.put(PETROL, skin(loops))
    m.box(RUBBER, (0, 0, .352), (1.429, 4.428, .159))
    m.box(CREAM, (0, 1.052, 1.452), (1.879, 2.454, 1.174), .061)
    m.box(CREAM, (0, .607, 2.008), (1.811, 3.28, .128), .056)
    m.box(INK, (0, -2.297, .368), (1.824, .164, .209), .053)
    m.box(INK, (0, 2.288, .353), (1.881, .186, .198), .044)
    m.panel(livery, (0, 2.292, 1.64), 1.423, .582, (0, 0, 180))
    for s in (-1, 1):
        m.panel(livery, (s*.952, 1.051, 1.462), 2.215, .906, (0, 0, s*90))
        m.box(RED, (s*.823, 2.281, 1.232), (.116, .072, .647), .018)
        m.box(CREAM, (s*.625, -2.305, .734), (.41, .083, .157), .029)
    m.box(INK, (0, -2.314, .651), (.748, .073, .299), .026)
    if m.near:
        m.box(INK, (0, 2.284, 1.426), (.021, .034, 1.12))
        for s in (-1, 1):
            m.box(AMBER, (s*.8, -2.339, .736), (.102, .034, .139))
            m.box(ALU, (s*.823, 2.292, 1.192), (.119, .073, .136))
            m.box(INK, (s*.144, 2.295, 1.152), (.147, .04, .048))
            m.box(INK, (s*.934, -.005, .511), (.054, 2.037, .103))
        for y in (-2.393, 2.394):
            m.box(CREAM, (0, y, .373), (.421, .033, .101))
    if m.fine:
        for z in (.544, .621, .698, .775):
            m.box(STEEL, (0, -2.354, z), (.665, .014, .02))
        for y in (-2.412, 2.413):
            for x in (-.127, .043, .137):
                m.box(DARK, (x, y, .373), (.069, .012, .038))


def cab(m):
    def section(y, top):
        return [(-.925, y, .936), (-.861, y, top), (.861, y, top), (.925, y, .936)]

    m.put(GLASS, skin([section(-1.883, 1.04), section(-.994, 1.996), section(-.144, 1.996)]))
    if not m.near:
        return
    screen = [(-.843, -1.877, 1.053), (.843, -1.877, 1.053),
              (.79, -1.047, 1.945), (-.79, -1.047, 1.945)]
    m.put(reflection, gw.mesh(screen, [(0, 1, 2), (0, 2, 3)], uv0=[(0, 1), (1, 1), (1, 0), (0, 0)]))
    for s in (-1, 1):
        m.rail(CREAM, [(s*.888, -1.852, .975), (s*.864, -.937, 2.012)], .071)
        m.box(CREAM, (s*.891, -.229, 1.457), (.101, .152, 1.067))
        m.box(INK, (s*.947, -.372, .839), (.028, .179, .052))
        m.rail(INK, [(s*.897, -1.412, 1.099), (s*1.042, -1.321, 1.231)], .029)
        m.box(DARK, (s*1.052, -1.304, 1.285), (.178, .134, .27), .038)
        if m.fine:
            m.box(ALU, (s*1.052, -1.237, 1.285), (.143, .025, .216), .009)
            m.rail(RUBBER, [(s*.109, -1.884, 1.06), (s*.693, -1.799, 1.164)], .012)


def wheels(m):
    for y in AXLES:
        for s in (-1, 1):
            m.disc(RUBBER, (s*.838, y, .342), .342, .219, "+x", 24)
            m.disc(ALU, (s*.937, y, .342), .217, .051, "+x", 24)
            if m.near:
                m.disc(STEEL, (s*.967, y, .342), .1, .035, "+x", 16)
            if m.fine:
                for i in range(8):
                    u, v = .159*cos(i*tau/8), .159*sin(i*tau/8)
                    m.disc(INK, (s*.965, y+u, .342+v), .031, .016, "+x", 8)


def roof_rack(m):
    for y in (-.674, 1.743):
        for s in (-1, 1):
            m.box(DARK, (s*.724, y, 2.101), (.147, .191, .13))
        m.box(ALU, (0, y, 2.18), (1.89, .106, .081))
        m.box(AMBER, (0, y, 2.335), (1.196, .072, .256))
    if m.near:
        for i in range(-3, 4):
            m.box(ASH if i % 2 else OAK, (i*.161, .305, 2.329), (.149, 3.91, .218), .008)
    else:
        m.box(ASH, (0, .305, 2.329), (1.115, 3.91, .218))


def kastenwagen(m):
    body(m)
    cab(m)
    wheels(m)
    roof_rack(m)
    m.solid("rumpf", (0, 0, .503), (1.876, 4.628, 1.006))
    m.solid("kabine", (0, .469, 1.535), (1.851, 3.619, 1.058))
    m.solid("ladung", (0, .305, 2.308), (1.143, 3.906, .296))

"""One sleeping surface for all three frames. The headboard is at local -Z in the game."""

from functools import partial

import greenware as gw
from greenware.geom import profile_rounded_rect

from finishes import BERRY, BLUE, BRASS, CHALK, GOLD, GREEN, HONEY, INK, LINEN, OAK, TIDE, WALNUT, quilt


def pillow(m, x, detailed):
    if m.fine:
        profiles = [profile_rounded_rect(.737*f, .444*f, .064, corner_steps=4 if detailed else 2) for f in (.76, 1, .95, .72)]
        m.put(CHALK, gw.loft(profiles, .176, at=(x, .668, .522), turn=(11, 0, 0), crease_deg=79))
    else:
        m.box(CHALK, (x, .65, .624), (.713, .419, .163), turn=(11, 0, 0))


def linen(m, width, colour, trim, detailed):
    """Cover height .55, woven runner .023 higher and pillow centres at .642."""
    m.box(CHALK, (0, 0, .396), (width-.058, 2.024, .176), .043)
    m.box(LINEN, (0, -.265, .497), (width-.018, 1.57, .106), .042)
    m.box(CHALK, (0, .367, .543), (width-.012, .22, .052), .019)
    runner = m.box(colour, (0, -.655, .554), (width+.016, .534, .038), .012)
    m.top(runner, partial(quilt, colour, trim))
    for x in (-.43, .43) if width > 1.2 else (0,):
        pillow(m, x, detailed)
    if m.near:
        for side in (-1, 1):
            x = side*(width/2+.011)
            m.box(colour, (x, -.655, .432), (.026, .528, .236), .01)
            if m.fine:
                for y in (-.872, -.438):
                    m.box(trim, (x+side*.015, y, .437), (.005, .019, .208))


def spindle(m, width, cabin):
    paint = INK if cabin else GREEN
    m.box(paint, (0, 0, .256), (width+.044, 2.13, .146), .013)
    m.box(OAK, (0, 0, .311), (width+.078, 2.154, .043), .012)
    m.box(OAK, (0, 1.058, 1.07), (width+.12, .14, .096), .021)
    for side in (-1, 1):
        x = side*(width/2-.025)
        m.box(paint, (x, 1.051, .511), (.099, .089, 1.022), .014)
        m.box(WALNUT, (x, -.96, .092), (.091, .105, .184), .008)
        if m.fine:
            m.oval(HONEY, (x, 1.058, 1.157), (.058, .058, .065), sides=16 if cabin else 9)
    if m.near:
        n = 6 if cabin else 11
        for i in range(1, n+1):
            m.box(paint, (width*(i/(n+1)-.5), 1.045, .677), (.073, .06, .69), .012)
    else:
        m.box(paint, (0, 1.044, .677), (width-.15, .06, .69))
    if cabin:
        m.box(INK, (0, 0, .0915), (width-.22, 1.952, .183))
        if m.near:
            for y in (-.46, .46):
                m.box(BLUE, (width/2-.061, y, .105), (.098, .892, .134), .018)
                m.box(BRASS, (width/2+.002, y, .133), (.028, .154, .031))


def upholstered(m, width):
    m.box(WALNUT, (0, 0, .071), (width-.18, 1.84, .142))
    m.box(TIDE, (0, 0, .236), (width+.09, 2.115, .188), .047)
    m.box(BRASS, (0, 0, .151), (width+.064, 2.094, .023))
    m.box(INK, (0, 1.066, .645), (width+.25, .138, 1.29), .042)
    if m.near:
        for i in range(7):
            x = (i-3)*.267
            m.box(TIDE, (x, .972, .863), (.26, .12, .743), .048)
            if m.fine:
                m.disc(GOLD, (x, .907, .912), .02, .014, "+y", 16)
        m.box(BRASS, (0, 1.066, 1.305), (width+.224, .114, .03), .01)


def bed(m, kind):
    width, paint, binding = {
        "spindle": (1.76, BERRY, LINEN),
        "cabin": (1.04, BLUE, CHALK),
        "suite": (1.84, TIDE, GOLD),
    }[kind]
    if kind == "suite":
        upholstered(m, width)
    else:
        spindle(m, width, kind == "cabin")
    linen(m, width, paint, binding, kind != "spindle")
    m.solid("mattress", (0, 0, .275), (width+.06, 2.14, .55))
    board = 1.316 if kind == "suite" else 1.12
    m.solid("headboard", (0, 1.045, (board+.55)/2), (width+.1, .137, board-.55))

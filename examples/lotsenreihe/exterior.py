"""Three shipwrights' gables and two low, contemporary cedar wings."""

from math import cos, sin, tau

import greenware as gw

from examples.cladding import open_box
from examples.glow import lamp
from finishes import ASH, BRASS, CORAL, GLASS, INK, MILK, NAVY, OAK, SLATE, TEAL, TIN, WHITE
from roofs import gable, wing


def porthole(m, x, y, z, r):
    m.disc(INK, (x, y-.034, z), r, .068, "+y", 36)
    m.disc(WHITE, (x, y-.078, z), r*.941, .036, "+y", 36)
    m.disc(GLASS, (x, y-.105, z), r*.736, .02, "+y", 36)
    if m.near:
        m.box(WHITE, (x, y-.126, z), (r*1.52, .03, .047))
        m.box(WHITE, (x, y-.123, z), (.047, .026, r*1.5))
    if m.fine:
        for i in range(8):
            angle = tau*i/8
            m.disc(BRASS, (x+r*.837*cos(angle), y-.104, z+r*.837*sin(angle)), .022, .017, "+y", 8)


def shutters(m, centre, width, colour, sides=(-1, 1)):
    for side in sides:
        x = centre+side*(width/2+.319)
        m.box(colour, (x, -.05, 1.65), (.41, .1, 1.79))
        if m.near:
            for z in (.921, 2.379):
                m.box(INK, (x, -.121, z), (.357, .042, .061))
        if m.fine:
            for i in range(10):
                m.box(SLATE, (x, -.115, 1.111+i*.121), (.337, .057, .065), turn=(19, 0, 0))


def corners(m, h, paint):
    r = h.width/2
    for side in (-1, 1):
        for y, back in ((.094, "+y"), (h.depth-.094, "-y")):
            at = (side*(r-.076), y, h.ceiling/2)
            m.put(paint, open_box((.152, .332, h.ceiling), back, at=at))
        if m.near:
            x = side*(r-.24)
            m.disc(SLATE, (x, -.094, 1.512), .063, 2.946, sides=12)
            if m.fine:
                for z in (.28, 1.64, 2.88):
                    m.disc(TIN, (x, -.094, z), .072, .051, sides=12)


def vane(m, ridge):
    """A copper cutter on the ridge, shaped from two sails and a folded hull."""
    y = .416
    m.disc(INK, (0, y, ridge+.761), .022, 1.174, sides=10)
    m.oval(BRASS, (0, y, ridge+1.366), (.059, .059, .059), sides=9)
    m.box(BRASS, (0, y, ridge+.612), (1.29, .039, .033))
    if m.near:
        m.oval(TEAL, (0, y, ridge+.38), (.081, .081, .091))
    for poly, colour in (
        (((-.453, .721), (.452, .721), (.317, .603), (-.321, .603)), BRASS),
        (((-.374, .754), (-.032, 1.271), (-.032, .754)), TEAL),
        (((.035, .754), (.035, 1.18), (.298, .754)), BRASS),
        (((.026, 1.195), (.026, 1.314), (.254, 1.243)), CORAL),
    ):
        points = [(x, y+.018*side, ridge+z) for side in (-1, 1) for x, z in poly]
        n = len(poly)
        faces = [(0, i+1, i) for i in range(1, n-1)]
        faces.extend((n, n+i, n+i+1) for i in range(1, n-1))
        for i in range(n):
            j = (i+1) % n
            faces.extend(((i, j, j+n), (i, j+n, i+n)))
        m.put(colour, gw.mesh(points, faces, crease_deg=25))


def awning(m):
    """A striped canvas shade above Brise's writing desk."""
    for i in range(-4, 5):
        x, cloth = -.03+.246*i, WHITE if i % 2 else TEAL
        m.box(cloth, (x, -.523, 2.612), (.246, 1.04, .044), turn=(19, 0, 0))
        m.box(cloth, (x, -1.032, 2.359), (.246, .027, .154))
        if m.fine:
            m.box(ASH, (x, -1.048, 2.313), (.245, .005, .012))
    if m.near:
        for x in (-1.069, 1.009):
            m.rail(INK, [(x, -.142, 1.986), (x, -1.001, 2.409)], .017)


def cottage(m, h, finish):
    gable(m, h, finish)
    corners(m, h, WHITE)
    m.box(WHITE, (0, -.095, 3.14), (h.width, .19, .12))
    m.box(WHITE, (0, h.depth+.09, 3.14), (h.width, .18, .12))
    x = h.entry
    m.box(INK, (x, -.514, 2.694), (2.12, 1.028, .133))
    m.box(WHITE, (x, -1.059, 2.663), (2.156, .062, .144))
    if h.number == "1":
        shutters(m, -1.28, 3.15, NAVY)
        vane(m, h.ceiling+.12+h.rise)
    elif h.number == "3":
        for centre in (-2.56, 2.56):
            shutters(m, centre, 2.14, CORAL, (-1,) if centre < 0 else (1,))
    else:
        shutters(m, -.03, 1.75, TEAL)
        awning(m)
    porthole(m, 0, 0, 3.19+h.rise*.398, .45 if h.number != "3" else .62)
    if not m.near:
        return
    for side in (-1, 1):
        u = x+side*.934
        m.box(WHITE, (u, -.449, 2.575), (.104, .899, .105))
        m.box(WHITE, (u, -.349, 2.327), (.091, .734, .076), turn=(-36, 0, 0))
        m.box(WHITE, (u, -.069, 2.335), (.102, .138, .408))
        for i in range(1, 5):
            offset = h.width*i*.077
            height = h.rise*(1-offset*2/h.width)-.23
            m.box(WHITE, (side*offset, -.044, 3.209+height/2), (.066, .088, height))
    if m.fine:
        for i in range(11):
            m.box(ASH, (x+(i-5)*.136, -.515, 2.606), (.096, .991, .043))


def villa(m, h):
    side = -1 if h.entry > 0 else 1
    wing(m, h, side)
    corners(m, h, INK)
    r = h.width/2
    m.box(INK, (0, -.281, 3.134), (h.width-.31, .56, .139))
    m.box(OAK, (0, -.29, 3.039), (h.width-.39, .468, .051))
    m.box(INK, (h.entry, -.769, 2.762), (3.45, 1.535, .192))
    m.box(ASH, (h.entry, -.74, 2.634), (3.332, 1.467, .064))
    m.box(lamp(MILK), (h.entry, -1.411, 2.583), (3.108, .052, .038))
    for i in range(3 if h.entry > 0 else 4):
        x = (r-.489-i*.195)*side
        m.box(ASH, (x, -.249, 1.518), (.092, .498, 3.036))
        m.solid(f"fin{i}", (x, -.249, 1.518), (.092, .498, 3.036))
    if not m.near:
        return
    for i in range(8):
        x = h.entry-side*(1.021+i*.139)
        m.box(ASH if i % 3 else OAK, (x, -.12, 1.29), (.073, .24, 2.58))
    if m.fine:
        for i in range(16):
            m.box(ASH, (side*(1.42+i*.303), -.275, 2.974), (.057, .542, .079))

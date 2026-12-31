"""Windhuf's gambrel barn, open stalls, tack and jumping paddock."""

from math import cos, sin, tau
from random import Random

import greenware as gw

from craft import FarmWall, block, brace, shell, sheet
from finishes import POLISHED, fold, rubbed_oak, straw
from masonry import Opening, carpet, window
from roofs import end_wall, pitch
from surfaces import (BEAM, BRASS, CREAM, DECK, HEMP, IRON, OAK, PETROL, SAND, TAR, WINE,
                      boards, clinker, setts)

RED, TILE, STRAW = "#A2382C", "#38494F", "#DAAD4A"


def cupola(m):
    m.box(CREAM, (0, 5, 8.07), (1.87, 1.87, 1.84))
    for sign in (-1, 1):
        m.box(TILE, (0, 5+sign*.94, 8.49), (1.41, .033, .69))
        m.box(TILE, (sign*.94, 5, 8.49), (.033, 1.41, .69))
        if m.near:
            for i in range(4):
                z = 8.22+i*.169
                m.box(PETROL, (0, 5+sign*.984, z), (1.42, .103, .066))
                m.box(PETROL, (sign*.984, 5, z), (.103, 1.42, .066))
    m.box(BEAM, (0, 5, 9.02), (2.24, 2.24, .12))
    m.put(PETROL, gw.mesh([(-1.12, 3.88, 9.08), (1.12, 3.88, 9.08), (1.12, 6.12, 9.08),
                           (-1.12, 6.12, 9.08), (0, 5, 10.36)],
                          [(i, (i+1) % 4, 4) for i in range(4)]))
    m.disc(IRON, (0, 5, 10.94), .04, 1.27, sides=8)
    m.oval(BRASS, (0, 5, 10.42), (.16, .16, .16), sides=8)
    sheet(m, BRASS, [(0, 5, 10.92), (1.44, 5.15, 11.31), (0, 5, 11.49)])


def barn(m):
    h = 3.97
    sides = [window(i, 2.09, 1.65, 3.34, 3) for i in (2.48, 6.58, 10.68)]
    shell(m, 6.6, 14, h, clinker, [window(-5.27), Opening(0, 3.9, 0, 3.25), window(5.27)],
          [sides, sides], [window(-4.18), Opening(0, 3.38, 0, 3.21), window(4.18)], setts)
    eaves, hip, ridge = 4.1, 6.61, 7.77
    outline = [(-6.6, eaves), (-4.65, hip), (0, ridge), (4.65, hip), (6.6, eaves)]
    for a, b in zip(outline, outline[1:]):
        pitch(m, TILE, (a[0], a[1]+.14), (b[0], b[1]+.14), -.44, 14.44, CREAM)
        brace(m, CREAM, a, b, -.456, .176, .11)
        if m.fine:
            for j in range(1, 18):
                brace(m, "#4D6165", (a[0], a[1]+.149), (b[0], b[1]+.149), .82*j, .042, .052)
    for i in range(1, 4):
        end_wall(m, RED, [outline[0], outline[i+1], outline[i]], 0, 14)
    cupola(m)
    m.box(CREAM, (0, -.076, 4.078), (13.16, .145, .198))
    for sign in (-1, 1):
        x = sign*3.04
        m.box(RED, (x, -.155, 1.63), (1.94, .19, 3.19))
        for dx in (-.87, .87):
            brace(m, CREAM, (x+dx, .17), (x-dx, 3.11), -.263, .111, .049)
        if m.near:
            for dx in (-.91, .91):
                m.box(CREAM, (x+dx, -.259, 1.64), (.12, .068, 3.18))
            for z in (.104, 3.16):
                m.box(CREAM, (x, -.261, z), (1.8, .064, .12))
            brace(m, CREAM, (sign*5.61, 4.12), (sign*2.7, 6.89), -.05, .14)
            m.box(CREAM, (sign*2.56, -.05, 5.54), (.16, .149, 2.74))
        if m.fine:
            for i in range(-4, 5):
                m.box(WINE, (x+.18*i, -.251, 1.62), (.012, .008, 2.91))
            m.disc(IRON, (sign*2.37, -.267, 1.32), .085, .064, "+y", 12)
    m.box(IRON, (0, -.172, 3.42), (8.28, .174, .149))
    m.disc(CREAM, (0, -.055, 6.26), .691, .167, "+y", 32)
    m.disc(PETROL, (0, -.148, 6.26), .58, .039, "+y", 32)
    if m.near:
        for i in range(4):
            m.box(CREAM, (0, -.183, 6.26), (1.16, .039, .05), turn=(0, 45*i, 0))
        FarmWall(m, h, y=8.91, paint=DECK).run(-6.3, -2.03)
        FarmWall(m, h, x=-1.88, paint=DECK).run(8.76, 13.7, Opening(11.2, 1.57, 0, 2.45))
        carpet(m, boards, -6.3, -2.03, 9.06, 13.7, .028)


def loose_straw(m, edge):
    """A few tapered stalks bridge the irregular edge and the paving below."""
    rng = Random(742)
    for (a, b, _), (c, d, _) in zip(edge, edge[1:]):
        for _ in range(9):
            t, angle = rng.random(), rng.uniform(0, tau/2)
            x, y = a+t*(c-a), b+t*(d-b)-rng.uniform(0, .04)
            dx, dy = cos(angle), sin(angle)
            length = rng.uniform(.045, .12)
            y = max(y, -.27+length*dy)
            points = [(x-length*dx, y-length*dy, .001),
                      (x+.006*dy, y-.006*dx, .006), (x+length*dx, y+length*dy, .011),
                      (x-.006*dy, y+.006*dx, .006)]
            m.put(rng.choice((HEMP, STRAW, DECK)), gw.mesh(points, [(0, 1, 2), (0, 2, 3)]))


def bedding(m):
    """Slope the bed from 13 mm to 3 mm where loose straw spills through the opening."""
    points = [(-1.785, .057, .013), (1.785, .057, .013), (1.785, 4.14, .013), (-1.785, 4.14, .013)]
    faces = [(0, 1, 2), (0, 2, 3)]
    if m.near:
        edge = [(.326, .057, .013), (.51, -.128, .003), (.727, -.104, .003), (.92, -.238, .003),
                (1.104, -.162, .003), (1.44, -.217, .003), (1.64, -.096, .003), (1.757, .057, .013)]
        points.extend([(1.04, .057, .013), *edge])
        faces.extend((4, i, i+1) for i in range(5, len(points)-1))
        if m.fine:
            loose_straw(m, edge)
    uv = [((x+1.8)/3.6, (4.2-y)/4.5) for x, y, _ in points]
    m.put(straw, gw.mesh(points, faces, uv0=uv))


def stall(m):
    """The offset opening faces the centre aisle, with a solid kickboard below the bars."""
    at, size = (-.79, 0, .62), (2.16, .114, 1.23)
    gate = m.box(rubbed_oak, at, size, .009)
    x, z = fold(gate)
    gate.uv0[:, 0] = .5+(x-at[0])/size[0]
    gate.uv0[:, 1] = .5+(at[2]-z)/size[2]
    m.solid("kickboard", at, size)
    block(m, BEAM, (-1.839, 2.075, .659), (.108, 4.15, 1.32))
    block(m, BEAM, (1.839, 2.075, .659), (.108, 4.15, 1.32))
    bedding(m)
    for x in (-1.834, .249, 1.834):
        m.box(PETROL, (x, 0, 1.192), (.154, .183, 2.384), .009)
        if m.near:
            m.oval(BRASS, (x, 0, 2.418), (.084, .084, .098), sides=10)
    for z in (.114, 1.222, 2.159):
        m.box(PETROL, (-.79, 0, z), (2.152, .157, .092), .011)
    if m.near:
        for i in range(1, 13):
            m.disc(IRON, (-1.837+.16*i, 0, 1.677), .022, .944, sides=6)
        for side in (-1, 1):
            m.box(DECK, (side*1.841, 2.078, 1.36), (.162, 4.156, .098))
        m.box(BRASS, (-.79, -.067, .928), (.54, .048, .229), .018)
        if m.fine:
            for z in (.9, 1.2):
                m.disc(IRON, (.249, -.098, z), .051, .022, "+y", 12)
            grip = [(.249, -.093, .9), (.249, -.243, .9), (.249, -.243, 1.2), (.249, -.093, 1.2)]
            m.rail(POLISHED, grip, .032, .046, 12)


def saddle(m):
    """A trestle, wool blanket, shaped leather saddle, stirrup leathers and irons."""
    block(m, OAK, (0, 0, .579), (.193, .87, 1.158))
    for y in (-.347, .347):
        for side in (-1, 1):
            brace(m, DECK, (side*.323, .021), (0, 1.096), y, .085, .105)
    m.solid("blanket", (0, 0, .879), (.73, .93, .73))
    m.oval(WINE, (0, 0, 1.068), (.423, .486, .163))
    m.oval(BEAM, (0, -.02, 1.193), (.289, .418, .131))
    for sign in (-1, 1):
        m.oval(OAK, (0, .316*sign, 1.236), (.281, .123, .135))
        m.oval(WINE, (sign*.341, 0, .936), (.096, .427, .272))
        m.oval("#553429", (sign*.398, -.097, 1.01), (.085, .232, .24))
        if m.near:
            x = sign*.48
            m.rail(TAR, [(sign*.2, -.181, 1.225), (x, -.17, 1.063), (x, -.081, .649)], .019)
            m.rail(BRASS, [(x, -.081, .649), (x, -.185, .468), (x, .024, .468),
                           (x, -.081, .649)], .016, .025)
            if m.fine:
                m.disc(BRASS, (x, -.162, 1.097), .032, .032, "+x")
                m.box(IRON, (x, -.081, .472), (.098, .18, .018))


def fence(m):
    """Two half-posts join within each run and also finish the open gate ends."""
    m.solid("rails", (0, 0, .667), (4, .174, 1.334))
    for x in (-1.943, 1.943):
        m.box(CREAM, (x, 0, .688), (.111, .162, 1.4))
        if m.near:
            m.box(CREAM, (x, 0, 1.411), (.112, .179, .082), .014)
    for z in ((.33, .77, 1.21) if m.near else (.44, 1.17)):
        m.box(SAND, (0, .097, z), (3.99, .078, .132))
        if m.fine:
            for x in (-1.942, 1.942):
                m.disc(IRON, (x, .134, z), .017, .015, "+y", 6)


def trough(m):
    """Galvanised trough with a recessed water line and float valve."""
    block(m, PETROL, (0, 0, .337), (1.848, .713, .674), .043)
    m.box("#73AEBB", (0, 0, .681), (1.745, .646, .015))
    for side in (-1, 1):
        m.box(IRON, (.89*side, 0, .697), (.055, .719, .105))
        m.box(IRON, (0, .335*side, .697), (1.745, .051, .105))
        if m.near:
            m.box(BEAM, (.63*side, 0, .087), (.102, .857, .174))
    if m.near:
        m.box(BRASS, (.722, 0, .751), (.292, .612, .123), .018)
        if m.fine:
            m.rail(IRON, [(.967, 0, .053), (.967, 0, .78), (.813, 0, .78)], .03, .071)


def bridles(m):
    """Wall rail with leather straps, cheekpieces and brass buckles."""
    block(m, BEAM, (0, -.048, 1.032), (2.246, .096, .214), .014)
    for x, leather in ((-.714, TAR), (0, WINE), (.714, TAR)):
        m.disc(BRASS, (x, -.181, 1.024), .039, .218, "+y", 10)
        if m.near:
            m.disc(BRASS, (x, -.286, 1.024), .064, .034, "+y", 10)
            m.rail(leather, [(x-.15, -.191, .294), (x-.119, -.191, 1.055),
                             (x+.119, -.191, 1.055), (x+.15, -.191, .294)], .023, .11, 6)
            m.rail(leather, [(x-.153, -.194, .414), (x, -.324, .303),
                             (x+.153, -.194, .414)], .022, .064, 6)
            m.disc(BRASS, (x, -.19, .275), .024, .305, "+x", 9)
            if m.fine:
                for sign in (-1, 1):
                    u = x+sign*.146
                    m.box(BRASS, (u, -.198, .564), (.077, .057, .043))
                    m.rail(BRASS, [(u+.063*cos(tau*i/10), -.194, .269+.063*sin(tau*i/10))
                                   for i in range(11)], .011, sides=5)
                m.rail(leather, [(x-.151, -.211, .278), (x-.28, -.157, .025),
                                 (x+.288, -.157, .025), (x+.151, -.211, .278)], .014, .12, 6)


def jump(m):
    m.solid("jump", (0, 0, .451), (3.57, .197, .902))
    for side in (-1, 1):
        m.box(PETROL, (side*1.72, 0, .67), (.14, .146, 1.34))
        m.box(OAK, (side*1.72, 0, .057), (.28, .89, .114))
        if m.near:
            m.box(CREAM, (side*1.72, 0, 1.334), (.17, .17, .12), .012)
            sheet(m, RED if side == 1 else CREAM, [(side*1.72, 0, 1.351), (side*1.72, 0, 1.613),
                                                    (side*2.18, -.044, 1.491)])
    for z in (.42, .88):
        m.disc(CREAM, (0, 0, z), .062, 3.333, "+x", 10)
        for x in (-1.04, 0, 1.04):
            m.disc(RED, (x, 0, z), .064, .507, "+x", 10)


def hay(m):
    m.solid("bale", (0, 0, .593), (1.42, 1.19, 1.18))
    m.disc(STRAW, (0, 0, .603), .603, 1.426, "+x", 22)
    if m.near:
        for x in (-.417, .417):
            m.disc(BEAM, (x, 0, .603), .61, .032, "+x", 22)
        for i, colour in enumerate((HEMP, STRAW, DECK, HEMP)):
            m.disc(colour, (0, 0, .603), .51-i*.136, 1.435+.008*i, "+x", 22)
        if m.fine:
            for i in range(32):
                y, z = cos(tau*i/32)*.599, .603+sin(tau*i/32)*.599
                m.rail(HEMP, [(-.699, y, z), (.694, y, z)], .01, sides=5)

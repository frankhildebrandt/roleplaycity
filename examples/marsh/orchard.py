"""Goldrenette. A stepped roof covers a press bay and a smaller timber-framed shop."""

from math import cos, sin, tau

from craft import FarmWall, block, brace, shell, wheel
from masonry import Opening, window
from roofs import chimney, gable
from surfaces import (BEAM, BRASS, COPPER, CREAM, DECK, HEMP, IRON, OAK, PETROL, SAND, STEEL,
                      WINE, ZINC, limewash, pantiles)


def press_house(m):
    h = 3.64
    side = [window(i, 2.19, 1.09, 2.79, 3) for i in (2.53, 6.42)]
    shell(m, 8.5, 9.5, h, limewash,
          [window(-6.07, 2.43), Opening(-1.8, 3.36, 0, 3), window(1.13, 1.18),
           window(3.43, 1.48), Opening(5.3, 1.87, 0, 2.54), window(7.36, 1.44)],
          [side, side], [window(-5.41, 2.34), window(-.42, 2.34), window(5.31, 2.34)])
    FarmWall(m, h, x=2.2, paint=SAND).run(.3, 9.2, Opening(4.23, 2.2, 0, 2.56))
    gable(m, -8.5, 2.2, 0, 9.5, h+.13, 3.68, limewash, BEAM, pantiles, 0, valley=True)
    gable(m, 2.2, 8.5, 0, 9.5, h+.13, 1.69, limewash, BEAM, pantiles, 0)
    chimney(m, -5.82, 6.46, 5.2, 2.77)
    for x in (-8.38, -4.163, 2.2, 8.38):
        m.box(BEAM, (x, -.085, 1.86), (.211, .177, 3.72))
    m.box(BEAM, (0, -.076, 3.705), (17.03, .157, .244))
    for sign in (-1, 1):
        brace(m, BEAM, (-3.15+sign*5.25, 3.75), (-3.15, 7.409), -.059, .157, .129)
        brace(m, BEAM, (5.35+sign*3.13, 3.76), (5.35, 5.441), -.062, .144, .133)
    m.box(WINE, (5.35, -.738, 3.49), (6.241, 1.575, .123), turn=(11, 0, 0))
    m.box(CREAM, (5.35, -1.499, 3.24), (6.24, .061, .25))
    if m.near:
        for i in range(10):
            x = 2.516+i*.63
            m.box(HEMP, (x, -.751, 3.506), (.291, 1.573, .122), turn=(11, 0, 0))
            m.box(WINE, (x, -1.533, 3.223), (.292, .022, .255))
        for x in (2.41, 8.197):
            block(m, BEAM, (x, -1.32, 1.675), (.131, .131, 3.35))
        for sign in (-1, 1):
            brace(m, BEAM, (-3.15+sign*4.74, 3.85), (-3.15+sign*2.35, 5.411), -.091)
            m.box(BEAM, (-3.15+sign*2.353, -.064, 4.68), (.135, .12, 1.84))
            m.oval("#A72C29", (-3.15+sign*.243, -.076, 5.706), (.48, .16, .565))
        m.rail(BEAM, [(-3.17, -.22, 6.137), (-3.329, -.22, 6.601)], .044)
        m.oval("#588643", (-2.926, -.195, 6.463), (.34, .094, .118), (0, -27, 0))
        m.box(BEAM, (5.35, -.061, 4.522), (.148, .13, 1.647))
        if m.fine:
            for x in (-8.398, 8.409):
                m.disc(ZINC, (x, .21, 1.817), .064, 3.634, sides=10)
            m.oval(CREAM, (-3.442, -.23, 5.929), (.067, .026, .112), (0, 20, 0))


def press(m):
    """Basket screw, locking hoops, drive wheel and a spout over the collection pail."""
    m.solid("frame", (0, 0, 1.16), (2.18, 1.62, 2.32))
    for sign in (-1, 1):
        x = sign*.983
        m.box(PETROL, (x, 0, 1.13), (.206, .223, 2.26))
        m.box(STEEL, (x, 0, .098), (.269, 1.419, .196))
        if m.near:
            for y in (-.122, .122):
                brace(m, IRON, (x, 1.696), (sign*.583, 2.154), y)
            for z in (.35, 1.931):
                m.disc(BRASS, (x, -.12, z), .041, .082, "+y", 8)
    m.box(PETROL, (0, 0, 2.166), (2.263, .277, .234))
    m.box(IRON, (0, 0, .345), (2.204, .367, .17))
    m.disc(COPPER, (0, 0, .462), .884, .179, sides=32)
    m.disc(OAK, (0, 0, .967), .724, .912, sides=32)
    if m.near:
        for i in range(24):
            a = tau*i/24
            m.box(DECK if i % 3 else HEMP, (.728*sin(a), -.728*cos(a), .968),
                  (.173, .037, .892), turn=(0, 0, 15*i))
    for z in (.675, 1.283):
        m.disc(IRON, (0, 0, z), .779, .078, sides=28)
    m.disc(BEAM, (0, 0, 1.49), .693, .158, sides=28)
    m.disc(STEEL, (0, 0, 2.19), .088, 1.36, sides=16)
    m.disc(BRASS, (0, 0, 2.275), .2, .138, sides=14)
    m.disc(IRON, (0, -.234, 2.155), .082, .437, "+y")
    wheel(m, 0, -.462, 2.155, .532, WINE, 8)
    if m.near:
        m.rail(COPPER, [(0, -.77, .474), (0, -1.031, .474), (0, -1.031, .361)], .034, .075)
        m.lathe(ZINC, (0, -1.036, .005), [(0, 0), (.153, 0), (.189, .295),
                                          (.17, .295), (.14, .041), (0, .041)])
    if m.fine:
        for i in range(15):
            m.disc(IRON, (0, 0, 1.654+.084*i), .108, .034, sides=12)
        m.disc(DECK, (.53, -.606, 2.155), .044, .266, "+y", 12)


def tun(m):
    m.solid("cask", (0, 0, .613), (1.01, 1.04, 1.226))
    m.lathe(OAK, (0, 0, 0), [(0, 0), (.466, 0), (.55, .406), (.55, .817),
                              (.466, 1.23), (0, 1.23)], sides=24)
    for z in (.133, .436, .781, 1.095):
        m.disc(IRON, (0, 0, z), .565 if .3 < z < .9 else .518, .054)
    if m.near:
        for i in range(16):
            a = tau*i/16
            m.rail(BEAM, [(r*sin(a), r*cos(a), z) for r, z in
                          ((.461, .026), (.55, .428), (.55, .816), (.461, 1.204))], .009, sides=5)
        m.disc(DECK, (0, 0, 1.224), .424, .019)
        m.disc(BRASS, (0, -.581, .337), .056, .258, "+y", 10)
        m.disc(BRASS, (0, -.675, .362), .027, .18, sides=10)
        m.box(WINE, (0, -.675, .452), (.14, .045, .041), .014)


def bin_of_apples(m):
    """Field crate with a fixed packed load. Loose counter samples use shop_apfel."""
    block(m, BEAM, (0, 0, .262), (1.19, .956, .524))
    m.box(WINE, (0, 0, .539), (1.114, .881, .061))
    if m.near:
        for side in (-1, 1):
            for i in range(3):
                m.box(DECK, (0, side*.498, .106+.187*i), (1.24, .044, .167))
                m.box(OAK, (side*.615, 0, .106+.187*i), (.047, .959, .167))
            for x in (-.512, .512):
                m.box(HEMP, (x, side*.532, .28), (.088, .035, .56))
    n = (7, 5, 3)[m.lod]
    for j in range(n-1):
        for i in range(n):
            x, y = 1.101*((i+.5)/n-.5), .897*((j+.5)/(n-1)-.5)
            r = .523/n
            paint = ("#B52820", "#D64927", "#C9922E", "#A83225", "#DA602F")[(i*3+j*7) % 5]
            m.oval(paint, (x, y, .566+.022*cos(i+4*j)), (r, r, .078), sides=6)
            if m.fine and (i+j) % 3 == 0:
                m.disc(BEAM, (x, y, .642+.022*cos(i+4*j)), .005, .044, sides=5)

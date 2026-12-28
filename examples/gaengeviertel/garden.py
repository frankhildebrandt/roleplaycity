"""Windbreaks, salt-tolerant coastal roses and a raised-flag letterbox."""

from math import cos, sin, tau
from random import Random

import greenware as gw

from surfaces import (BEAM, BRASS, CREAM, DECK, IRON, MOSS, OAK, OXIDE, PETROL, SOAP, TAR, ZINC)


def fence(m):
    m.solid("pickets", (0, 0, .41), (2.483, .169, .82))
    for z in (.206, .649):
        m.box(SOAP, (0, .045, z), (2.442, .078, .094))
    for side in (-1, 1):
        x = side*1.168
        m.box(PETROL, (x, 0, .463), (.132, .148, .926))
        if m.near:
            m.box(CREAM, (x, 0, .965), (.166, .184, .078), .012)
    count = 13 if m.near else 7
    for i in range(count):
        x = (i-(count-1)/2)*2.12/count
        h = .696+.125*x*x
        m.box(CREAM, (x, -.032, h/2+.033), (.11 if m.near else .207, .058, h))
        if m.fine:
            m.box(SOAP, (x, -.031, h+.036), (.077, .054, .077), turn=(0, 45, 0))


def bush(m):
    """Low branching clumps keep the silhouette even after the individual petals drop out."""
    rng = Random(852)
    m.solid("root", (0, 0, .243), (1.758, .578, .486))
    m.box(OAK, (0, 0, .136), (1.86, .618, .272))
    if m.near:
        m.box(DECK, (0, 0, .281), (1.927, .653, .067))
        m.box(BEAM, (0, 0, .314), (1.791, .544, .029))
    clumps = 6 if m.near else 4
    tops = []
    for i in range(clumps):
        x = -.752+1.51*i/(clumps-1)
        y = rng.uniform(-.094, .073)
        h = rng.uniform(.26, .527)
        tops.append((x, y, .225+h*1.32))
        width = .324 if m.near else .431
        m.oval(("#42633B", "#617836", MOSS)[i % 3], (x, y, .225+h*.63), (width, .345, h*.69), sides=6)
    count = (29, 10, 4)[m.lod]
    for i in range(count):
        if m.fine:
            x, y = rng.uniform(-.937, .92), rng.uniform(-.34, .304)
            z = rng.uniform(.65, 1.094)-.413*abs(y)
        else:
            x, y, z = tops[i % clumps]
            y += .118 if i >= clumps else -.114
            z -= .028
        colour = ("#DE6573", "#FBAFA6", "#C03F53", "#FBDAB7")[i % 4]
        m.oval(colour, (x, y, z), (.089, .089, .074), sides=6)
        if m.fine:
            m.rail(MOSS, [(x*.932, 0, .335), (x, y, z)], .01, sides=5)
            m.oval("#F9C594", (x, y-.058, z+.04), (.032, .027, .031), sides=5)
            for k in range(3):
                u, v = cos(tau*k/3+i), sin(tau*k/3+i)
                a, b = .14*u, .14*v
                points = [(x, y, z-.087), (x+b*.44+a*.67, y-a*.44+b*.67, z-.008),
                          (x+a, y+b, z-.023), (x-b*.44+a*.67, y+a*.44+b*.67, z-.005)]
                m.put("#87A349", gw.mesh(points, [(0, 1, 2), (0, 2, 3)]))


def postbox(m):
    m.solid("post", (0, 0, .687), (.375, .578, 1.374))
    m.box(CREAM, (0, 0, .515), (.135, .135, 1.03))
    m.box(OAK, (0, .023, 1.032), (.413, .643, .055))
    m.box(PETROL, (0, 0, 1.141), (.365, .556, .182))
    m.disc(PETROL, (0, 0, 1.229), .183, .559, "+y", 20)
    m.box(OXIDE, (.207, -.102, 1.367), (.027, .04, .348))
    m.box(OXIDE, (.207, -.051, 1.498), (.033, .129, .093))
    if m.near:
        m.disc(ZINC, (0, -.289, 1.229), .16, .026, "+y", 20)
        m.box(ZINC, (0, -.29, 1.156), (.32, .026, .174))
        m.box(TAR, (0, -.313, 1.27), (.21, .026, .025))
        m.disc(BRASS, (.211, -.102, 1.22), .04, .067, "+x", 10)
    if m.fine:
        m.box(IRON, (0, -.188, .89), (.309, .037, .142), .012)
        for x in (-.093, .093):
            m.rail(OAK, [(x*.5, -.029, .636), (x, -.216, 1.031)], .029, sides=6)

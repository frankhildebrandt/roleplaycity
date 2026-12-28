"""Shade in the paving and a boatyard's timber rack."""

from math import cos, sin, tau
from random import Random

from surfaces import (BEAM, BRASS, CREAM, DECK, HEMP, IRON, MOSS, OAK, OXIDE, PETROL, SAND, STEEL)


def tree(m):
    """The trunk forks below the crown. Grow the heaviest branches away from the prevailing wind."""
    m.solid("plinth", (0, 0, .233), (1.412, 1.412, .466))
    m.solid("trunk", (.082, 0, 1.41), (.348, .372, 1.892))
    m.disc(OXIDE, (0, 0, .198), .756, .396, sides=28)
    m.disc(SAND, (0, 0, .417), .819, .109, sides=28)
    m.disc(BEAM, (0, 0, .473), .675, .031, sides=28)
    m.rail(BEAM, [(0, 0, .475), (-.069, .042, .912), (.108, -.024, 1.793),
                  (.036, -.082, 2.337)], .127)
    rng, leaves = Random(107), Random(965)
    for i in range(7):
        a = i*tau/7
        u, v = cos(a), sin(a)
        h = rng.uniform(2.799, 3.343)
        x, y = u*(.913+.009*i)+.187, v*.817
        colour = ("#485A34", "#486639", "#5C773F", "#6F893E")[i % 4]
        if m.near:
            m.rail(OAK, [(.075, .027, 1.91), (u*.46+.126, v*.32, h-.58), (x, y, h)], .068, sides=6)
        m.oval(colour, (x, y, h), (.817, .74, .763), sides=9)
        if m.fine:
            m.rail(OAK, [(0, 0, .719), (.278*u, .278*v, .529), (.597*u, .536*v, .467)], .048)
            for k in (-1, 0, 1):
                m.oval(("#7F9540", "#64743C", "#789048")[k], (x+.382*u+k*.341*v,
                       y+.347*v-k*.34*u, h+leaves.uniform(-.234, .53)), (.525, .464, .494), sides=6)
            for k in range(4):
                t = a+.221*k
                m.oval(MOSS, (.563*cos(t), .562*sin(t), .518), (.154, .145, .109), sides=6)
    m.oval("#68813C", (.162, 0, 3.634), (1.266, 1.083, .929), sides=10)


def rack(m):
    """An old sail loft's pile of oars, line and boards against the alley wall."""
    m.solid("timber", (0, 0, .468), (2.477, .527, .936))
    for x in (-.88, .88):
        m.box(IRON, (x, .164, .528), (.081, .085, 1.056))
        for h in (.113, .651):
            m.box(STEEL, (x, -.043, h), (.083, .518, .078))
    for i in range(4):
        m.box((DECK, OAK, BEAM, HEMP)[i], ((i-2)*.036, -.072, .192+.101*i),
              (2.326+.074*(i % 2), .343, .08), turn=(0, 0, (-1)**i))
    for i, colour in enumerate((PETROL, OXIDE)):
        y = -.223+.193*i
        m.disc(OAK, (-.193, y, .746), .045, 2.164, "+x", 10)
        m.box(colour, (.97, y, .742), (.658, .134, .071), .028)
        if m.near:
            m.box(CREAM, (.832, y, .741), (.07, .14, .077))
            m.disc(HEMP, (-1.19, y, .746), .053, .187, "+x", 10)
    if m.near:
        count = 72 if m.fine else 36
        m.rail(HEMP, [(-.413+.247*cos(j*tau/18), -.091+.247*sin(j*tau/18),
                       .815+.0033*j) for j in range(count+1)], .028, sides=6)
    if m.fine:
        for x in (-.88, .88):
            m.disc(BRASS, (x, .12, .978), .022, .025, "+y", 8)

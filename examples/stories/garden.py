"""Shared raised beds, climbing peas, squash and a wind wheel made from old rims."""

from functools import partial
from math import cos, degrees, sin, tau

import greenware as gw
from greenware.geom import profile_circle

from examples.stories.paint import (
    BONE, CEDAR, CREAM, FERN, GOLD, GRAIN, HONEY, LIME, ORANGE, POST, RUST, SEA, STEEL, notice, plaque,
)


def planter(m, label):
    m.box("#543A2B", (0, 0, .272), (3.741, 1.382, .544))
    m.solid("beet", (0, 0, .337), (3.89, 1.605, .674))
    for s in (-1, 1):
        m.box(GRAIN, (0, s*.724, .344), (3.78, .108, .638))
        m.box(POST, (s*1.871, 0, .335), (.124, 1.555, .661))
        m.box(HONEY, (0, s*.724, .667), (3.925, .171, .063), .012, 1)
        for h in (.198, .414):
            m.box(CEDAR, (0, s*.78, h), (3.741, .025, .02), last=0)
        for x in (-1.837, 0, 1.837):
            m.box(POST, (x, s*.75, .333), (.131, .175, .666), last=1)
    plaque(m, (0, -.877, .346), 1.13, label, base=SEA)


def leaf(m, x, y, z, direction, color, size=1, last=1):
    """Fold two-sided leaves along their midrib without using transparent textures."""
    arc = [(0, 0, 0), (.17, -.113, .1), (.382, 0, .14), (.17, .113, .1), (.16, 0, .133)]
    points = [(a*size, b*size, c*size) for a, b, c in arc]
    triangles = [(4, i, (i+1) % 4) for i in range(4)]
    m.put(color, gw.mesh(points, triangles, two_sided=True, at=(x, y, z),
                         turn=(0, 0, direction)), last)


def squash(m):
    planter(m, "KÜRBIS")
    for j in range(7):
        x, y = (j-3)*.466, .28 if j % 2 == 0 else -.28
        for k in range(5):
            leaf(m, x, y, .615, k*72+j*27, (FERN, LIME, SEA)[(j+k) % 3], 1.23)
        m.oval(ORANGE if j % 2 else GOLD, (x, y, .77), (.229, .225, .211), sides=9)
        m.disk(CEDAR, (x, y, .977), .028, .129, sides=7, last=1)
        for k in range(4):
            a = k*tau/4+.48*j
            m.oval("#F19428", (x+.136*cos(a), y+.136*sin(a), .766), (.113, .115, .184), 0, sides=6)
    m.box(FERN, (0, 0, .618), (3.597, 1.251, .166), first=2)


def peas(m):
    planter(m, "ERBSEN")
    for x in (-1.702, 0, 1.702):
        m.disk(POST, (x, .354, 1.17), .048, 1.819, sides=9)
    for i in range(4):
        m.box(HONEY, (0, .357, .94+i*.348), (3.65, .041, .063))
    for i in range(10):
        x = (i-4.5)*.352
        h = 1.5+.43*sin(i*1.5)
        m.tube(FERN, [(x, -.208, .55), (x+.11, .26, 1.11), (x, .289, h+.085)], .037, 1, sides=6)
        for j in range(6):
            t = j/5
            z, y = .604+(h-.58)*t, -.23+min(.52, 1.14*t)
            leaf(m, x, y, z, -32-j*128, FERN if j % 2 == 0 else LIME, .78+.21*t)
            if j % 2:
                m.oval(CREAM, (x+.079, y-.087, z+.04), (.063, .056, .064), 0, sides=6)
    for i in range(6):
        m.box(LIME if i % 2 else FERN, (i*.587-1.467, .24, 1.156), (.54, .225, .95+.26*sin(i)), first=2)
    m.solid("spalier", (0, .35, 1.326), (3.55, .136, 1.526))


def compost(m):
    """Reclaimed slats around a pile of fallen leaves beside the planting bench."""
    m.box("#513D2E", (0, 0, .375), (1.11, .877, .75))
    for s in (-1, 1):
        for t in (-1, 1):
            m.box(POST, (s*.553, t*.434, .502), (.092, .092, 1.004))
        for i in range(6):
            h = .084+i*.159
            m.box(GRAIN, (0, s*.462, h), (1.21, .051, .133), last=1)
            m.box(GRAIN, (s*.585, 0, h), (.052, .914, .133), last=1)
        m.box(CEDAR, (0, s*.46, .456), (1.19, .053, .912), first=2)
    for j in range(15):
        x, y = (j % 5-2)*.178, (j//5-1)*.243
        leaf(m, x, y, .748, 137*j, (FERN, LIME, CEDAR, ORANGE)[j % 4], .58, 0)
    plaque(m, (0, -.505, .534), .886, "KOMPOST", base=FERN)
    m.solid("kiste", (0, 0, .49), (1.22, .98, .98))


def wheel(m):
    """A sun-shaped landmark above the community table."""
    m.box(POST, (0, .17, 2.463), (.236, .23, 4.926))
    m.box(SEA, (0, .17, .252), (.286, .282, .504))
    m.solid("mast", (0, .17, 2.44), (.286, .282, 4.88))
    m.solid("rad", (0, -.1, 4.66), (3.19, .23, 3.19))
    m.disk(GOLD, (0, 0, 4.66), .519, .298, "y", 32)
    m.disk(RUST, (0, -.166, 4.66), .41, .042, "y", 28)
    m.disk("#7D4D27", (0, -.195, 4.66), .284, .056, "y", 24, 1)
    for i in range(16):
        a = i*tau/16
        x, z = cos(a), sin(a)
        blade = [(.43, -.046), (1.22, -.207), (1.716, 0), (1.39, .186), (.46, .06)]
        m.put((GOLD, CREAM, ORANGE, HONEY)[i % 4], gw.loft([blade], .067, axis="-y",
              at=(0, -.014, 4.66), turn=(0, -degrees(a), 0)))
        m.tube(STEEL, [(x*.27, .046, 4.66+z*.27), (x*1.3, .046, 4.66+z*1.3)], .024, 1, sides=6)
        m.disk(BONE, (x*.35, -.207, 4.66+z*.35), .021, .049, "y", 8, 0)
    for r in (.887, 1.309):
        points = [(r*cos(i*tau/36), .058, 4.66+r*sin(i*tau/36)) for i in range(36)]
        m.put(STEEL, gw.sweep(profile_circle(.029, sides=6), points, closed=True), last=1)


assets = {
    "story_kuerbis": squash,
    "story_erbsen": peas,
    "story_kompost": compost,
    "story_sonnenrad": wheel,
    "story_wurzelwerk": partial(notice, title="Wurzelwerk", subline="TEILEN   /   PFLANZEN   /   ERNTEN",
                                base="#365838", trim="#E6CC7D", style="italic"),
}

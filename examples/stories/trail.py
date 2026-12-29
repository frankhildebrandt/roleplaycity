"""Small facilities used along the trail and by the lake."""

from math import cos

import greenware as gw

from examples.stories.paint import (
    BONE, CEDAR, GOLD, GRAIN, HONEY, INK, OAK, ORANGE, POST, RUST, SAND, SEA, STEEL, ZINC, plaque,
)


def waymark(m):
    m.box(POST, (0, 0, .979), (.155, .159, 2.269))
    m.box(SEA, (0, 0, 1.983), (.169, .171, .328))
    m.box(ORANGE, (0, 0, 2.066), (.195, .191, .128), .016)
    for h in (.771, .851, .931):
        m.box(BONE if h == .851 else ORANGE, (0, 0, h), (.167, .162, .078), last=1)
    for i, (x, y) in enumerate(((0, 0), (.23, .017), (-.18, -.19), (-.098, .16))):
        m.oval((STEEL, "#988475", ZINC, INK)[i], (x, y, .069),
               (.223, .199, .254 if i == 0 else .164), 1 if i else 2, sides=8)
    plaque(m, (0, -.121, 1.414), 1.004, "Himmelsbogen", base=SEA, both=True)
    m.put(ORANGE, gw.loft([[(-.231, 1.618), (.24, 1.618), (.093, 1.829), (.034, 1.757), (-.079, 1.922)]],
                          .217, axis="-y", at=(0, .092, 0)), 1)
    m.solid("pfad", (0, 0, 1.026), (.307, .322, 2.052))


def register(m):
    for s in (-1, 1):
        m.box(SEA, (s*.552, 0, .537), (.1, .143, 1.074))
        m.box(STEEL, (s*.552, 0, .063), (.226, .516, .126))
        m.box(SEA, (s*.552, .287, 1.265), (.11, .143, .488))
        m.box(ZINC, (s*.557, .313, 1.532), (.139, .219, .052), last=1)
        for t in (-1, 1):
            m.disk(GOLD, (s*.552, t*.181, .128), .037, .025, sides=8, last=0)
    m.box(GRAIN, (0, 0, 1.031), (1.491, .726, .109), .033)
    m.box(INK, (0, 0, .393), (1.127, .086, .106), last=1)
    plaque(m, (0, .228, 1.336), 1.263, "GIPFELBUCH", base=RUST)
    m.solid("pult", (0, 0, .543), (1.448, .708, 1.086))


def firewood(m):
    """Split wood under a shallow rain cover, with the growth rings on the open side."""
    for x in (-1.09, 1.09):
        m.box(POST, (x, 0, .767), (.114, .895, 1.53))
        m.box(SEA, (x, 0, .127), (.129, 1.04, .254))
    m.box(GRAIN, (0, 0, .139), (2.193, .921, .133))
    m.box(RUST, (0, 0, 1.531), (2.48, 1.152, .113), turn=(7, 0, 0))
    m.box(OAK, (0, 0, .764), (2.066, .842, 1.135), first=2)
    for j in range(5):
        for i in range(8-j % 2):
            x = (i-3.5)*.251+(j % 2)*.125
            z, y = .326+j*.218, .076*cos(3*i+4*j)
            m.disk((CEDAR, OAK, "#875434")[i % 3], (x, y, z), .124, .824, "y", 12, 1)
            m.disk((HONEY, SAND)[(i+j) % 2], (x, y-.411, z), .106, .012, "y", 12, 1)
            m.disk(OAK, (x, y-.419, z), .042, .006, "y", 9, 0)
    m.solid("holz", (0, 0, .764), (2.283, .944, 1.528))


def cooler(m):
    m.box(SEA, (0, 0, .221), (.684, .491, .442), .041)
    m.box(BONE, (0, 0, .464), (.706, .522, .097), .032)
    m.box(ORANGE, (0, -.261, .389), (.128, .043, .156), .013, 1)
    m.tube(STEEL, [(-.351, 0, .297), (-.351, .064, .777), (.351, .064, .777), (.351, 0, .297)], .021, 1, .078)
    m.box(INK, (0, .065, .777), (.259, .077, .073), .017, 0)
    for s in (-1, 1):
        m.disk(GOLD, (s*.345, 0, .289), .069, .059, "x", 12, 0)
    m.solid("box", (0, 0, .253), (.691, .502, .506))


assets = {
    "story_wegmarke": waymark, "story_gipfelbuch": register,
    "story_holzstapel": firewood, "story_kuehlbox": cooler,
}

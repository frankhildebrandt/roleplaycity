"""Deterministic scrap slopes. Each piece touches the particular facet it was scattered on."""

from functools import partial
from math import cos, sin, tau
from random import Random

import greenware as gw

from examples.stories.paint import BONE, CEDAR, GOLD, INK, OAK, ORANGE, RUST, SEA, STEEL, ZINC
from examples.stories.salvage import OXIDE, PAINT, STEEL_PLATE, shavings, tread

RUBBER, TAR, DUST = "#26282B", "#46433C", "#766652"


def tyre(m, x, y, z, turn):
    profile = [(.257, -.116), (.423, -.117), (.49, -.078), (.49, .09),
               (.409, .117), (.257, .116), (.257, -.116)]
    m.put(tread, gw.revolve(profile, sides=16, at=(x, y, z), turn=turn), last=0)
    simple = gw.revolve([(.49, -.117), (.49, .117)], sides=16, at=(x, y, z), turn=turn)
    m.put(RUBBER, simple, first=1, last=1)


def stack(x, y, count, sides, detailed):
    """Only the outside, bore and two exposed cheeks need faces in a stack."""
    points, uv, faces = [], [], []
    for j in range(count):
        radius = .482 + .008*cos(4*j)
        low, high = j*.234, (j+1)*.234
        profile = [(low, .407, .23), (low+.037, radius, .26), (high-.037, radius, .52), (high, .407, .56)]
        if not detailed:
            profile = [(low, .48, .24), (high, .48, .55)]
        if j == 0:
            profile.insert(0, (0, .257, 0))
        if j == count-1:
            profile.extend([(high, .257, .74), (0, .257, 1)])
        for k, (z, r, v) in enumerate(profile):
            for i in range(sides+1):
                a = tau*i/sides
                points.append((x+r*cos(a), y+r*sin(a), z))
                uv.append((i/sides, v))
                if i and k:
                    t = len(points)-1
                    faces.extend(((t-sides-2, t-sides-1, t), (t-sides-2, t, t-1)))
    return gw.mesh(points, faces, uv0=uv, crease_deg=48)


def tyres(m):
    for i, count in enumerate((5, 3, 6, 4)):
        x, y = ((i % 2)-.5)*1.019, (i//2-.5)*1.027
        m.put(tread, stack(x, y, count, 24, True), last=0)
        m.put(tread, stack(x, y, count, 12, False), first=1, last=1)
        m.put(RUBBER, gw.cylinder(.49, .234*count, at=(x, y, 0), sides=9), first=2)
    m.solid("reifen", (0, 0, .619), (1.97, 1.99, 1.238))


def sack(m, x, y, z, finish, last):
    m.put(finish, gw.revolve([(.036, -.37), (.364, -.291), (.412, .082), (.293, .304),
                             (.071, .454), (.109, .612), (.006, .549)],
                            axis="+z", sides=7, at=(x, y, z)), last)
    m.disk(GOLD, (x, y, z+.459), .089, .041, sides=7, last=0)


def rubbish(m):
    for i, (x, y) in enumerate(((-.69, .35), (.04, .42), (.7, .27), (-.338, -.285), (.48, -.475))):
        sack(m, x, y, .367, (INK, TAR, RUBBER, "#435956", SEA)[i], 1)
    m.box(TAR, (0, 0, .377), (1.948, 1.276, .744), .108, first=2)
    m.solid("saecke", (0, 0, .423), (2.063, 1.426, .846))


def facets(rng, height):
    """The three crossing solids approximate the clipped corners of the apron."""
    border = [(-8.1,-3.65), (-6.6,-6.11), (-3.81,-7.16), (0,-7.18), (4.11,-7.09), (6.59,-5.97),
              (8.05,-3.8), (8.14,.12), (7.94,3.8), (6.5,5.98), (4.03,7.19), (-.11,7.19),
              (-4,7.09), (-6.42,6.09), (-8.07,3.68), (-8.15,0)]
    previous = [(x, y, -.12) for x, y in border]
    drift = rng.uniform(-1.03, 1.18)
    for radius, level in ((.837, .324), (.556, .669), (.298, .827)):
        ring = [(radius*x+rng.uniform(-.524,.488)+drift*level, radius*y+rng.uniform(-.51,.49),
                 height*(level+rng.uniform(-.099,.116))) for x, y in border]
        for i in range(len(ring)):
            yield previous[i-1], previous[i], ring[i]
            yield previous[i-1], ring[i], ring[i-1]
        previous = ring
    for i in range(len(previous)):
        yield previous[i-1], previous[i], (drift-.62, .83, height)


def mound(m, seed, height, metal):
    rng = Random(seed)
    ground = (TAR, DUST, "#584E45", "#625954", "#595048", "#504740")
    junk = (CEDAR, OAK, "#50575C", ZINC, STEEL, RUST, TAR, INK, ORANGE, SEA, BONE, "#755242")
    if metal:
        worn = {STEEL: STEEL_PLATE, RUST: OXIDE, ORANGE: PAINT}
        junk = tuple(worn.get(colour, colour) for colour in junk)
    for i, triangle in enumerate(facets(rng, height)):
        base = rng.choice(ground)
        if metal:
            uv = [(0, 0), (1, 0), (1, 1)] if i%2 == 0 else [(0, 0), (1, 1), (0, 1)]
            m.put(shavings, gw.mesh(triangle, [(0, 1, 2)], uv0=uv), last=1)
        m.put(base, gw.mesh(triangle, [(0, 1, 2)]), first=2 if metal else 0)
        for j in range(3):
            u, v = rng.uniform(.12,.75), rng.uniform(.04,.19)
            x, y, z = [a*u + b*v + c*(1-u-v) for a,b,c in zip(*triangle)]
            spin = (rng.randrange(-32,33), rng.randrange(-51,50), rng.randrange(-180,180))
            last = 0 if j else (2 if i % 2 == 0 else 1)
            if j == 0 and i % 6 == 3 and metal:
                tyre(m, x, y, z, spin)
            elif j == 0 and i % 4 == 2 and not metal:
                sack(m, x, y, z+.117, rng.choice((INK, RUBBER, SEA, TAR)), 1)
            else:
                size = rng.uniform(.697, 2.43)/(1+.42*j)
                d = rng.uniform(.324, .84)
                paint, thick = rng.choice(junk), rng.uniform(.121, .74)
                if metal and j == 2 and i%3 == 0:
                    m.put(OXIDE, gw.cylinder(d*.37, size, axis="+x", sides=10,
                                             at=(x, y, z), turn=spin), last=0)
                else:
                    m.box(paint, (x, y, z), (size, d, thick), turn=spin, last=last)
                if i % 7 == 1 and j == 0:
                    m.box(STEEL, (x, y, z), (size*.74, d*1.12, .944), turn=spin, last=0)
    m.solid("fuss", (0, 0, 1.152), (16.15, 7.72, 2.305))
    m.solid("rand", (0, 0, 1.635), (13.143, 12.037, 3.27))
    m.solid("kern", (0, 0, 1.186), (8.283, 14.233, 2.372))
    m.solid("berg", (0, 0, height*.46), (8.347, 7.648, height*.92))


def appliances(m):
    """A tipped fridge door, discarded washers and the remains of a two-speaker cabinet."""
    for x, angle in ((-.557, 0), (.375, -4)):
        m.box("#C1BCA9", (x, 0, .543), (.843, .761, 1.086), .031, turn=(0, 0, angle))
        m.box(ZINC, (x, -.014, .928), (.86, .818, .168), last=1)
        m.disk(STEEL, (x, -.395, .474), .356, .16, "y", 24)
        m.disk(RUBBER, (x, -.486, .474), .271, .056, "y", 20, 1)
        m.disk(INK, (x, -.526, .474), .226, .048, "y", 16, 1)
        m.disk(BONE, (x+.267, -.456, .933), .061, .082, "y", 12, 0)
        m.box(RUST, (x-.148, -.427, .931), (.31, .035, .064), last=0)
    m.box(BONE, (-1.516, 0, .977), (.846, .874, 1.954), .031)
    m.box("#ACA891", (-1.512, -.438, .808), (.777, .088, 1.455), .023)
    m.box(RUBBER, (-1.806, -.514, 1.171), (.06, .089, .439), last=1)
    m.box(RUST, (-1.577, -.46, 1.608), (.202, .088, .067), last=0)
    m.box(CEDAR, (1.327, 0, .769), (.849, .701, 1.538), .019)
    for z in (.417, 1.083):
        m.disk(RUBBER, (1.329, -.364, z), .315, .093, "y", 24)
        m.disk(TAR, (1.329, -.413, z), .245, .037, "y", 16, 1)
        m.disk(INK, (1.329, -.444, z), .101, .049, "y", 12, 0)
    m.solid("sperrmuell", (-.083, -.018, .713), (3.667, .915, 1.426))


assets = {
    "story_reifen": tyres, "story_restmuell": rubbish, "story_sperrmuell": appliances,
    "story_bergeisen": partial(mound, seed=39, height=8.92, metal=True),
    "story_bergmuell": partial(mound, seed=97, height=6.88, metal=False),
}

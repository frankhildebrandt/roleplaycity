"""Parked step-through bicycle, with a North Sea fishing crate on the rear rack."""

from math import cos, pi, sin, tau

import greenware as gw

from surfaces import BRASS, CREAM, DECK, HEMP, IRON, LENS, OAK, OXIDE, SEA, STEEL, TAR, ZINC


def wheel(m, x):
    profile = [(.296, -.025), (.334, -.025), (.352, 0), (.334, .025), (.296, .025), (.296, -.025)]
    m.put(TAR, gw.revolve(profile, sides=m.sides(32), axis="+y", at=(x, 0, .352)))
    m.disc(IRON, (x, 0, .352), .044, .108, "+y", 12)
    if m.fine:
        rim = [(.28, -.013), (.302, -.013), (.302, .013), (.28, .013), (.28, -.013)]
        m.put(ZINC, gw.revolve(rim, sides=m.sides(32), axis="+y", at=(x, 0, .352)))
        count = 10
        for i in range(count):
            a = pi*i/count
            m.rail(STEEL, [(x+.293*s*cos(a), .008*s, .352+.293*s*sin(a)) for s in (-1, 1)],
                   .004, sides=5)
        guard = [(x+.385*cos(tau*i/28), 0, .352+.385*sin(tau*i/28)) for i in range(2, 14)]
        m.rail(SEA, guard, .023, sides=6)


def bicycle(m):
    m.solid("frame", (0, 0, .53), (1.696, .364, 1.06))
    wheel(m, -.545)
    wheel(m, .545)
    crank = (-.115, 0, .301)
    m.rail(SEA, [(-.545, 0, .352), crank, (-.262, 0, .9)], .03)
    m.rail(SEA, [(-.545, 0, .352), (-.235, 0, .804)], .018)
    m.rail(SEA, [crank, (.304, 0, .642), (.427, 0, .888)], .036, .107)
    m.rail(SEA, [(-.202, 0, .589), (.125, 0, .527), (.378, 0, .767)], .019, .123)
    for side in (-1, 1):
        m.rail(SEA, [(.545, side*.058, .352), (.384, side*.053, .738), (.427, 0, .89)],
               .019, .045)
    m.rail(ZINC, [(.423, 0, .854), (.379, 0, 1.077)], .022)
    m.rail(ZINC, [(.239, -.302, 1.128), (.384, -.172, 1.091),
                  (.384, .172, 1.091), (.239, .302, 1.128)], .017, .058)
    m.oval(OAK, (-.244, 0, .935), (.152, .113, .056))
    m.box(HEMP, (-.621, 0, .796), (.476, .346, .045))
    m.box(DECK, (-.622, 0, .931), (.421, .331, .233))
    m.disc(IRON, (-.115, -.048, .301), .103, .057, "+y", 18)
    if m.near:
        for sign in (-1, 1):
            m.rail(IRON, [(-.545, sign*.067, .352), (-.76, sign*.139, .776)], .012)
    if m.fine:
        for sign in (-1, 1):
            m.rail(OAK, [(.331, .22*sign, 1.109), (.236, .308*sign, 1.13)], .023)
            m.rail(ZINC, [(-.115, sign*.057, .301), (-.115+sign*.123, sign*.113, .301-sign*.093)], .013)
            m.box(TAR, (-.115+sign*.123, sign*.138, .301-sign*.093), (.089, .097, .034))
        m.box(OXIDE, (-.851, 0, .756), (.029, .104, .04))
        m.disc(LENS, (.487, 0, .864), .056, .064, "+x", 12)
        m.rail(IRON, [(-.325, 0, .365), (-.411, -.215, .015)], .011)
        m.oval(BRASS, (.338, -.172, 1.133), (.036, .036, .024))
        m.rail(TAR, [(.327, .221, 1.109), (.603, .132, .944), (.587, .085, .805), (.406, .04, .724)],
               .007, .063, 5)
        for z in (.86, .935, 1.01):
            m.box(OAK, (-.622, 0, z), (.432, .352, .02))
        for x in (-.794, -.454):
            m.box(CREAM, (x, -.181, .942), (.048, .022, .219))

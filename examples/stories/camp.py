"""Canvas ridge tents, a suspended kettle and split logs for the Glutbucht fire circle."""

from functools import partial
from math import atan, cos, degrees, sin, tau

import greenware as gw
from greenware.geom import profile_circle

from examples.glow import lamp
from examples.stories.paint import (
    BONE, CEDAR, CREAM, GOLD, GRAIN, HONEY, INK, OAK, ORANGE, POST, RUST, SAND, SEA, STEEL, ZINC, notice, plaque,
)


def tent(m, canvas, trim):
    """The central aisle and both flaps clear a standing camper and their head."""
    m.box("#484837", (0, 0, .009), (4.32, 4.54, .018))
    m.box(POST, (0, 0, 3.19), (.095, 5.34, .095), .016)
    m.put(canvas, gw.loft([[(-2.16, 0), (2.16, 0), (2.16, .97), (0, 3.21), (-2.16, .97)]],
                          .048, axis="-y", at=(0, 2.26, 0)))
    m.solid("wand", (0, 2.23, 1.24), (4.33, .09, 2.48))
    pitch = degrees(atan(1.05))
    for s in (-1, 1):
        m.box(canvas, (s*2.15, 0, .52), (.065, 4.54, 1.04))
        m.box(trim, (s*2.155, 0, .186), (.084, 4.56, .26), last=1)
        m.box(canvas, (s*1.14, -.046, 2.071), (3.321, 4.9, .063), turn=(0, s*pitch, 0))
        m.box(trim, (s*2.271, -.046, .873), (.093, 4.92, .117), last=1)
        for i, y in enumerate((-2.34, -.44, 2.28)):
            m.box(CREAM, (s*1.14, y, 2.071), (3.34, .078, .079), turn=(0, s*pitch, 0), last=1)
            m.tube(SAND, [(s*2.26, y, .93), (s*2.86, y, .08)], .013, 1, sides=6)
            m.disk(ORANGE, (s*2.86, y, .101), .032, .202, sides=9, last=1)
            m.solid(f"leine{s}_{i}", (s*2.57, y, .4), (.57, .06, .8))
        m.tube(POST, [(s*1.04, -2.29, 0), (s*1.04, -2.29, 2.2), (0, -2.29, 3.21)], .046, 1)
        m.solid("seite"+str(s), (s*1.9, 0, 1.1), (.59, 4.61, 2.2))
        m.solid("klappe"+str(s), (s*1.58, -2.29, 1.08), (1.2, .14, 2.16))
        outline = [(1.04, 0), (2.16, 0), (2.16, 1), (1.04, 2.2)]
        if s < 0:
            outline = [(-x, z) for x, z in reversed(outline)]
        m.put(canvas, gw.loft([outline], .046, axis="-y", at=(0, -2.22, 0)))
        m.box(trim, (s*1.043, -2.326, 1.06), (.165, .16, 2.12), .049)
        for z in (.52, 1.54):
            m.box(CREAM, (s*1.043, -2.327, z), (.176, .177, .073), last=0)
        m.box(INK, (s*2.19, .64, .574), (.03, 1.2, .458), last=1)
        for z in (.39, .535, .68, .824):
            m.box(trim, (s*2.215, .64, z), (.033, 1.271, .05), last=0)
    m.tube(trim, [(0, -2.53, 3.234), (0, 2.45, 3.234)], .076)
    m.disk(CEDAR, (0, -2.365, 3.442), .023, .528, sides=8, last=1)
    m.put(ORANGE, gw.loft([[(0, 3.38), (.62, 3.537), (0, 3.675)]],
                         .021, axis="-y", at=(0, -2.35, 0)), last=1)


def roll(m):
    m.box(INK, (0, 0, .052), (.747, 2.08, .104), .047)
    m.box(SEA, (0, -.196, .151), (.746, 1.695, .119), .053)
    m.oval(CREAM, (0, .82, .152), (.329, .207, .093), 1)
    m.disk(GOLD, (0, -.817, .312), .147, .72, "x", 20, 1)
    for i in range(7):
        m.box("#498E89", (0, -.481+.177*i, .202), (.721, .045, .031), .012, 0)
    for s in (-1, 1):
        m.disk(RUST, (.216*s, -.817, .312), .153, .067, "x", 20, 0)
    m.solid("lager", (0, 0, .11), (.75, 2.08, .22))


def campfire(m):
    m.disk("#413732", (0, 0, .025), 1.021, .051, sides=32)
    for i in range(15):
        a = i*tau/15
        m.oval((STEEL, "#8A7968", ZINC)[i % 3], (cos(a), sin(a), .133),
               (.255, .266, .191+.021*(i % 3)), 1, (0, 0, degrees(a)), 8)
    for i in range(6):
        a = i*tau/6
        m.tube(CEDAR, [(cos(a)*.74, sin(a)*.74, .179), (cos(a)*.14, sin(a)*.14, .416)], .128, 1)
        m.disk(lamp("#FF6E13"), (cos(a)*.641, sin(a)*.641, .314), .058, .009, sides=8, last=0)
    for i in range(7):
        a, r = i*tau/7, .116 if i % 2 else .25
        x, y = cos(a)*r, sin(a)*r
        flame = gw.loft([profile_circle(.18, sides=6), profile_circle(.115, sides=6),
                         profile_circle(.011, sides=6)], path=[(x, y, .29), (x+.04, y, .473),
                                                                (x-.087, y, .753+.055*(i % 3))])
        m.put(lamp(("#FF551A", "#FFB120", "#F88420")[i % 3]), flame)
    for i in range(3):
        a = i*tau/3 + .3
        m.tube(INK, [(cos(a)*1.12, sin(a)*1.12, 0), (-.093*cos(a), -.093*sin(a), 2.034)], .042)
    m.disk(STEEL, (0, 0, 1.674), .021, .51, last=1)
    m.lathe(INK, (0, 0, .887), [(.04, 0), (.207, .037), (.282, .135), (.271, .31),
                              (.287, .32), (.282, .355), (.04, .39)], 20)
    m.tube(ZINC, [(-.28, 0, 1.135), (-.21, 0, 1.432), (.21, 0, 1.432), (.28, 0, 1.135)], .021, 1, .07)
    m.disk(ORANGE, (0, 0, 1.271), .077, .056, sides=14, last=0)
    m.solid("ring", (0, 0, .815), (2.06, 2.06, 1.63))


def log(m):
    for x in (-.726, .726):
        m.disk(POST, (x, 0, .142), .175, .284, sides=16)
    m.disk(CEDAR, (0, 0, .315), .179, 2.254, "x", 22)
    m.box(GRAIN, (0, 0, .453), (2.284, .387, .048), .019)
    for s in (-1, 1):
        for i, r in enumerate((.167, .126, .099, .071, .039)):
            m.disk((HONEY, OAK)[i % 2], (s*(1.129+.002*i), 0, .315), r, .004, "x", 16, 0 if i else 1)
        m.box(RUST, (.943*s, 0, .452), (.059, .391, .052), last=1)
    m.solid("stamm", (0, 0, .237), (2.28, .394, .474))


def pole(m):
    m.disk(POST, (0, 0, 1.63), .075, 3.26, sides=14)
    m.disk(SEA, (0, 0, .238), .109, .476, sides=12, last=1)
    m.disk(GOLD, (0, 0, 3.2), .096, .128, sides=12)
    m.oval(lamp("#FFCC71"), (0, 0, 3.329), (.104, .104, .125), 1)
    for z in (2.95, 3.035, 3.12):
        m.disk(CREAM, (0, 0, z), .088, .042, sides=14, last=0)
    m.solid("pfahl", (0, 0, 1.63), (.166, .166, 3.26))


def washhouse(m):
    """Three separate entrances. Sinks, WC, towel rail and shower are independent props."""
    m.box("#ABBEB8", (0, 1.572, .01), (6.6, 3.324, .02))
    for i, x in enumerate((-3.25, -1.08, 1.08, 3.25)):
        m.box(SEA, (x, 1.57, 1.25), (.104, 3.08, 2.5))
        m.box(POST, (x, 0, 1.42), (.156, .17, 2.84))
        m.solid(f"steg{i}", (x, 1.55, 1.34), (.157, 3.19, 2.68))
        for j in range(13):
            m.box(("#328889", SEA)[j % 2], (x, j*.244+.166, 1.24), (.123, .211, 2.46), last=0)
        m.box(HONEY, (x, 1.56, 2.5), (.147, 3.22, .096), last=1)
    m.box(SEA, (0, 3.17, 1.26), (6.61, .14, 2.52))
    m.solid("rueckwand", (0, 3.17, 1.26), (6.61, .14, 2.52))
    m.box(CEDAR, (0, 1.52, 2.873), (7.02, 4.061, .167), turn=(-5, 0, 0))
    m.solid("dach", (0, 1.52, 2.89), (7.02, 4.061, .24))
    for j in range(-10, 11):
        m.box("#6D4A3A", (j*.34, 1.52, 2.96), (.049, 4.069, .056), last=1, turn=(-5, 0, 0))
    m.box(GRAIN, (0, -.05, 2.623), (6.6, .133, .557))
    for i, label in enumerate(("WC", "WÄSCHE", "DUSCHE")):
        x = (i-1)*2.165
        plaque(m, (x, -.159, 2.615), 1.56, label, base=INK)
        m.box(STEEL, (x, .71, 2.775), (.452, .153, .199), last=1)
        m.box(lamp("#FFF0BF"), (x, .71, 2.661), (.76, .23, .077), .02, 1)
        for j in range(7):
            m.box(BONE, (x-.895+.294*j, 3.08, 1.198), (.277, .041, 2.36), last=1)
        if i != 1:
            edge = x-.494 if i == 0 else x+.494
            m.box(GRAIN, (edge, .237, 1.135), (.936, .102, 2.27))
            m.solid(f"schutz{i}", (edge, .237, 1.135), (.936, .102, 2.27))
            for j in range(8):
                m.box(HONEY, (edge, .174, .184+j*.269), (.884, .028, .207), last=0)


assets = {
    "story_zelt_sonne": partial(tent, canvas="#CF6C2E", trim=GOLD),
    "story_zelt_see": partial(tent, canvas=SEA, trim="#75B3A4"),
    "story_schlafsack": roll,
    "story_feuer": campfire,
    "story_stamm": log,
    "story_mast": pole,
    "story_waschhaus": washhouse,
    "story_glutbucht": partial(notice, title="Glutbucht", subline="ZELTPLATZ   /   SILBERSEE", base=RUST, style="bold"),
}

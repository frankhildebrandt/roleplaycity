"""Short beards that follow the skin."""

from .lines import CHEEK, JAW, LIP, NECK, NOSE
from .trim import both, sides


def fullbeard(g):
    g.coat(g.patch(CHEEK, JAW, NECK), 16)
    g.brush(NOSE, LIP)


def boxed(g):
    g.coat(g.patch(CHEEK, JAW, NECK), 11, pile=1.9, loose=.06, bottom=.08)
    g.brush(NOSE, LIP, pile=1.8)


def heavy(g):
    """Ten days without a razor: thin layers of cut hair over each other."""
    whiskers = [g.patch(CHEEK, JAW, NECK)] + [g.patch(*lines, rows=14, columns=24) for lines in sides(NOSE, LIP)]
    for lift, full, light in ((.5, .42, .58), (1., .3, 1.)):
        for sheet, ends in zip(whiskers, ((0., 0.), (0., .15), (0., .15))):
            g.stubble(sheet, top=.3, bottom=.3, ends=ends, full=full, lift=lift, light=light)


def sideburns(g):
    for lines in sides([(97, 21), (105, 21), (113, 25), (122, 30), (133, 31)], [(92, 3), (101, 3), (110, 5), (119, 7), (128, 8)],
                       [(90, -12), (97, -15), (105, -17), (113, -17), (120, -12)]):
        g.coat(g.patch(*lines, columns=26), 11, pile=1.8, tufts=56, hairs=40, columns=20, ends=(.12, .08))


def chops(g):
    for lines in sides([(49, 31), (62, 33), (82, 25), (102, 20), (119, 30), (133, 31)], [(45, 7), (57, 4), (76, -1), (94, -3), (110, 3), (128, 8)],
                       [(56, -15), (62, -25), (73, -31), (87, -32), (103, -27), (118, -13)]):
        g.coat(g.patch(*lines, columns=40), 19, pile=4., tufts=110, hairs=80, columns=30, loose=.2, ends=(.1, .03))


def joseph(g):
    """Whiskers and moustache in one sweep around a clean chin."""
    chops(g)
    g.brush([(-.5, 58), (13, 58), (27, 56), (41, 52), (54, 43)], [(1, 43), (17, 40), (33, 32), (48, 21), (61, 10)],
            length=17, pile=4., tufts=80, hairs=40)


def goatee(g):
    g.coat(g.patch(both([(0, 28.5), (7, 28), (14, 25), (20, 17), (24, 7)]), both([(0, 8), (6, 8), (12, 6), (17, 1), (20, -5)]),
                   both([(0, -18), (5, -18), (10, -17), (15, -14), (18, -11)]), columns=32),
           12, pile=2.6, tufts=70, hairs=50, columns=22, ends=(.08, .08))
    g.brush(NOSE, LIP)


def soul(g):
    g.coat(g.patch(both([(0, 29.5), (5, 29.5), (10, 27.5)]), both([(0, 14), (3, 15), (6, 18)]), rows=12, columns=14),
           8, pile=1.8, tufts=22, hairs=16, columns=11, ends=(.15, .15), top=.25)


def circle(g):
    """Moustache and chin beard close a ring around the mouth."""
    g.coat(g.patch(both([(0, 29), (13, 29), (25, 29), (33, 32), (38, 40), (45, 45)]), both([(0, 8), (10, 8), (20, 8), (29, 10), (38, 14), (48, 18)]),
                   both([(0, -18), (8, -18), (17, -17), (26, -13), (35, -6), (45, 3)]), columns=48),
           11, tufts=110, hairs=70, columns=34, ends=(.05, .05))
    g.brush(NOSE, LIP)


def anchor(g):
    soul(g)
    g.coat(g.patch(both([(0, 17), (5, 16), (12, 8), (22, 3), (36, 2), (50, 6), (62, 14)]), both([(0, -13), (7, -13), (15, -15), (26, -17), (39, -15), (52, -7), (62, 11)]),
                   columns=48), 9, pile=1.8, tufts=80, hairs=50, columns=34, ends=(.08, .08))
    g.brush([(5, 54), (13, 54), (22, 51), (31, 46), (38, 40)], [(5, 47), (14, 46.5), (25, 42), (34, 37), (41, 32)],
            length=8, pile=1.7, tufts=28, hairs=16)


def balbo(g):
    g.coat(g.patch(both([(0, 29), (8, 28.5), (14, 24), (21, 16), (31, 12), (43, 12), (56, 15)]), both([(0, 4), (7, 4), (14, 2), (22, 0), (32, -2), (44, -2), (56, 4)]),
                   both([(0, -27), (7, -27), (15, -26), (24, -24), (35, -20), (47, -14), (57, -5)]), columns=48),
           12, pile=2.4, tufts=110, hairs=70, columns=34, ends=(.06, .06))
    g.brush(NOSE, LIP)


def hollywood(g):
    """A beard along the lower jaw without sideburns."""
    g.coat(g.patch(both([(0, 29), (13, 29.5), (26, 29.5), (35, 32), (39, 39), (45, 43), (56, 28), (70, 7), (84, -9), (98, -21)]),
                   both([(0, 4), (10, 4), (20, 4), (28, 4), (34, 5), (40, 5), (50, -3), (63, -12), (78, -21), (94, -26)]),
                   both([(0, -42), (9, -42), (18, -41), (26, -40), (33, -39), (41, -38), (51, -36), (62, -34), (75, -32), (90, -30)])),
           13, tufts=150, hairs=110, ends=(.05, .05))
    g.brush(NOSE, LIP)


def strap(g):
    g.coat(g.patch(both([(0, 11), (12, 9), (25, 4), (39, 0), (55, -5), (73, -10), (91, -13), (104, -9), (114, 5), (124, 31)]),
                   both([(0, -7), (12, -9), (24, -15), (37, -20), (53, -26), (71, -32), (89, -35), (103, -30), (118, -10), (127, 13), (134, 32)]), columns=80),
           8, pile=1.8, tufts=130, hairs=70, columns=60, loose=.06, top=.15, bottom=.15)


STYLES = dict(fullbeard=fullbeard, boxed=boxed, heavy=heavy, sideburns=sideburns, chops=chops, joseph=joseph, goatee=goatee,
              soul=soul, circle=circle, anchor=anchor, balbo=balbo, hollywood=hollywood, strap=strap)

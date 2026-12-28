"""Moustaches: combed down over the lip or waxed into tips."""

from .lines import LIP, NOSE
from .trim import sides


def chevron(g):
    g.brush(NOSE, LIP)


def pencil(g):
    g.brush([(3, 50), (12, 50.5), (22, 47.5), (30, 43), (36, 38)], [(3, 46.5), (12, 47), (22, 43.5), (30, 39), (38, 34)],
            length=5, pile=1.4, tufts=18, hairs=10)


def walrus(g):
    g.brush([(-.5, 58), (12, 58), (24, 57), (36, 54), (46, 48)], [(1, 38), (16, 36), (30, 31), (42, 25), (52, 21)],
            length=17, pile=5.5, tufts=70, hairs=40)


def horseshoe(g):
    g.brush(NOSE, LIP, length=12)
    for lines in sides([(35, 45), (41, 47), (48, 43)], [(31, 16), (38, 16), (46, 15)], [(26, -12), (34, -14), (43, -14)]):
        g.coat(g.patch(*lines, rows=18, columns=14), 14, pile=2.6, tufts=44, hairs=26, columns=11, ends=(.15, .15), top=.12)


def handlebar(g):
    g.wing([(1, 52, 2.4), (13, 51, 3.2), (25, 47, 3.8), (36, 42, 4.6), (47, 41, 6.5), (55, 46, 9), (56, 54, 11), (50, 58, 12)],
           [5., 5.2, 4.6, 3.4, 2.3, 1.5, 1., .4], [3., 3.4, 3.4, 2.9, 2.1, 1.5, 1., .4])


def kaiser(g):
    g.wing([(1, 52, 2.4), (13, 51, 3.4), (25, 48, 4.2), (37, 45, 5.4), (48, 48, 7), (56, 54, 9), (61, 62, 11), (64, 70, 13)],
           [5.4, 5.8, 5.2, 4.6, 3.8, 2.9, 1.8, .4], [3.2, 3.8, 3.9, 3.6, 3., 2.2, 1.4, .4], locks=14, hairs=24)


def english(g):
    g.wing([(4, 50, 2.), (13, 49, 2.8), (24, 46, 3.4), (35, 42, 4.4), (47, 39, 6), (60, 38, 8.5), (73, 39, 11)],
           [3.6, 4., 3.6, 2.8, 2., 1.2, .4], [2.4, 2.8, 2.8, 2.4, 1.8, 1.2, .4])


def dali(g):
    g.wing([(4, 49, 1.6), (13, 48.5, 2.2), (23, 45, 2.6), (33, 41.5, 3.6), (44, 42, 6), (53, 50, 10), (58, 62, 14), (60, 76, 17)],
           [2.4, 2.6, 2.2, 1.7, 1.3, 1., .7, .3], [1.8, 2., 1.9, 1.6, 1.2, 1., .7, .3], locks=6, hairs=8)


STYLES = dict(chevron=chevron, pencil=pencil, walrus=walrus, horseshoe=horseshoe, handlebar=handlebar, kaiser=kaiser,
              english=english, dali=dali)

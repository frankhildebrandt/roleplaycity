"""Beards whose lengths leave the chin. Tips are millimetres to the right, down and back from the chin."""

from .lines import CHEEK, FLOW, JAW, NECK, NOSE
from .trim import both

# The long hair starts below the short hair of the cheeks and ends in front of the ear.
FRONT = (both([(0, 28), (12, 28), (22, 27), (30, 27), (37, 31), (46, 35), (57, 29), (70, 20), (82, 14), (93, 9), (103, 4)]),
         both([(0, 4), (8, 4), (15, 3), (22, 2), (29, 0), (37, -3), (47, -7), (59, -11), (72, -15), (85, -18), (97, -19)]))
# The throat closes the beard from below.
THROAT = (both([(0, -40), (10, -40), (20, -39), (31, -37), (44, -35), (60, -32), (78, -29), (96, -25)]),
          both([(0, -26), (10, -26), (20, -26), (30, -26), (42, -26), (57, -25), (74, -25), (92, -23)]))


def fall(g, front, back, tips, *, swell=9., belly=3., tip=16., ragged=.10, wave=0., locks=60, wisps=30, columns=44, chest=0., light=1.):
    """Hang hair from the front of the jaw and close it from below."""
    tips = both(tips)
    behind = g.hang(*back, tips * [.8, .78, 1] + [0, 0, 5], swell=1.5, belly=-2., rows=24, columns=32)
    g.cover(behind, 6, columns // 2, panels=max(2, columns // 10), tip=tip, ragged=ragged, light=.45 * light, chest=chest)
    ahead = g.hang(*front, tips, low=3.2, swell=swell, belly=belly, wave=wave)
    g.cover(ahead, 18 if wave else 14, columns, panels=max(2, columns // 5), tip=tip, ragged=ragged, light=light, root=.9, strength=.2,
            chest=chest, soft=8., stand=.6)
    options = dict(tip=tip, light=light, chest=chest, stand=.6)
    g.locks(ahead, locks, None if wave else 12, columns=2, size=(5., 11.), depth=0., lift=(.3, 1.4), start=(0, .5), drift=2.5 if wave else 1., curl=.2, **options)
    g.wisps(ahead, wisps, None if wave else 9, size=(2.5, 6.), lift=(.8, 4.), start=(0, .6), drift=4. if wave else 2., span=.6, **options)


def mane(g, tips, *, moustache=FLOW, thick=3.4, light=1., **options):
    """Grow a full beard over the whole jaw."""
    cheeks = g.patch(CHEEK, JAW, NECK)
    g.coat(cheeks, 15, tufts=0, hairs=0, light=light)
    fall(g, FRONT, THROAT, tips, light=light, **options)
    g.tufts(cheeks, 130, 15, 2., start=(0, .45), light=light)
    if moustache:
        g.brush(NOSE, moustache, length=14, pile=thick, light=light)


def garibaldi(g):
    mane(g, [(0, 50, -8), (14, 50, -7), (26, 48, -4), (37, 44, 0), (45, 38, 6), (51, 31, 13), (56, 22, 23), (59, 10, 36), (60, -2, 46), (60, -14, 56), (60, -28, 66)], swell=11)


def ducktail(g):
    mane(g, [(0, 62, -8), (5, 59, -7), (10, 53, -4), (15, 45, 0), (21, 37, 5), (28, 29, 11), (36, 20, 20), (44, 9, 32), (51, -3, 45), (55, -16, 56), (58, -29, 66)], swell=8, tip=20)


def verdi(g):
    """A short round beard below a waxed moustache."""
    mane(g, [(0, 30, -9), (13, 30, -8), (24, 28, -5), (34, 25, -1), (42, 20, 5), (48, 14, 12), (53, 7, 22), (56, -2, 34), (58, -11, 45), (59, -20, 55), (59, -30, 65)], swell=8, tip=12,
         moustache=None)
    g.wing([(1, 52, 3.2), (13, 51, 4.2), (25, 47, 5.2), (36, 42, 6.4), (48, 39, 8), (59, 42, 10), (66, 49, 12)],
           [5., 5.2, 4.6, 3.6, 2.6, 1.5, .4], [3., 3.4, 3.4, 3., 2.2, 1.4, .4])


def fork(g):
    """Two points with a gap below the chin."""
    mane(g, [(0, 26, 0), (5, 44, -2), (11, 66, -5), (17, 78, -5), (23, 74, -1), (29, 58, 6), (36, 38, 17), (44, 18, 30), (51, 1, 44), (55, -15, 56), (58, -29, 66)], swell=9, tip=20)


def flowing(g):
    mane(g, [(0, 118, 2), (8, 117, 3), (16, 114, 5), (24, 108, 8), (31, 99, 12), (37, 86, 17), (44, 64, 25), (50, 38, 35), (54, 12, 46), (56, -10, 57), (58, -28, 67)], swell=10, tip=34,
         ragged=.18, wave=1.5, locks=70, wisps=36, chest=.6)


def wizard(g):
    mane(g, [(0, 232, 8), (9, 229, 9), (18, 220, 12), (27, 205, 16), (35, 184, 21), (42, 154, 26), (48, 114, 32), (54, 68, 40), (57, 26, 50), (58, -6, 59), (59, -28, 67)], swell=12, belly=6, tip=60,
         ragged=.22, locks=70, wisps=36, wave=2., chest=.9, thick=5.)
    g.brush([(0, 55), (14, 55), (27, 52), (39, 46), (48, 37)], [(3, 40), (18, 34), (35, 20), (48, 0), (56, -18)], length=26, pile=6.5, tufts=70, hairs=36)


def norse(g):
    """Gather the beard below the chin into one thick plait."""
    mane(g, [(0, 48, -9), (4, 47, -9), (8, 44, -7), (13, 38, -3), (20, 31, 3), (28, 23, 11), (36, 14, 21), (44, 4, 33), (51, -7, 45), (55, -17, 56), (58, -29, 66)], swell=9, tip=12, ragged=.05,
         locks=70)
    g.braid([(0, 30, -5), (0, 48, -8), (0, 80, -8), (0, 112, -4), (0, 138, 2)], 19., chest=.6)


CHIN = (both([(0, 20), (6, 20), (12, 17), (18, 10), (23, 1)]), both([(0, 4), (5, 4), (10, 2), (15, -2), (19, -8)]))
BELOW = (both([(0, -24), (6, -24), (12, -22), (18, -17)]), both([(0, -14), (5, -14), (10, -13), (15, -12)]))


def tassel(g, tips, *, base=True, **options):
    """Let only the hair of the chin grow."""
    if base:
        g.coat(g.patch(both([(0, 28.5), (7, 28), (14, 25), (20, 17), (25, 6)]), both([(0, 8), (6, 8), (12, 6), (17, 1), (21, -6)]),
                       both([(0, -26), (6, -26), (12, -24), (17, -20), (21, -15)]), columns=32), 12, tufts=50, hairs=36, columns=20, ends=(.08, .08))
    fall(g, CHIN, BELOW, tips, **dict(swell=6, belly=1, tip=16, locks=20, wisps=14, columns=18) | options)


def billy(g):
    tassel(g, [(0, 48, 2), (3, 47, 3), (6, 43, 5), (9, 36, 8), (12, 24, 13)], ragged=.16)


def vandyke(g):
    tassel(g, [(0, 34, -7), (2, 32, -6), (5, 27, -3), (9, 19, 2), (13, 9, 9)])
    g.wing([(4, 51, 2.4), (13, 50, 3.2), (25, 46.5, 3.8), (36, 42, 4.6), (47, 40, 6.4), (57, 43, 8.8), (64, 50, 11)],
           [4.4, 4.8, 4.2, 3.2, 2.2, 1.3, .4], [2.6, 3.2, 3.2, 2.7, 2., 1.2, .4])


STYLES = dict(garibaldi=garibaldi, ducktail=ducktail, verdi=verdi, fork=fork, norse=norse, flowing=flowing, wizard=wizard, billy=billy, vandyke=vandyke)

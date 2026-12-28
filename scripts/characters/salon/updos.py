"""Ponytails, knots and rolls on combed sections."""

import numpy as np

from groom import unit
from .comb import cap, comb, crown, sides
from .geometry import PI, ramp, slerp, strands, vector
from .loose import loose
from .mesh import Sheet
from .sections import Border, base, gather, pair, section, sleek
from .tails import beads, bun, tail, tie

MIRROR = (np.array([-1., 1., 1.]), np.array([1., 1., 1.]))


def temples(g, length=112.):
    """Let a soft strand escape in front of each ear. It starts below the combed hair and hangs beside the cheek."""
    for flip in MIRROR:
        start = np.linspace(.165, .215, 7)
        root = g.skull.surface(unit(g.skull.hairline(start) + [0, .16, .10]), .4)
        t = np.linspace(0, 1, 5)[:, None, None]
        fall = vector(np.linspace(71, 80, 7), root[:, 1] - length, np.linspace(-62, -50, 7))
        knots = root + (fall - root) * t ** [[[.55, 1., .8]]] + [3, 0, -3] * np.sin(PI * t)
        sheet = Sheet(strands(knots, 20) * flip)
        g.locks(sheet, 5, 12, columns=4, size=(9., 13.), depth=1.6, lift=(.2, 1.2), tip=36., drift=2.5, start=(0, .02),
                reach=(.74, 1.))


def highpony(g):
    pole = np.array([0, .84, .54])
    gather(g, pole, lift=(1.4, 7.))
    base = g.skull.surface(unit(pole), 6.)
    path, _ = tail(g, [base, [0, 112, 88], [0, 104, 132], [0, 30, 164], [0, -90, 172], [6, -236, 180]], 31., tip=80)
    tie(g, base + unit(pole) * 5, path[3] - path[0], 14.)
    temples(g)


def ponytail(g):
    """Tie the hair at the back of the head, level with the brows."""
    pole = unit(np.array([0, .26, .97]))
    gather(g, pole)
    base = g.skull.surface(pole, 4.)
    path, _ = tail(g, [base, [0, 22, 122], [0, -14, 138], [0, -86, 146], [0, -180, 160], [0, -276, 170]], 27., tip=70, locks=20)
    tie(g, path[2], path[4] - path[0], 12.)


def lowpony(g):
    pole = np.array([0, -.36, .93])
    gather(g, pole, via=[0, .34, .94])
    base = g.skull.surface(unit(pole), 4.)
    path, _ = tail(g, [base, [0, -52, 121], [0, -110, 128], [0, -180, 142], [0, -260, 166], [0, -338, 172]], 25., tip=70)
    tie(g, path[2], path[4] - path[0], 12.)


def bubble(g):
    pole = unit(np.array([0, .42, .91]))
    gather(g, pole)
    base = g.skull.surface(pole, 4.)
    knots = np.array([base, [0, 50, 130], [0, 8, 152], [0, -90, 162], [0, -190, 170], [0, -270, 172]])
    path = strands(knots, 60)
    tie(g, path[1], path[2] - path[0], 11.)
    beads(g, path[:50], 31., 5)
    tail(g, [path[49], path[52], path[55], path[59], path[59] - [0, 34, 2]], 15., tip=46, locks=8)


def ponies(g):
    for side, pole in pair(g, [.80, .30, .52], via=[.70, .52, .49]):
        base = g.skull.surface(pole, 6.)
        knots = [[108, 40, 60], [124, -8, 46], [121, -86, 6], [104, -166, -62], [94, -262, -124]]
        path, _ = tail(g, np.vstack((base, np.multiply(knots, [side, 1, 1]))), 23., tip=60, chest=1., locks=11)
        tie(g, path[1], path[3] - path[0], 11.)


def highbun(g):
    pole = unit(np.array([0, .92, .38]))
    gather(g, pole, lift=(1.4, 8.))
    base = g.skull.surface(pole, 3.)
    bun(g, base, pole + [0, .1, .1], 43., 46.)


def chignon(g):
    pole = unit(np.array([0, -.30, .95]))
    gather(g, pole, via=[0, .36, .93], lift=(1.8, 7.))
    bun(g, g.skull.surface(pole, 1.), [0, -.12, 1], 41., 33., swirl=3.0)
    temples(g, 88.)


def messybun(g):
    pole = unit(np.array([-.05, .86, .50]))
    gather(g, pole, lift=(2.2, 11.), strength=.32, tip=12.)
    bun(g, g.skull.surface(pole, 3.), pole, 45., 46., rough=.16, swirl=2.)
    temples(g, 128.)


def buns(g):
    for _, pole in pair(g, [.62, .77, .16]):
        bun(g, g.skull.surface(pole, 3.), pole, 32., 37.)


def topknot(g):
    """Tie the long top above clipped sides."""
    cap(g, crown(2.2, 1., 44, 74), sides(-24, 46))
    pole = unit(np.array([0, .93, .36]))
    border = Border(g.skull, trim=.40)
    sleek(g, section(g.skull, border, pole, lift=(3.8, 9.)), tip=9., locks=26)
    bun(g, g.skull.surface(pole, 5.), pole, 27., 33., locks=16)


def halfbun(g):
    """Knot the upper hair and leave the lengths open."""
    loose(g, "halfbun")
    pole = unit(np.array([0, .80, .60]))
    rise = lambda rays: 2.2 + 13.5 * ramp(-.80, -.30, rays[:, 2])
    sheet = section(g.skull, Border(g.skull, trim=.42, sideburn=0.), pole, lift=(rise, 21.))
    sleek(g, sheet, tip=22., locks=24, columns=61)
    bun(g, g.skull.surface(pole, 18.), pole, 30., 34., locks=16)


def fold(g, side, bulge, over, low=3.2):
    """Comb one side to the back over the ear and let it bulge over an upright seam before it tucks in."""
    front, back = (g.skull.hairline(side * np.linspace(*part)) for part in ((0, .28, 16), (.585, .985, 22)))
    start = np.concatenate((front, slerp(front[-1:], back[:1], np.linspace(0, 1, 8)[1:-1]), back))
    s = np.linspace(0, .985, 44)
    height = 1.16 - 1.86 * s ** .85
    seam = vector(-side * over, np.sin(height), np.cos(height))
    full = ramp(.02, .34, s) * ramp(1.04, .72, s)
    at = np.array([0, .30, .55, .72, .84, .93, 1.])
    flat, round_ = np.array([low, 4., 6., 7., 7., 6., 3.]), np.array([0, .02, .22, .66, 1., .82, .12]) * bulge
    lift = lambda t, w: np.interp(t, at, flat) + np.interp(t, at, round_) * full
    return comb(g.skull, start, unit(seam), lift, rows=34)


def roll(g):
    """Fold one half of the hair over the other into an upright twist."""
    base(g)
    for side, bulge, over in ((-1, 0., -.06), (1, 27., .16)):
        sheet = fold(g, side, bulge, over)
        g.cover(sheet, 20, 40, panels=6, tip=4, ragged=0., strength=.24, bundles=24, relief=.9, root=.95)
        g.locks(sheet, 15, columns=4, size=(9, 20), depth=1.2, lift=(.1, 1.2), tip=9, drift=2.5, start=(0., .05),
                reach=(.92, 1.))
    temples(g, 96.)


STYLES = dict(ponytail=ponytail, highpony=highpony, lowpony=lowpony, bubble=bubble, ponies=ponies, highbun=highbun, chignon=chignon,
              messybun=messybun, buns=buns, topknot=topknot, halfbun=halfbun, roll=roll)

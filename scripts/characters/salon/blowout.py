"""Blow long layered hair dry over a round brush, so that every layer turns away from the face."""

from dataclasses import dataclass, replace

import numpy as np

from groom import unit
from .cuts import Cut
from .drape import TEMPLE, crest, drape
from .geometry import lengths, ramp, slerp, strands, vector
from .loose import foundation
from .mesh import Sheet

LONG = Cut(back=430, side=455, volume=15, front=.72, flare=14, face=(71, -3, -60), arch=(9, 5, 3),
           wave=(6.5, 175, .16), tip=70, ragged=.10)
# Spans of each side from the face to the back, and whether they fall in front of the shoulder.
SPANS = ((0., .52, True), (.47, 1., False))


@dataclass(frozen=True)
class Tier:
    """One layer of the cut. All but the uppermost begin below the hair above them."""
    back: float
    side: float
    lift: float
    out: float      # how far the ends turn away beside the face
    length: float   # length over which they turn
    begin: float    # share of the way at which the layer comes out below the next one


TIERS = (Tier(345, 250, 5., 26., 130., .38), Tier(270, 176, 10., 34., 130., .34), Tier(195, 108, 14., 48., 108., 0.))


def below(sheet, begin):
    """Leave out the part of a layer that lies hidden under the next one."""
    first = int(begin * len(sheet.paths))
    return Sheet(sheet.paths[first:], sheet.anchors[first:], sheet.normals[first:])


def flick(sheet, out, length):
    """Turn the ends away from the head and let them curl up, like hair that cooled on a round brush."""
    s = lengths(sheet.paths)
    turn = ramp(-length, 8, s - s[-1:]) ** 1.4
    away = unit(sheet.paths * [1, 0, .55] + [0, 0, 26])
    rise = vector(0, .35 * out * turn ** 2, 0)
    return Sheet(sheet.paths + away * (out * turn)[..., None] + rise, sheet.anchors)


def roots(g, side, count):
    """Grow fine hair out of the forehead into the comb direction, so that no hard edge separates skin and hair."""
    along = np.linspace(-.02, .66, 40)
    crown = np.broadcast_to(unit(np.array([.35, .90, .25])), (40, 3))
    knots = [g.skull.surface(slerp(crest(g.skull, LONG.arch, along + ahead), crown, np.full(40, back)), lift)
             for ahead, back, lift in ((0., -.035, .2), (.07, 0., 2.6), (.16, .035, 5.5), (.28, .06, 8.5))]
    sheet = Sheet(strands(np.stack(knots), 14) * [side, 1, 1])
    options = dict(start=(.01, .2), light=.86, drift=2.)
    g.locks(sheet, count, 6, columns=3, size=(4., 8.), depth=.2, lift=(0., .8), reach=(.75, 1.), tip=24, span=.6, **options)
    g.wisps(sheet, count, 6, size=(2., 5.), lift=(.2, 1.), reach=(.6, 1.), **options)


def lengthen(g, side, span, forward, step):
    """Hang the longest hair over a lining that closes the view from below."""
    share, chest = span[1] - span[0], float(forward)
    hung = lambda lift, length: drape(g.skull, LONG, side, np.random.default_rng(step), lift=lift, share=length, span=span,
                                      forward=forward)
    g.cover(hung(-6, .93), 14, round(6 + 14 * share), panels=2, light=.85, chest=chest, tip=LONG.tip)
    sheet = below(hung(0, 1.), .22)
    g.cover(sheet, 18, round(8 + 26 * share), panels=max(2, round(6 * share)), chest=chest, tip=LONG.tip, ragged=LONG.ragged, soft=20.)
    g.locks(sheet, round(16 * share), columns=4, tip=70, chest=chest, drift=8, reach=(.8, 1.03), emerge=6.)
    g.wisps(sheet, round(26 * share), 12, chest=chest, drift=10., tip=50, emerge=8.)


def stack(g, side, span, forward, tier, step):
    """Lay one layer over the longer ones and turn its ends out, less so towards the back."""
    cut = replace(LONG, back=tier.back, side=tier.side)
    sheet = drape(g.skull, cut, side, np.random.default_rng(step), lift=tier.lift, span=span, forward=forward)
    around = np.linspace(*span, sheet.paths.shape[1])
    out = tier.out * (1 - .8 * ramp(.18, .50, around))
    sheet = below(flick(sheet, out, tier.length), tier.begin)
    share, chest, sunk = span[1] - span[0], .6 * forward, 6. * (tier.begin > 0)
    g.cover(sheet, 17, round(8 + 26 * share), panels=round(8 * share), tip=44, ragged=.15, chest=chest,
            soft=20. if tier.begin else 5.)
    g.locks(sheet, round(15 * share), columns=4, size=(18., 34.), tip=28, chest=chest, reach=(.86, 1.03), drift=6., emerge=sunk)
    g.wisps(sheet, round(18 * share), 10, chest=chest, drift=7., reach=(.7, 1.02), tip=30, emerge=1.4 * sunk)


def blowout(g):
    foundation(g, inset=.24)
    for side in (-1, 1):
        for a, b, forward in SPANS:
            step = int(g.rng.integers(1 << 30))
            lengthen(g, side, (a, b), forward, step)
            for tier in TIERS:
                stack(g, side, (a, b), forward, tier, step)
        roots(g, side, 52)


STYLES = {"blowout": blowout}

"""Assemble open cuts from an inner lining, a closed cover, soft locks and loose strands."""

import numpy as np

from groom import unit
from .comb import fan
from .cuts import CUTS
from .drape import drape
from .fringe import fringe
from .geometry import lengths, ramp, strands
from .mesh import Sheet


def foundation(g, light=.75, inset=.10, combed=False):
    """Hide the scalp below open hair. The visible hairline belongs to the hair above.

    Combed roots show their strands where the hair above is tied back from the temples."""
    rays = fan(g.skull, np.linspace(-1, 1, 57), np.linspace(.02, 1 - inset, 9)[:, None], sideburn=.2)
    g.crop(Sheet(g.skull.surface(rays, .8)), 9, 57, light=light, combed=combed)


def taper(g, lift=5., light=.95):
    """Cover the sides closely down to the sideburns, the ears and the nape."""
    t = np.linspace(.02, 1, 18)[:, None]
    paths = g.skull.surface(fan(g.skull, np.linspace(-1, 1, 81), t), 1 + lift * ramp(1, .55, t))
    g.crop(Sheet(paths), 20, 81, light=light, density=ramp(1., .90, np.linspace(0, 1, 20))[:, None], combed=True)


def strew(g, sheet, share, cut, *, chest=0., locks=13, wisps=26):
    """Lay soft locks and single strands over a cover."""
    slack = .8 if cut.wave else 1.
    g.locks(sheet, max(2, round(locks * share)), columns=4, tip=cut.tip * 1.4, chest=chest,
            drift=5 * slack, reach=(.93 - cut.ragged, 1.01))
    g.wisps(sheet, round(wisps * share), chest=chest, drift=8 * slack)


def sprout(g, sheet, count=44):
    """Grow fine hair out of the forehead into the front edge of a cover, so that no hard line separates skin and hair.

    It ends at the temple, or earlier where the edge leaves the skin and falls free. It takes the light like the cover,
    or it would shine as a seam."""
    size = lengths(sheet.paths[:, 0])[-1]

    def over(along, u, lift):
        points, normals, _ = sheet.at(along / size, np.full(len(along), u))
        return points + normals * lift

    probe = np.linspace(.5, 105., 80)
    free = g.skull.clearance(over(probe, 0., 0.)) > 7.5
    along = np.linspace(.5, probe[np.argmax(free)] if free.any() else probe[-1], 40)
    edge = over(along, 0., 0.)
    skin = g.skull.surface(unit(edge - 5. * unit(over(along, .04, 0.) - edge)), .2)
    knots = [skin, over(along + 7, .025, .5), over(along + 17, .045, .3), over(along + 30, .06, -2.)]
    paths = strands(np.stack(knots), 14)
    shade = sheet.at(along / size, np.full(len(along), .06))[1]
    fine = Sheet(paths, normals=np.broadcast_to(shade, paths.shape))
    options = dict(start=(.0, .15), drift=1.)
    g.locks(fine, count, 6, columns=3, size=(4., 9.), depth=.2, lift=(0., .6), reach=(.75, 1.), tip=20, span=.6, **options)
    g.wisps(fine, count, 6, size=(2., 5.), lift=(.1, .8), reach=(.6, 1.), **options)


def bangs(g, cut, side):
    """Frame the face with a short parted fringe that turns away from the eyes."""
    length, curl = cut.bangs
    short = type(cut)(back=length, side=length, part=cut.part, volume=cut.volume + 3, front=.95, curl=curl,
                      face=(74, 6, -62), bow=1.05, tip=30, ragged=.12)
    sheet = drape(g.skull, short, side, g.rng, span=(0., .17), columns=16)
    g.cover(sheet, 14, 10, panels=1, tip=30, ragged=.12)
    g.locks(sheet, 4, size=(12., 20.), tip=30)
    g.wisps(sheet, 9)


def tendrils(g, cut, side):
    """Let one thin strand slip out beside the parting and run over the temple down the cheek."""
    thin = type(cut)(back=cut.tendrils, side=cut.tendrils, part=cut.part, volume=6, front=1., face=(51, 8, -80),
                     bow=1.0, wave=(3.5, 104, .25))
    sheet = drape(g.skull, thin, side, g.rng, span=(0., .035), columns=8, forward=True)
    g.locks(sheet, 2, 18, columns=3, size=(9., 13.), tip=70, reach=(.84, 1.02), drift=2.)
    g.wisps(sheet, 6, 18, size=(1.5, 4.), reach=(.6, 1.08), drift=5.)


def loose(g, name):
    """Build an open cut. Its lining never turns outwards, so its tips stay below the cover."""
    cut = CUTS[name]
    if cut.cropped:
        taper(g)
    else:
        foundation(g, light=.95 if cut.tied else .75, combed=bool(cut.tied))
    rows = 15 + int(cut.back / 30) + (6 if cut.wave else 0)
    for side in (-1, 1):
        half = cut.half(side)
        for (a, b), forward in half.groups():
            options = dict(forward=forward)
            chest, share, step = float(forward), b - a, int(g.rng.integers(1 << 30))
            inner = drape(g.skull, half, side, np.random.default_rng(step), lift=-6, share=.93, curl=min(cut.curl, 0),
                          span=(a, b), **options)
            g.cover(inner, rows // 2 + 2, round(6 + 14 * share), panels=2, light=.85, chest=chest, tip=cut.tip)
            sheet = drape(g.skull, half, side, np.random.default_rng(step), span=(a, b), **options)
            g.cover(sheet, rows, round(8 + 30 * share), panels=max(2, round(6 * share)), chest=chest,
                    tip=cut.tip, ragged=cut.ragged)
            strew(g, sheet, share, cut, chest=chest)
            if a == 0 and not cut.fringe:
                sprout(g, sheet)
            for length, lift, curl in cut.layers:
                layer = drape(g.skull, half, side, np.random.default_rng(step), lift=lift, share=length, curl=curl, span=(a, b), **options)
                g.locks(layer.follow(sheet), round(18 * share), columns=4, size=(20, 38), lift=(0, 2), tip=30, reach=(.72, 1.04),
                        start=(.12, .32), emerge=lift - 2, chest=chest)
        if cut.bangs:
            bangs(g, cut, side)
        if half.tendrils:
            tendrils(g, half, side)
    if cut.fringe:
        height, half, sweep, rough = cut.fringe
        sheet = fringe(g.skull, height, half, sweep)
        g.cover(sheet, 13, 30, panels=5, tip=4 + rough * 2, ragged=.01 + rough * .012)
        g.locks(sheet, 9, size=(14., 26.), tip=6 + 2 * rough, drift=1.5 * rough, reach=(1 - .02 * rough, 1.01))
        g.wisps(sheet, 16, drift=2 * rough, reach=(.8, 1.02))

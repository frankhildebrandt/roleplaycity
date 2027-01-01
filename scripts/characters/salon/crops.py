"""Clipped, textured and swept short cuts."""

import numpy as np

from .comb import brow, cap, comb, crown, lane, sides
from .geometry import PI, heading, ramp, slerp, spline, vector
from .layers import layered


def forward(skull, lift, half=.74, back=.62, front=-1.04, columns=30):
    """Comb from the crown to the forehead."""
    w = np.linspace(-1, 1, columns)
    return comb(skull, lane(w * half * .55, back - .25 * abs(w)), lane(w * half, front + .34 * abs(w) ** 3), lift)


def backward(skull, lift, half=.72, end=.95, lean=0., columns=34):
    """Comb from the front hairline over the crown."""
    w = np.linspace(-1, 1, columns)
    root = lane(w * half, brow(skull, w * half) - .02)
    return comb(skull, root, lane(w * half * .92 + lean, end - .20 * abs(w)), lift, upright=.85)


def across(skull, lift, part=-.40, end=1.02, back=.72, columns=34):
    """Comb from a side parting over the crown to the other side."""
    f = np.linspace(brow(skull, part) - .03, back, columns)
    return comb(skull, lane(np.full(columns, part), f), lane(end - .16 * ramp(-.5, f[0], f), f * .96 - .10), lift)


def profile(*pairs, edge=.55, power=3., tail=0.):
    """Interpolate the lift along the strand and lower it towards both sides or only the last strands."""
    at, height = np.array(pairs, dtype=float).T
    return lambda t, w: spline(height[:, None], np.interp(t[:, 0], at, np.linspace(0, 1, len(at)))) * (
        1 - edge * abs(w) ** power - tail * ramp(.35, 1, w))


def texture(g, sheet, count, *, length=(.16, .3), size=(6., 13.), rear=(2., 6.), slant=8., light=1., stand=0.):
    """Scatter short tufts whose tips stand off the cut."""
    g.locks(sheet, count, 6, columns=3, size=size, depth=.8, lift=(.3, 1.5), start=(0., .82), length=length,
            rear=rear, slant=slant, drift=2., tip=9., light=light, emerge=1.5, stand=stand)


def buzz(g):
    cap(g, lambda p: 2.4 + 0 * p[..., 0], sides(-120, -90, .965))


def crew(g):
    cap(g, crown(2.6, 12.), sides(-52, 22))
    texture(g, forward(g.skull, profile((0, 11), (.8, 13), (1, 9), edge=.35)), 150, rear=(1, 6), stand=.5)


def crop(g):
    """A textured top falls into a short straight fringe above faded sides."""
    low = crown(2.2, 8.)
    cap(g, low, sides(-22, 44))
    layered(g, low, ((.60, 9.5), (.46, 12.)), combed=False, front=.26, ragged=.07, tip=11, locks=34, size=(9., 19.), drift=4., slant=5.)


def caesar(g):
    low = crown(4.2, 5.)
    cap(g, low, sides(-88, -50), combed=True)
    layered(g, low, ((.80, 7.), (.62, 9.5)), front=.22, ragged=.05, tip=9, locks=30, size=(9., 18.))


def messy(g):
    low = crown(4., 5.5, 20, 70)
    cap(g, low, sides(-90, -55), combed=True)
    layered(g, low, ((.86, 9.), (.68, 12.5), (.48, 16.)), front=.42, ragged=.16, tip=22, locks=30, size=(12., 24.), drift=8., slant=9.)


def short(g):
    """Layer an everyday cut that ends just below the front hairline."""
    low = crown(3.4, 4.5, 10, 66)
    cap(g, low, sides(-90, -58), combed=True)
    layered(g, low, ((.88, 6.), (.70, 9.), (.50, 11.5)), front=.14, ragged=.12, tip=14, locks=34, size=(9., 18.), drift=5., slant=6.)


def ivy(g):
    cap(g, crown(3.4, 8.), sides(-62, 4))
    sheet = across(g.skull, profile((0, 2.5), (.25, 10), (.7, 11), (1, 5), edge=0., tail=.6), end=.95)
    g.cover(sheet, 13, 34, panels=6, tip=14, ragged=.06)
    g.locks(sheet, 15, size=(12, 24), tip=16, drift=3)
    g.wisps(sheet, 26, drift=4)


def fade(g):
    cap(g, crown(1.4, 9., 50, 76), sides(6, 60, .97))
    sheet = across(g.skull, profile((0, 6), (.3, 17), (.7, 17), (1, 7), edge=0., tail=.6), part=-.55, end=.80)
    g.cover(sheet, 13, 32, panels=6, tip=14, ragged=.08, strength=.3)
    texture(g, sheet, 120, length=(.22, .4), size=(8, 17), rear=(1, 7), slant=9)


def quiff(g):
    cap(g, crown(2.6, 8., 46, 76), sides(-34, 34))
    lift = profile((0, 3), (.05, 14), (.14, 32), (.26, 40), (.45, 31), (.72, 15), (1, 4), edge=.86, power=3.4)
    sheet = backward(g.skull, lift, end=.72, lean=.12)
    g.cover(sheet, 18, 36, panels=6, tip=16, ragged=.08, strength=.3)
    g.locks(sheet, 17, size=(14, 28), tip=20, drift=5, lift=(1, 5))
    texture(g, sheet, 46, length=(.25, .45), size=(9, 18), rear=(1, 7), slant=10)


def pomp(g):
    """Raise a full top over the forehead and comb the sides back to meet behind it."""
    cap(g, crown(3.4, 3.4), sides(-92, -64, .95), combed=True)
    swept_sides(g, 4.2, reach=.4, soft=9.)
    lift = profile((0, 4), (.04, 19), (.12, 40), (.25, 48), (.45, 36), (.7, 15), (1, 5), edge=.90, power=2.3)
    sheet = backward(g.skull, lift, half=.80, end=1.72)
    g.cover(sheet, 24, 40, panels=6, tip=30, ragged=.08)
    g.locks(sheet, 18, size=(16, 32), tip=30, drift=4)


def swept_sides(g, lift, *, reach=0., soft=0.):
    """Comb both temples back above the ears. They may reach further behind the head, below longer hair."""
    for side in (-1, 1):
        h = np.linspace(0, 1, 16)
        start = g.skull.hairline(side * (.15 + .19 * h))
        end = lane(side * (.80 - .1 * h - .3 * reach), 1.25 + .35 * h + reach)
        sheet = comb(g.skull, start, end, lambda t, w: 2 + lift * ramp(0, .3, t) * (1 - .4 * t))
        g.cover(sheet, 13, 16, panels=3, tip=14, ragged=.06, soft=soft)
        g.locks(sheet, 6, size=(12, 22), tip=16, drift=3)


def tucked(g):
    """Comb everything flat to the back. All hats cover this cut, so it stays close to the head."""
    cap(g, crown(1.2, 1.2), sides(-92, -64, .95), combed=True)
    swept_sides(g, 3.2, reach=.4, soft=9.)
    sheet = backward(g.skull, profile((0, 2.4), (.08, 6.6), (.8, 7.), (1, 4.8), edge=.35), half=.80, end=1.86)
    g.cover(sheet, 20, 36, panels=6, tip=34, ragged=.10, relief=.6)
    g.locks(sheet, 22, size=(12, 24), depth=.8, lift=(.1, 1.), tip=34, drift=3, start=(0., .05), reach=(.82, 1.02))


def slick(g):
    cap(g, crown(1.4, 5., 52, 76), sides(-8, 52))
    lift = profile((0, 3), (.08, 12), (.3, 16), (.7, 13), (1, 8), edge=.5)
    sheet = backward(g.skull, lift, half=.80, end=1.42)
    g.cover(sheet, 18, 36, panels=6, tip=12, ragged=.05)
    g.locks(sheet, 18, size=(14, 28), tip=16, drift=3)
    g.wisps(sheet, 26, drift=4)


def aside(skull, height, sweep, lift, *, part=-.40, back=.72, drop=10., columns=46):
    """Fan out from a side parting: the front falls over the forehead, the rest lies across the head to the other side."""
    s = np.linspace(0, 1, columns)
    along = np.interp(s, (0, 1), (brow(skull, part) - .03, back))
    turn = np.interp(s, (0, .55), (sweep - .55, .85))
    forehead = heading(turn, np.arccos((height - drop * abs(turn / .8) ** 2.2) / 104.))
    end = slerp(forehead, lane(1.18 - .16 * ramp(-.5, along[0], along), along * .96 - .10), ramp(.40, .64, s))
    return comb(skull, lane(np.full(columns, part), along), end, lift, bend=-.05 * vector(0, 0, ramp(.6, .2, s)), ease=24)


def swept(g, height, sweep, lift, *, rough=1., drop=10.):
    """Sweep the top from its parting to one side. The fringe ends at a height above the skull centre."""
    rise = profile((0, .80 * lift), (.25, 1.15 * lift), (.6, 1.15 * lift), (1, .6 * lift), edge=0.)
    sheet = aside(g.skull, height, sweep, rise, drop=drop)
    g.cover(sheet, 16, 46, panels=9, tip=20 * rough, ragged=.09 * rough, soft=12.)
    g.locks(sheet, 26, size=(13, 26), tip=22 * rough, drift=4 * rough, reach=(1 - .13 * rough, 1 + .04 * rough))
    g.wisps(sheet, round(24 * rough), drift=6 * rough)


def pixie(g):
    """Sweep a long fringe to one side over closely layered sides."""
    low = crown(3.6, 5., 0, 60)
    cap(g, low, sides(-92, -62, .94), combed=True)
    layered(g, low, ((.86, 7.), (.66, 9.5)), ragged=.10, tip=16)
    swept(g, 16, .34, 12.5)


def bixie(g):
    """Choppy layers reach the ears and the nape, longer than a pixie and shorter than a bob."""
    low = crown(4., 5.5, 0, 60)
    cap(g, low, sides(-94, -66, .94), combed=True)
    layered(g, low, ((1.04, 8.), (.84, 11.), (.62, 13.)), over=.40, ragged=.16, tip=22, locks=30, size=(13., 26.), drift=6.)
    swept(g, 4, .42, 15., rough=1.3, drop=22.)


def garcon(g):
    """Keep every edge clean: sleek sides, a closed nape and a polished side parting."""
    low = crown(3.6, 4.6, 0, 60)
    cap(g, low, sides(-90, -66, .95), combed=True)
    layered(g, low, ((.94, 6.5), (.72, 8.5)), ragged=.03, tip=7, locks=18, drift=1.5)
    swept(g, 22, .26, 11.5, rough=.45, drop=16.)


def parted(g):
    """Comb a longer top over from a side parting and keep the forehead free."""
    low = crown(3.6, 5., 0, 60)
    cap(g, low, sides(-92, -66, .95), combed=True)
    layered(g, low, ((.96, 6.5), (.78, 8.5)), ragged=.06, tip=10, locks=22, drift=2.5)
    swept(g, 50, .30, 14., rough=.7, drop=6.)


def sweep(g):
    """Let a heavy fringe fall from a side parting over one brow, above short sides."""
    low = crown(3.6, 4.6, 0, 60)
    cap(g, low, sides(-92, -68, .95), combed=True)
    layered(g, low, ((.96, 7.), (.74, 9.)), ragged=.05, tip=10, locks=20, drift=2.5)
    swept(g, 8, .50, 13.5, rough=.8, drop=24.)
    g.mirror()


def waves(g):
    cap(g, lambda p: 3.2 + 0 * p[..., 0], sides(-96, -60, .97), rows=92, columns=65,
        relief=lambda t, u: .62 * np.sin(t * 118 + 1.3 * np.sin(u * 3 * PI)) * ramp(.03, .12, t))


STYLES = dict(parted=parted, short=short, tucked=tucked, sweep=sweep, pixie=pixie, bixie=bixie, garcon=garcon, buzz=buzz, crew=crew, crop=crop, caesar=caesar, messy=messy, ivy=ivy, fade=fade, quiff=quiff,
              pomp=pomp, slick=slick, waves=waves)

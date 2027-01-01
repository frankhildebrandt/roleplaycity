"""Curly hair: dense clouds of fine coils, short loops and long ringlets."""

import numpy as np

from groom import unit
from .comb import brow, cap, crown, fan, lane, sides
from .crests import block
from .cuts import CUTS
from .drape import drape
from .geometry import PI, Y, heading, lengths, ramp, strands
from .loose import foundation, sprout
from .mesh import COMB, WAVER, Sheet
from .sections import gather, pair
from .tails import outward, tie
from .texture import CURL, TIPS


def swell(rng, directions, size, waves=26):
    """Return smooth random bumps between about -1 and 1. The size counts the bumps per radian."""
    way = unit(rng.normal(size=(waves, 3))) * size * rng.uniform(.7, 1.3, (waves, 1))
    return np.cos(directions @ way.T * PI + rng.uniform(0, 2 * PI, waves)).sum(axis=-1) / np.sqrt(waves) * .8


def cloud(g, paths, middle, rows, columns, *, bumps=(3., 2.), frizz=420, size=13., reach=(0., 1.)):
    """Cover a closed shape with fine coils: bumps in its outline and loose coils around it."""
    ray = unit(paths - middle)
    lumps = bumps[0] * swell(g.rng, ray, 4.) + bumps[1] * swell(g.rng, ray, 9.)
    paths = paths + outward(paths, middle) * (lumps * ramp(1., .9, np.linspace(0, 1, len(paths)))[:, None])[..., None]
    sheet = Sheet(paths, normals=outward(paths, middle))
    g.crop(sheet, rows, columns, curly=True, light=(.84 + .16 * np.clip(lumps / bumps[0], -1, 1).mean()))
    g.frizz(sheet, frizz, size, reach=reach)


def ball(center, size, rows=30, columns=49):
    a, p = np.meshgrid(np.linspace(-PI, PI, columns), np.linspace(.01, PI - .01, rows))
    return center + heading(a, p) * size


def afro(g):
    """Grow a ball that leaves the scalp at the hairline and stays clear of the face."""
    cap(g, lambda p: 1. + 0 * p[..., 0], lambda p, t: np.clip((1 - t) / .05, 0, 1), light=.7)
    edge = g.skull.surface(fan(g.skull, np.linspace(-1, 1, 64), .985, sideburn=.35), 1.)
    out = unit(edge * [1, 0, 1])
    middle, size = np.array([0, 44., 12.]), np.where(edge[:, 2:] < 0, [136., 122., 116.], [136., 122., 142.])
    low = np.arccos(np.clip((edge[:, 1] + 12 - middle[1]) / size[:, 1], -.42, 1))[:, None]
    knots = [middle + size * (out * np.sin(low * k) + Y * np.cos(low * k)) for k in (0, .25, .5, .75, .93)]
    last = knots[-1]
    knots += [edge + (last - edge) * [.62, .30, .62], edge]
    cloud(g, strands(np.stack(knots), 44), middle, 34, 60, bumps=(5., 2.6), frizz=600, size=14., reach=(.02, .92))


def hightop(g):
    """Clip coils to a tall level top above faded sides."""
    cap(g, crown(2.2, 2.2), sides(-26, 40))
    middle = np.array([0, 88., 4.])
    cloud(g, strands(block(g.skull, 133., rim=1.02), 34), middle, 28, 60, bumps=(1.6, 1.2), frizz=430, size=8., reach=(.05, 1.))


def puffs(g):
    for _, pole in pair(g, [.66, .62, .40]):
        base = g.skull.surface(pole, 4.)
        cloud(g, ball(base + pole * 38, [49., 47., 49.]), base + pole * 38, 22, 40, frizz=250, size=14.)
        tie(g, base + pole * 1, pole, 19., thick=3.)


def crowned(g):
    """Tie all coils into one large puff on top."""
    pole = unit(np.array([0, .86, .51]))
    gather(g, pole, lift=(1.8, 8.))
    base = g.skull.surface(pole, 4.)
    middle = base + pole * 40 + [0, 8, 0]
    cloud(g, ball(middle, [78., 58., 72.]), middle, 28, 54, bumps=(4., 2.4), frizz=440, size=15.)
    tie(g, base + pole * 2, pole, 27., thick=3.4)


def ribbon(g, line, out, normal, wide, anchor, *, light=1., chest=0., tip=34.):
    """Lay a rounded strip of thin bundles along a winding line. Its face points away from the axis of the curl."""
    s = lengths(line)
    t = s / s[-1]
    x = np.array([-1., 0., 1.])
    across = unit(np.cross(np.gradient(line, axis=0), out))
    half = .5 * wide * ramp(-12, 14, s) * (1 - .5 * ramp(.72, 1, t))
    points = line[:, None] + across[:, None] * (x[:, None] * half[:, None, None]) + out[:, None] * (.34 * (1 - x[:, None] ** 2) * half[:, None, None])
    v = np.interp(t, [0, min(.2, 7 / s[-1]), 1 - min(.4, tip / s[-1]), 1], [.02, .2, TIPS, .99])
    tex = np.stack(np.broadcast_arrays(CURL[0] + (CURL[1] - CURL[0]) * (.5 + .5 * g.rng.choice((-1, 1)) * x), v[:, None]), axis=-1)
    strand = np.stack(np.broadcast_arrays(g.rng.random() + x * wide * .5 / COMB, s[:, None] / WAVER), axis=-1)
    g.grid(points, unit(out[:, None] * .8 + normal[:, None] * .5 + across[:, None] * x[:, None] * .8), tex, strand, light=light[:, None],
           anchors=np.broadcast_to(anchor[:, None], points.shape), chest=chest)


def ringlet(g, sheet, u, span, radius, pitch, wide, *, chest=0.):
    """Lead a loose lock along a spiral around the strand of a cut. Its turns drift, so that no two run in step.

    Close to the scalp the spiral is narrow and lies flat. It opens over the length of the forehead."""
    length = lengths(sheet.at(np.linspace(*span, 40), np.full(40, u))[0])[-1]
    turns = length / pitch
    t = np.linspace(0, 1, int(turns * 16) + 4)
    p, n, anchor = sheet.at(span[0] + (span[1] - span[0]) * t, np.full(len(t), u))
    side = unit(np.cross(n, np.gradient(p, axis=0))) * g.rng.choice((-1, 1))
    drift = lambda size, slow, fast: size * np.sin(t * g.rng.uniform(slow, fast) + 6 * g.rng.random())
    spin = 2 * PI * turns * (t + drift(.07, 3, 8)) + g.rng.uniform(-PI, PI)
    begin = lengths(sheet.at(np.linspace(0, max(span[0], .01), 10), np.full(10, u))[0])[-1]
    grown = .5 + .5 * ramp(0, 95, begin + t * length)
    size = grown * radius * ramp(-12, 26, t * length) * (1 - .30 * ramp(.7, 1, t)) * (1 + drift(.25, 4, 9))
    out = n * np.cos(spin)[:, None] + side * np.sin(spin)[:, None]
    line = p + n * (radius * (1.4 * grown - .8))[:, None] + out * size[:, None] + side * (drift(9., 2, 6) * ramp(0, .4, t))[:, None]
    ribbon(g, line, out, n, wide, anchor, light=g.rng.uniform(.84, 1.) * (.52 + .48 * ramp(-.9, .6, np.cos(spin))), chest=chest)


def ringlets(g, name, count, radius, pitch):
    """Hang loose corkscrews of all sizes over a waved cover. Short ones fill the crown."""
    cut = CUTS[name]
    foundation(g, light=1.)
    for side in (-1, 1):
        for (a, b), forward in cut.groups():
            chest, share = float(forward), b - a
            sheet = drape(g.skull, cut, side, g.rng, span=(a, b), forward=forward)
            below = drape(g.skull, cut, side, g.rng, lift=-7., span=(a + .05, b), forward=forward)
            g.cover(below, 14 + int(cut.back / 20), round(8 + 18 * share), panels=3, light=.62, chest=chest, tip=50, ragged=.14, strength=.34,
                    relief=2., root=1.4)
            if a == 0:
                sprout(g, below)
            number = max(4, round(count * share))
            for k in range(number):
                u = np.clip((k + .5 + g.rng.uniform(-.7, .7)) / number, 0, 1)
                wide = radius * g.rng.uniform(.6, 1.35)
                ringlet(g, sheet, u, (g.rng.uniform(-.02, .12), g.rng.uniform(.76, 1.)), wide, pitch * g.rng.uniform(.7, 1.4),
                        wide * g.rng.uniform(1.3, 1.9), chest=chest)
            short = 84. / lengths(sheet.paths.mean(axis=1))[-1]
            for k in range(round(46 * share)):
                begin = short * g.rng.uniform(0, .1 if k % 2 else 1.5)
                ringlet(g, sheet, g.rng.random() ** 1.4, (begin, begin + short * g.rng.uniform(.6, 1.2)), radius * g.rng.uniform(.6, 1.),
                        pitch * g.rng.uniform(.6, .9), radius * g.rng.uniform(1., 1.7), chest=chest)


def spiral(g):
    ringlets(g, "spiral", 32, 7.8, 36.)


def curls(g):
    ringlets(g, "curls", 26, 9.6, 54.)


def curlyfade(g):
    """Pile short loops on top of faded sides."""
    cap(g, crown(1.6, 9., 48, 76), sides(2, 56, .97), light=.85)
    for i in range(13):
        for j in range(12):
            side = .74 * ((j + g.rng.uniform(.1, .9)) / 6. - 1)
            front = brow(g.skull, side) + .02
            ray = lane(side, front + (1.0 - .3 * abs(side) - front) * (i + g.rng.uniform(.1, .9)) / 13)
            curl(g, g.skull.surface(ray, 6.), g.skull.normal(ray), i / 13)


def mop(g):
    """Let short loops cover the whole head and fall over the hairline."""
    cap(g, crown(4., 10., 0, 60), sides(-90, -56, .96), light=.7, curly=True)
    for way in np.linspace(.03, .97, 15):
        count = max(5, round(42 * np.sin(1.75 * way)))
        turn = (np.arange(count) + g.rng.uniform(.1, .9, count)) / count * 2 - 1
        ray = np.diagonal(fan(g.skull, turn, way + g.rng.uniform(-.03, .03, (count, 1)), sideburn=.2)).T
        for root, normal, u in zip(g.skull.surface(ray, 5.), g.skull.normal(ray), turn):
            curl(g, root, normal, 1 - way * ramp(.3, .1, abs(u)), size=1.3)


def curl(g, root, normal, back, size=1.):
    """Stand a loose loop on the scalp. The front ones lean over the forehead."""
    lean = unit(normal + .55 * unit(g.rng.normal(size=3)) + [0, 0, -.5 * ramp(.35, 0, back)])
    across = unit(np.cross(lean, g.rng.normal(size=3)))
    turns = g.rng.uniform(1.1, 1.8)
    t = np.linspace(0, 1, int(turns * 12) + 2)
    spin = 2 * PI * turns * t * g.rng.choice((-1, 1)) + g.rng.uniform(-PI, PI)
    out = np.cos(spin)[:, None] * across + np.sin(spin)[:, None] * np.cross(lean, across)
    line = root + lean * (t * g.rng.uniform(12, 24))[:, None] + out * (size * g.rng.uniform(6., 10.) * ramp(-.2, .3, t))[:, None]
    light = g.rng.uniform(.78, 1.) * (.60 + .40 * ramp(-.1, .5, t)) * (.65 + .35 * ramp(-.9, .6, out @ normal))
    ribbon(g, line, out, np.broadcast_to(normal, line.shape), size * g.rng.uniform(7., 12.), np.broadcast_to(root, line.shape), light=light, tip=16.)


STYLES = dict(mop=mop, afro=afro, hightop=hightop, puffs=puffs, puff=crowned, spiral=spiral, curls=curls, curlyfade=curlyfade)

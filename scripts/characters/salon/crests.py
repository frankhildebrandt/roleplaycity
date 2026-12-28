"""Hair that stands up: crests, spikes and clipped flat tops."""

import numpy as np

from groom import unit
from .comb import cap, comb, crown, lane, sides
from .crops import texture
from .geometry import PI, Y, Z, heading, ramp, strands
from .mesh import CLIPPED, COMB, WAVER, Sheet
from .texture import LOCK, TIPS, WISP


def spikes(g, roots, leans, sizes, width, normals, *, light=(.86, 1.)):
    """Stand separate locks on the scalp. Each faces its own way, so the crest keeps its volume from all sides."""
    t, x = np.linspace(0, 1, 5)[:, None], np.linspace(-1, 1, 3)
    for root, lean, size, ahead in zip(roots, leans, sizes, normals):
        across = unit(np.cross(lean, g.rng.normal(size=3)))
        out = np.cross(lean, across)
        out = out if out @ ahead > 0 else -out
        bend = out * g.rng.normal(0, .09)
        line = root + (t - .06) * size * lean + t ** 2 * size * bend
        half = .5 * width * g.rng.uniform(.75, 1.25) * ramp(1.12, .35, t)
        points = line[:, None] + (half * x)[..., None] * across - (abs(half * x) * .5)[..., None] * out
        begin = max(.2, TIPS - size / WAVER)
        v = np.array([.05, .2, begin + .5 * (TIPS - begin), TIPS + .02, .99])[:, None]
        tex = np.stack(np.broadcast_arrays(LOCK[0] + (LOCK[1] - LOCK[0]) * (.5 + .5 * x), v), axis=-1)
        strand = np.stack(np.broadcast_arrays(g.rng.random() + x * half / COMB, t * size / WAVER), axis=-1)
        normal = unit(.5 * out + across * x[:, None] * .5 + ahead)
        shine = g.rng.uniform(*light) * (.78 + .22 * ramp(0, .5, t)) * np.ones(3)
        g.grid(points, np.broadcast_to(normal, points.shape), tex, strand, light=shine, anchors=np.broadcast_to(root, points.shape))


def hawk(g):
    """Push the longer top towards a rounded ridge along the middle."""
    cap(g, crown(3.4, 7., 40, 72), sides(-62, 2))
    along = np.linspace(-1.03, 1.05, 30)
    tall = 8 + 21 * ramp(1.25, -.4, along)
    for side in (-1, 1):
        start = lane(np.full(30, side * .72), along * .94)
        end = lane(np.full(30, side * .03), along)
        sheet = comb(g.skull, start, end, lambda t, w: 3 + (tall - 3) * np.sin(.5 * PI * np.clip(t * 1.25, 0, 1)) ** .8, upright=.55)
        g.cover(sheet, 11, 30, panels=5, tip=12, ragged=.08, strength=.3)
        texture(g, sheet, 60, length=(.35, .6), size=(9, 18), rear=(1, 6), slant=9)
    where = np.linspace(-1.0, 1.0, 58) + g.rng.uniform(-.02, .02, 58)
    ray = lane(g.rng.uniform(-.11, .11, 58), where)
    lean = unit(g.skull.normal(ray) * [.4, 1, 1] + g.rng.normal(0, .16, (58, 3)) - .25 * ramp(-.2, -1., where)[:, None] * Z)
    size = np.interp(where, along, tall)
    spikes(g, g.skull.surface(ray, size * .45), lean, size * g.rng.uniform(.62, .86, 58), 17., g.skull.normal(ray))


def mohawk(g):
    """Fan stiff locks out along the middle of a shaved head."""
    cap(g, lambda p: 1. + 5 * ramp(22, 8, abs(p[..., 0])),
        lambda p, t: np.maximum(ramp(27, 20, abs(p[..., 0])), .82 - .68 * t) * ramp(1, .95, t))
    along = np.linspace(-1.04, 2.40, 46)
    ray = lane(0 * along, along)
    root, normal = g.skull.surface(ray, 1.5), g.skull.normal(ray)
    tall = 74 * ramp(-1.6, -.75, along) * (1 - .86 * ramp(.7, 2.45, along))
    lean = unit(normal + .30 * ramp(-.4, 1.4, along)[:, None] * Z)
    for side in (-1, 1):
        knots = np.stack([root + [side * 11., 0, 0], root + normal * (tall * .35)[:, None] + [side * 8., 0, 0],
                          root + lean * (tall * .95)[:, None] + [side * 3.5, 0, 0]])
        sheet = Sheet(strands(knots, 14), normals=np.broadcast_to(unit(normal * .35 + [side, 0, 0]), (14, 46, 3)))
        g.cover(sheet, 9, 46, panels=9, tip=26, ragged=.22, relief=.6, root=.6)
        g.locks(sheet, 24, columns=5, size=(12, 22), depth=3.5, lift=(0, 2.5), tip=26, reach=(.8, 1.12), start=(0, .1),
                drift=2.)
    count = 76
    where = np.interp(np.linspace(0, 1, count), np.linspace(0, 1, 46), along) + g.rng.uniform(-.03, .03, count)
    pick = lambda data: np.stack([np.interp(where, along, data[:, i]) for i in range(3)], axis=-1)
    offset = g.rng.uniform(-9, 9, count)
    size = np.interp(where, along, tall) * g.rng.uniform(.80, 1.04, count)
    way = unit(pick(lean) + g.rng.normal(0, .07, (count, 3)) - offset[:, None] * [.006, 0, 0])
    spikes(g, pick(root) + offset[:, None] * [1., 0, 0], way, size, 17., unit(offset[:, None] * [.3, 0, 0] + pick(normal)))


def block(skull, top, rim=.985, columns=73):
    """Continue the sides of the head upwards and end on a level plane with a rounded edge."""
    turn = np.linspace(-PI, PI, columns)
    limit = np.arccos(skull.hairline(turn / PI)[:, 1])
    begin = np.minimum(1.18, np.interp(abs(turn), [0, .55, .85, 1.2, PI], [limit[columns // 2], 1.02, 1.10, 1.18, 1.18]))
    low, wall = skull.surface(heading(turn, begin), 1.6), skull.surface(heading(turn, begin - .10), 3.)
    knots = [low, wall]
    for wide, tall in ((1.015, .34), (1.02, .70), (rim, .94), (rim - .06, 1.), (.62, 1.), (.30, 1.), (.02, 1.)):
        p = wall * [wide, 1, wide]
        p[:, 1] = wall[:, 1] + (top + .05 * wall[:, 2] - wall[:, 1]) * tall
        knots.append(p)
    return np.stack(knots)


def flat(g):
    """Clip straight hair to a level top above faded sides."""
    cap(g, crown(2.2, 2.2), sides(-30, 34))
    knots = block(g.skull, 102.)
    wall = Sheet(strands(knots[:6], 24))
    g.cover(wall, 9, 73, panels=10, tip=5., ragged=.02, strength=.16, bundles=80, relief=.4, root=.95, stand=.6)
    g.crop(Sheet(strands(knots[4:], 16) - [0, 1.5, 0]), 9, 73, light=.92)
    drop = 22 * ramp(.75, 1.15, abs(np.linspace(-PI, PI, 73)))
    skirt = np.concatenate((g.skull.surface(unit(knots[:1] - drop[:, None] * Y), 2.4), knots[:6]))
    g.locks(Sheet(strands(skirt, 24)), 84, 6, columns=3, size=(9., 18.), depth=.5, lift=(.1, .8), tip=6., start=(.0, .22), reach=(.8, 1.), stand=.6,
            emerge=1.5)
    bristle(g, strands(knots[2:], 24), 300, 6.)


def bristle(g, paths, count, size):
    """Let short stiff tufts break up the level top and its edge."""
    rows, columns = paths.shape[:2]
    for _ in range(count):
        i, j = g.rng.integers(int(rows * .35), rows - 4), g.rng.integers(1, columns - 1)
        lean = Y + g.rng.normal(0, .16, 3)
        root = paths[i, j] + np.linspace(-size * .6, size * .55, 4)[:, None] * lean
        out = unit(paths[i, j] * [1, 0, 1] + g.rng.normal(0, 40, 3) * [1, 0, 1])
        across = np.cross(out, Y) * g.rng.uniform(2.2, 4.2)
        p = root[:, None] + np.array([-1., 1.])[None, :, None] * across * np.array([1, .9, .6, .25])[:, None, None]
        v = np.array([.30, .5, TIPS, .99])[:, None]
        tex = np.stack(np.broadcast_arrays(np.array(WISP), v), axis=-1)
        g.grid(p, np.broadcast_to(unit(out + Y), p.shape), tex, np.broadcast_to(CLIPPED, tex.shape), light=g.rng.uniform(.8, 1.), stand=.5)


STYLES = dict(hawk=hawk, mohawk=mohawk, flat=flat)

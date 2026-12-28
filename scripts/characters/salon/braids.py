"""Plaits, cornrows and twists on parted sections."""

import numpy as np

from groom import unit
from .comb import cap, lane
from .cuts import CUTS
from .drape import drape
from .fringe import fringe
from .geometry import PI, Y, frame, heading, lengths, ramp, strands
from .mesh import COMB, WAVER, Sheet
from .sections import Border, gather, pair, section
from .tails import tie, tuft
from .texture import PLAIT, ROPE, SOLID, TWIST


def plait(g, path, width, *, hint, chest=0., closed=False, anchors=None, pace=8.):
    """Lead three flat strands over and under each other along a path."""
    total = lengths(path)[-1]
    waves = total / (width * 2.9)
    rows = int(waves * pace) + 2
    t = np.linspace(0, 1, rows)
    line = strands(path, rows)
    side, front = frame(line, hint)
    size = width * (np.ones(rows) if closed else ramp(-.10, .06, t) * (1 - .42 * ramp(.35, 1, t)))
    for k in range(3):
        a = 2 * PI * (waves * t + k / 3)
        across, over = np.sin(a) * .52, np.sin(2 * a) * .25
        lock = line + (across * size)[:, None] * side + (over * size)[:, None] * front
        light = .74 + .26 * ramp(-.2, .12, over)
        g.rope(lock, size * .33, 6, flat=.72, hint=side[0], light=light[:, None], chest=chest,
               anchors=line if anchors is None else np.broadcast_to(anchors, line.shape))
    return line


def bound(g, knots, width, *, hint, chest=0., tips=46.):
    """Plait a hank, bind its end and let the tips fall out of the tie."""
    knots = np.asarray(knots, dtype=float)
    path = g.skull.torso.clear(strands(knots, 90), width * .6 + 6, -1 if chest else 1)
    line = plait(g, path, width, hint=hint, chest=chest, anchors=knots[0])
    end, fall = line[-1], unit(line[-1] - line[-4])
    tie(g, end, fall, width * .30, thick=2.6, chest=chest)
    tuft(g, end, fall, width * .42, tips, chest)


def twinbraids(g):
    for side, pole in pair(g, [.62, -.36, .68], via=[.52, .46, .72]):
        root = g.skull.surface(pole, 5.)
        knots = [[76, -74, 50], [94, -112, 14], [98, -164, -48], [94, -232, -104], [88, -300, -132]]
        bound(g, np.vstack((root, np.multiply(knots, [side, 1, 1]))), 19., hint=[side * .4, 0, -1.], chest=1.)


def sidebraid(g):
    """Sweep all hair behind one ear and lay a single thick plait over the shoulder."""
    pole = unit(np.array([.60, -.36, .70]))
    gather(g, pole, via=[.22, .46, .86], lift=(1.8, 8.))
    knots = [g.skull.surface(pole, 6.), [78, -72, 52], [98, -112, 14], [102, -170, -54], [96, -244, -112], [86, -318, -138]]
    bound(g, knots, 26., hint=[.4, 0, -1.], chest=1., tips=58.)


def backbraid(g):
    """Plait all hair down the back and let a soft fringe cross the forehead."""
    pole = unit(np.array([0, -.40, .92]))
    gather(g, pole, via=[0, .36, .93], lift=(1.8, 9.))
    sheet = fringe(g.skull, 20, .78, .42, lift=10., back=.50, drop=26., root=0.)
    g.cover(sheet, 14, 26, panels=5, tip=22, ragged=.10)
    g.locks(sheet, 10, size=(14, 26), tip=24, drift=4, reach=(.88, 1.03))
    g.wisps(sheet, 12, drift=5)
    g.mirror()
    knots = [g.skull.surface(pole, 5.), [0, -84, 108], [0, -130, 114], [0, -210, 124], [0, -300, 132], [0, -392, 130]]
    bound(g, knots, 27., hint=[1., 0, 0], tips=52.)


def crown(g):
    """Lay a plait around the head like a wreath."""
    cap(g, lambda p: 3.5 + 0 * p[..., 0], lambda p, t: np.clip((1 - t) / .05, 0, 1), combed=True)
    turn = np.linspace(-PI, PI, 200)
    ray = heading(turn, 1.02 - .10 * np.cos(turn))
    path = g.skull.surface(ray, 9.)
    plait(g, path, 25., hint=Y, closed=True, pace=8.)


def cells(g, poles, *, lift=(1.4, 3.2), gap=.006, light=.86, size=13):
    """Part the scalp between neighbouring roots and comb every cell towards its own."""
    border = Border(g.skull, sideburn=.3)
    for i, pole in enumerate(poles):
        near = [other for j, other in enumerate(poles) if j != i and other @ pole > .5]
        g.crop(section(g.skull, border, pole, near, lift=lift, gap=gap, columns=25, rows=7), 3, size, combed=True, light=light)


def roots(g, count, *, trim=.95):
    """Spread roots evenly over one half of the scalp and mirror them, which leaves a parting along the middle."""
    border = Border(g.skull, sideburn=.1)
    k = np.arange(5000) + .5
    y, a = 1 - 2 * k / len(k), k * 2.39996323
    rays = np.stack((abs(np.sin(a)) * np.sqrt(1 - y * y), y, -np.cos(a) * np.sqrt(1 - y * y)), axis=-1)
    turn, angle = border.polar(rays)
    rays = rays[angle < trim * np.interp(turn, border.turn, border.reach)]
    centers = rays[np.linspace(0, len(rays) - 1, count // 2).round().astype(int)]
    for _ in range(40):
        near = np.argmax(rays @ centers.T, axis=1)
        centers = unit(np.stack([rays[near == i].mean(axis=0) for i in range(len(centers))]))
    return np.concatenate((centers, centers * [-1, 1, 1]))


def hanging(g, name, width, tiers):
    """Hang thin plaits from parted roots. Each tier is given as (extra lift, distance to the parting, count)."""
    cut, poles, cords = CUTS[name], [], []
    for lift, first, count in tiers:
        for side in (-1, 1):
            for (a, b), forward in (((0., cut.split), True), ((cut.split, 1.), False)) if cut.split else (((0., 1.), False),):
                sheet = drape(g.skull, cut, side, g.rng, lift=lift, span=(a, b), forward=forward)
                number = max(1, round(count * (b - a)))
                for k in range(number):
                    u = np.full(60, (k + .5) / number)
                    sway, late = g.rng.uniform(4, 9), g.rng.uniform(0, 6)
                    guide = sheet.at(np.linspace(0, 1, 60), u)[0]
                    start = np.interp(first * (1 - .25 * u[0]), lengths(guide), np.linspace(0, 1, 60))
                    t = np.linspace(start, g.rng.uniform(.93, 1.), 24)
                    line, _, anchor = sheet.at(t, u[:24] + .030 * np.sin(t * sway + late) * ramp(.2, .7, t))
                    pole = unit(line[0])
                    line[0] = g.skull.surface(pole, 1.)
                    line = strands(line[[0, 2, 3, *range(4, 24)]], 40)
                    anchor = np.stack([np.interp(np.linspace(0, 1, 40), np.linspace(0, 1, 24), anchor[:, i]) for i in range(3)], axis=-1)
                    poles.append(pole)
                    cords.append((line, anchor, float(forward)))
    cells(g, poles)
    for line, anchor, chest in cords:
        g.cord(line, width * g.rng.uniform(.88, 1.12), PLAIT, light=g.rng.uniform(.82, 1.), chest=chest, anchors=anchor)


def box(g):
    hanging(g, "box", 10., ((5., 20., 7), (1., 46., 10), (-3., 72., 11), (-6., 98., 11)))


def braidbob(g):
    hanging(g, "braidbob", 9.5, ((5., 20., 7), (1., 46., 10), (-3., 72., 11), (-6., 98., 11)))


def twists(g):
    """Short two-strand twists that rise from the scalp and fall away from the whorl."""
    cap(g, lambda p: 1.4 + 0 * p[..., 0], lambda p, t: np.clip((1 - t) / .05, 0, 1), light=.62)
    whorl = heading(PI, .35)
    for pole in roots(g, 156, trim=.97):
        flow = pole - whorl + g.rng.normal(0, .16, 3) + [0, -.16, 0]
        flow = unit(flow - pole * (flow @ pole))
        size, tall = g.rng.uniform(.46, .66), g.rng.uniform(.55, 1.5)
        rays = np.stack([unit(np.cos(size * k) * pole + np.sin(size * k) * flow) for k in (0, .06, .22, .5, .8, 1.)])
        line = strands(g.skull.surface(rays, np.array([0, 6., 9.5, 10., 9., 7.]) * tall), 24)
        g.cord(line, g.rng.uniform(8.4, 10.4), TWIST, flat=.85, light=g.rng.uniform(.80, 1.), anchors=np.broadcast_to(line[0], line.shape))


def bantu(g):
    """Wind every section into a small upright knot."""
    poles = roots(g, 18)
    cells(g, poles, lift=(1.4, 7.), light=.95, size=25)
    for pole in poles:
        normal = g.skull.normal(pole)
        side = unit(np.cross(normal, [0, 0, 1.] if abs(normal[2]) < .8 else Y))
        t = np.linspace(0, 1, 26)
        spin = 2 * PI * 2.6 * t + g.rng.uniform(0, 6)
        wide = 11.5 * (1 - t) ** .75
        ring = np.cos(spin)[:, None] * side + np.sin(spin)[:, None] * np.cross(normal, side)
        root = g.skull.surface(pole, 3.)
        g.rope(root + ring * wide[:, None] + normal * (21 * t ** 1.1)[:, None], 6.2 * (1 - .45 * t) * ramp(1.03, .94, t), 6,
               light=(.72 + .28 * t)[:, None], anchors=np.broadcast_to(root, (26, 3)))


def rows(g, count=11):
    """Work narrow plaits along the scalp. Each of them starts at the front hairline and ends at the nape."""
    border = Border(g.skull, sideburn=.3)
    along, lean = np.linspace(-.9, 2.4, 40), np.linspace(.01, 1.75, 200)
    inside = border.inside(lane(*np.meshgrid(lean, along, indexing="ij")))
    wide = np.where(inside.all(axis=0), lean[-1], lean[np.argmin(inside, axis=0)])
    turn = np.linspace(-1.9, 2.8, 600)

    def line(share, lift):
        side = lambda a: share * np.interp(a, along, wide)
        grown = turn[border.inside(lane(side(turn), turn))]
        a = np.linspace(grown[0], grown[-1], 26)
        return g.skull.surface(lane(side(a), a), lift)

    for k in range(count):
        low, mid, high = ((k + f) / count * 2 - 1 for f in (.04, .5, .96))
        for edge in (low, high):
            strip = np.stack([line(edge + (mid - edge) * f, 1.1 + 1.8 * f) for f in (0, .35, .7, 1.)])
            g.crop(Sheet(strip, normals=g.skull.normal(unit(strip))), 3, 22, combed=True, light=.86)
        stitch(g, strands(line(mid, 2.4), 120), 10.5)


def stitch(g, path, width):
    """Lay the visible lobes of a scalp plait alternately from both sides."""
    s = lengths(path)
    count = int(s[-1] / (width * .52))
    where = np.linspace(.01, .985, count) * (len(path) - 1)
    index = where.astype(int)
    p, along = path[index], unit(np.gradient(path, axis=0))[index]
    normal = g.skull.normal(unit(p))
    x, y = np.meshgrid(np.linspace(-1, 1, 3), np.linspace(-1, 1, 4))
    for i in range(count):
        flip = 1 if i % 2 else -1
        side = np.cross(normal[i], along[i]) * flip
        size = width * (1 - .35 * ramp(.8, 1, i / count))
        way, over = unit(along[i] * .80 - side * .60), unit(side * .80 + along[i] * .60)
        points = p[i] + side * size * .24 + (way * y[..., None] * size * .50) + over * (x * np.sqrt(1.05 - .8 * y * y))[..., None] * size * .27
        dome = (1 - .75 * x * x) * (1 - .45 * y * y)
        points = points + normal[i] * (size * (.34 * dome - .07 * y))[..., None]
        bent = unit(normal[i] + over * x[..., None] * .7 + way * y[..., None] * .35)
        tex = np.stack((g.band(SOLID, x, size * .8 / 34.), .1 + .1 * y + g.rng.random() * (ROPE - .3)), axis=-1)
        strand = np.stack((g.rng.random() + x * size * .3 / COMB, .1 + y * size / WAVER), axis=-1)
        g.grid(points, bent, tex, strand, light=(.80 + .20 * dome) * (.92 + .08 * y))


STYLES = dict(backbraid=backbraid, twinbraids=twinbraids, sidebraid=sidebraid, crown=crown, box=box, braidbob=braidbob, twists=twists, bantu=bantu,
              rows=rows)

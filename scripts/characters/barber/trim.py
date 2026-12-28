"""Tools of the barber. Places on the chart of the face are pairs of turn and rise in degrees."""

import numpy as np
from scipy.ndimage import gaussian_filter1d, map_coordinates

from groom import unit
from salon.braids import plait
from salon.geometry import PI, X, Y, dot, lengths, ramp, spline, strands
from salon.mesh import Groom, Sheet
from salon.tails import tie, tuft
from salon.texture import WISP

CHIN = np.array([0., -4.])
# Heights above the skin in millimetres. No face shape lifts the skin through both the closed layer and the rows of hair.
CLOSED, ROWS = .5, 1.2


def both(line):
    """Extend a line from the middle of the face over the right half to both sides."""
    line = np.asarray(line, dtype=float)
    mirrored = line[::-1].copy()
    mirrored[:, 0] *= -1
    return np.concatenate((mirrored, line[line[:, 0] > 0]))


def sides(*lines):
    """Repeat lines of the right half on the left one."""
    for side in (-1, 1):
        yield [np.asarray(line, dtype=float) * ([side, 1, 1] if len(line[0]) == 3 else [side, 1]) for line in lines]


def fade(x, width):
    """Rise from zero at an edge to one. Without a width the edge stays sharp."""
    return ramp(0, width, x) if width else 1.


def relax(paths, reach):
    """Round the bends of strands over a number of rows. Their ends stay in place."""
    wide = np.pad(paths, ((4 * reach, 4 * reach), (0, 0), (0, 0)), mode="reflect", reflect_type="odd")
    return gaussian_filter1d(wide, reach, axis=0)[4 * reach:-4 * reach]


class Barber(Groom):
    fineness = 2.8

    def __init__(self, face, seed):
        super().__init__(face, seed)
        self.face = face

    def grid(self, points, normals, *args, stand=0., **options):
        """Beard hair stands off the skin and shines less. Light scatters through it, so its underside is not black."""
        up = .45 * ramp(.1, -.9, unit(normals)[..., 1:2]) * Y
        super().grid(points, unit(normals) + up, *args, stand=max(stand, .3), **options)

    def drift(self, u, waves):
        """Vary smoothly between about -1 and 1 from strand to strand."""
        return spline(self.rng.uniform(-1, 1, (waves, 1)), u)[:, 0]

    def patch(self, *lines, rows=24, columns=64):
        """Span the skin between lines, from the roots to the tips. Every line runs across all strands."""
        u, t = np.linspace(0, 1, columns), np.linspace(0, 1, rows)
        places = spline(np.stack([spline(line, u) for line in lines]), t)
        points, normals = self.face.at(places)
        return Sheet(points, np.concatenate((places, 0 * places[..., :1]), axis=-1), normals)

    def hang(self, root, edge, tips, *, low=1., swell=8., belly=0., wave=0., rows=40, columns=48):
        """Comb hair from its root line over an edge of the face and let it hang to its tips.

        The tips are millimetres to the right, down and back from the chin. The hair starts at the low height above
        the skin. Swell and belly lift it at the edge and halfway down. A wave bends every strand at its own height."""
        u, t = np.linspace(0, 1, columns), np.linspace(0, 1, 5)[:, None]
        start, end = spline(root, u), spline(edge, u)
        points, normals = self.face.at(start + (end - start) * t[..., None])
        height = low + (swell - low) * ramp(0, 1.15, t) * ramp(1, .55, abs(2 * u - 1))
        over = points + normals * height[..., None]
        last = self.face.at(CHIN[None])[0] + spline(tips, u) * [1, -1, 1]
        outward = unit((over[-1] - [0, 0, -40]) * [1, 0, 1])
        paths = relax(strands(np.concatenate((over, ((over[-1] + last) / 2 + outward * belly)[None], last[None])), rows), 3)
        s, rim = lengths(paths), lengths(over)[-1]
        if wave:
            turn, grow = 2 * PI * s / 58 + 3.2 * self.drift(u, 11), wave * ramp(0, 70, s - rim)
            paths = paths + outward * (grow * np.sin(turn))[..., None] + X * (1.6 * grow * np.cos(turn))[..., None]
        share = np.clip(s / rim, 0, 1)[..., None]
        return Sheet(paths, np.concatenate((start + (end - start) * share, 0 * share), axis=-1))

    @staticmethod
    def clearance(sheet, rows, columns, steps=4):
        """Measure how far the skin stands out between the points of a coarse grid."""
        t, u = (np.linspace(0, 1, (n - 1) * steps + 1) for n in (rows, columns))
        skin, normals, _ = sheet.at(*np.meshgrid(t, u, indexing="ij"))
        corner = skin[::steps, ::steps, None, None]
        a, b = np.meshgrid(np.arange(steps) / steps, np.arange(steps) / steps, indexing="ij")
        a, b = a[..., None], b[..., None]
        first, right, down, last = corner[:-1, :-1], corner[:-1, 1:], corner[1:, :-1], corner[1:, 1:]
        flat = np.where(a + b <= 1, first + b * (right - first) + a * (down - first),
                        last + (1 - b) * (down - last) + (1 - a) * (right - last))
        cells = lambda data: data[:-1, :-1].reshape(rows - 1, steps, columns - 1, steps, 3).swapaxes(1, 2)
        gap = dot(cells(skin) - flat, cells(normals)).max(axis=(2, 3, 4))
        gap = np.pad(gap, 1)
        return np.maximum(np.maximum(gap[:-1, :-1], gap[:-1, 1:]), np.maximum(gap[1:, :-1], gap[1:, 1:]))

    def stubble(self, sheet, *, top=.16, bottom=.14, ends=(0., 0.), rows=14, columns=44, light=1., full=1., lift=CLOSED):
        """Close the skin below a beard with short hairs. They get rarer and sink to the skin towards its edges."""
        t, u = np.linspace(0, 1, rows)[:, None], np.linspace(0, 1, columns)
        cover = fade(t, top) * fade(1 - t, bottom) * fade(u, ends[0]) * fade(1 - u, ends[1])
        self.crop(sheet, rows, columns, density=np.broadcast_to(cover * full, (rows, columns)), light=light,
                  relief=.3 + (lift - .3) * cover + self.clearance(sheet, rows, columns))

    def shingles(self, sheet, length, pile, *, start=.05, columns=44, ends=(0., 0.), light=1.):
        """Close the beard with rows of hair. They overlap by half, so the thin tips never show the roots below them.

        All rows share the same bumps, or they would cut through each other."""
        t, u = np.linspace(0, 1, 4)[:, None], np.linspace(0, 1, columns)
        tall = np.interp(u, np.linspace(0, 1, sheet.paths.shape[1]), lengths(sheet.paths)[-1])
        count = max(2, int(np.ceil((1 - start) * tall.mean() / (.5 * length))))
        bulge = self.clearance(sheet, count + 1, columns)
        rough, shift = 1 + .2 * self.drift(u, 13), .25 * self.drift(u, 23)
        for k in range(count):
            long = np.minimum(length * (1 + .3 * self.drift(u, 17)) / tall, .8)
            root = start + (1 - k / (count - 1)) * (1 - start - long) + long * (.12 * self.drift(u, 23) + (shift if k < count - 1 else 0))
            left, right = .8 * self.rng.random(2) * ends
            down, across = root + t * long, np.broadcast_to(left + u * (1 - left - right), (len(t), columns))
            points, normals, places = sheet.at(down, across)
            low = ROWS if k == count - 1 else pile - min(.3, pile - ROWS)
            height = (low + (pile - low) * t ** .8) * rough
            height = height + map_coordinates(bulge, (down * count, across * (columns - 1)), order=1, mode="nearest")
            points = points + normals * height[..., None]
            self.cover(Sheet(points, places, normals), 3, columns, panels=max(2, columns // 5), tip=.55 * length, root=.9, bundles=26,
                       strength=.05, relief=.1, ragged=.4, mold=.2, stand=.6, light=light)

    def tufts(self, sheet, count, length, pile, *, size=(2.4, 5.), rear=(.2, 1.4), start=(.08, .95), light=1., **options):
        """Scatter soft bundles of hair on top of the rows."""
        tall = lengths(sheet.paths)[-1].mean()
        options = dict(columns=2, depth=0., lift=(0, .3 * pile), drift=.5, tip=.5 * length, reach=(1., 1.), limits=WISP, slant=2.5,
                       span=.6, curl=.2) | options
        top = Sheet(sheet.paths + 1.2 * pile * sheet.normals, sheet.anchors, sheet.normals)
        self.locks(top, count, 4, length=(.8 * length / tall, 1.25 * length / tall), size=size, rear=rear, start=start,
                   light=light, **options)

    def hairs(self, sheet, count, length, pile, *, rear=(.5, 3.), **options):
        """Scatter single hairs. Their tips stand off the beard."""
        options = dict(lift=(0, .7 * pile), drift=1., span=.16, size=(.9, 2.)) | options
        self.tufts(sheet, count, .92 * length, pile, rear=rear, **options)

    def coat(self, sheet, length, *, pile=2., tufts=170, hairs=130, columns=44, start=.05, ends=(0., 0.), loose=.12, light=1., **edges):
        """Cover a patch of skin with hair of one length and thickness in millimetres."""
        self.stubble(sheet, columns=columns, ends=ends, light=light, **edges)
        self.shingles(sheet, length, pile, start=start, columns=columns, ends=ends, light=light)
        self.tufts(sheet, tufts, length, pile, rear=(0, loose * length), light=light)
        self.hairs(sheet, hairs, length, pile, rear=(0, 1.6 * loose * length), light=light)

    def brush(self, *lines, length=11., pile=2.4, tufts=36, hairs=24, light=1., **edges):
        """Comb a moustache down from the nose. The lines span its right half."""
        for half in sides(*lines):
            sheet = self.patch(*half, rows=14, columns=24)
            self.coat(sheet, length, pile=pile, tufts=tufts, hairs=hairs, columns=16, light=light,
                      **dict(top=.3, bottom=.4, ends=(0., .1), start=.1, rows=8) | edges)

    def trail(self, knots, rows):
        """Follow one strand over the skin. Every knot adds its height above the skin in millimetres."""
        path = spline(knots, np.linspace(0, 1, rows))
        points, normals = self.face.at(path[:, :2])
        return points + normals * path[:, 2:], normals, path * [1, 1, 0]

    def wing(self, knots, tall, deep, *, rows=22, locks=10, hairs=16, light=1.):
        """Wax a moustache sideways into a tip. The knots follow its middle, tall and deep give half its size."""
        t = np.linspace(0, 1, rows)
        size, depth = (spline(np.asarray(k, dtype=float)[:, None], t)[:, 0] for k in (tall, deep))
        for half, in sides(knots):
            path, normals, places = self.trail(half, rows)
            self.rope(path, size, 8, flat=(depth / size)[:, None, None], hint=[0, 1, 0], light=light * .92, anchors=places)
            sheet = self.front(path, normals, places, size, depth)
            self.locks(sheet, locks, 9, columns=3, size=(4., 8.), depth=.2, lift=(.1, .8), start=(0, .45), tip=9., drift=1.2,
                       emerge=.6, limits=WISP, curl=.1, light=light)
            self.locks(sheet, hairs, 7, columns=2, size=(.9, 2.2), depth=0., lift=(.3, 1.2), start=(0, .6), reach=(.55, 1.),
                       drift=2.5, tip=9., span=.16, limits=WISP, light=light)

    @staticmethod
    def front(path, normals, places, size, depth, columns=9):
        """Cover the visible half of a waxed moustache with strands along its middle."""
        a = np.linspace(-1.3, 1.3, columns)
        across = unit(np.cross(np.gradient(path, axis=0), normals))
        ring = across[:, None] * (np.sin(a) * size[:, None])[..., None] + normals[:, None] * (np.cos(a) * depth[:, None])[..., None]
        return Sheet(path[:, None] + ring, np.broadcast_to(places[:, None], ring.shape), ring)

    def braid(self, knots, width, *, tips=30., chest=0.):
        """Plait hair below the chin and bind it. The knots are millimetres to the right, down and back from the chin."""
        first = len(self.parts)
        path = strands(self.face.at(CHIN[None])[0] + np.asarray(knots, dtype=float) * [1, -1, 1], 60)
        line = plait(self, path, width, hint=X, chest=chest)
        fall = unit(line[-1] - line[-4])
        tie(self, line[-1], fall, .3 * width, thick=1.7, chest=chest)
        tuft(self, line[-1], fall, .42 * width, tips, chest)
        self.parts[first:] = [(*mesh, np.broadcast_to([*CHIN, 0.], places.shape), rest) for *mesh, places, rest in self.parts[first:]]

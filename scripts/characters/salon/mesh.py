"""Combed sheets, locks, crops and ropes share one skinned mesh with two texture layers."""

from types import SimpleNamespace

import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates, spline_filter1d

from groom import unit
from .geometry import X, dot, frame, lengths, ramp
from .texture import BALD, COILS, CROP, CURL, LOCK, PATCH, REPEAT, ROPE, SHEET, SOLID, TIPS, WISP

# Fibre noise in the shader repeats per unit of this length across the strands and wavers along them.
COMB = 520.
WAVER = 420.
# Clipped hair has no long fibres. The noise of the shader is neutral at this coordinate.
CLIPPED = (.5066, .01786)


def orient(normals, points):
    """Turn a whole grid of normals away from the axis through skull and neck."""
    center = np.stack((0 * points[..., 0], np.minimum(points[..., 1], 0) * .92, 0 * points[..., 2] + 8), axis=-1)
    return -normals if np.sum(normals * (points - center)) < 0 else normals


def shade(paths, closed=False):
    """Average the surface normals of a combed grid. A closed grid repeats its first column at the end.

    A grid folds over where its strands cross. The normals there stay on the side of their neighbours."""
    ring = np.concatenate((paths[:, -3:-1], paths, paths[:, 1:3]), axis=1) if closed else paths
    n = orient(np.cross(np.gradient(ring, axis=1), np.gradient(ring, axis=0)), ring)
    n = np.where(np.linalg.norm(n, axis=-1, keepdims=True) < 1e-6, 1e-4 * ring, n)
    n = n * np.where(dot(n, gaussian_filter(n, (1.5, 1.5, 0), mode="nearest")) < 0, -1, 1)
    return unit(n[:, 2:-2] if closed else n)


def pace(paths, rows, tip):
    """Spend rows where strands bend and keep the last ones for the thinning tips."""
    middle = paths.mean(axis=1)
    steps = np.diff(middle, axis=0)
    size = np.linalg.norm(steps, axis=1)
    turn = np.arccos(np.clip((unit(steps[1:]) * unit(steps[:-1])).sum(axis=1), -1, 1))
    turn = np.concatenate((turn[:1], turn)) + 1e-4
    cost = np.concatenate(([0], np.cumsum(.6 * size / size.sum() + .4 * turn / turn.sum())))
    share = min(.45, tip / size.sum())
    t = np.interp(np.linspace(0, cost[-1], rows - 1)[:-1], cost, np.linspace(0, 1, len(cost)))
    return np.concatenate((t * (1 - share) / max(t[-1], 1e-9), [1 - .45 * share, 1])), share


def fray(t, tip, size, root=0.):
    """Place strands of a length in the atlas. They thin out from the tip on and, for loose roots, up to the root."""
    solid = size * tip / WAVER
    if root:
        return np.interp(t, [0, root, .5, tip, 1], [.995, TIPS, max(.01, TIPS - .5 * solid), TIPS, .995])
    return np.interp(t, [0, tip, 1], [max(.01, TIPS - solid), TIPS, .995])


class Sheet:
    """Neighbouring strands in columns, from root to tip in rows. Sampling between them stays smooth.

    The steps are the rows of the cover. Locks bend at the same places, so they never cross the cover."""

    def __init__(self, paths, anchors=None, normals=None):
        self.paths = paths
        self.steps = None
        self.normals = shade(paths) if normals is None else normals
        self.anchors = paths if anchors is None else anchors
        data = np.concatenate((self.paths, self.normals, self.anchors), axis=-1)
        for axis in (0, 1):
            data = spline_filter1d(data, order=3, axis=axis, mode="nearest")
        self.data = data

    def follow(self, other):
        """Bend at the same places as a longer sheet below, measured along the strands."""
        steps = other.steps * lengths(other.paths.mean(axis=1))[-1] / lengths(self.paths.mean(axis=1))[-1]
        self.steps = np.append(steps[steps < .97], 1.)
        return self

    def at(self, t, u):
        """Return points, normals and anchors at fractions along and across the strands."""
        rows, columns = self.data.shape[:2]
        where = np.clip(t, 0, 1) * (rows - 1), np.clip(u, 0, 1) * (columns - 1)
        out = np.stack([map_coordinates(self.data[..., k], where, order=3, mode="nearest", prefilter=False)
                        for k in range(9)], axis=-1)
        return out[..., :3], unit(out[..., 3:6]), out[..., 6:]


class Groom:
    # Above one, the drawn fibres are finer than those of long hair.
    fineness = 1.

    def __init__(self, skull, seed):
        self.skull = skull
        self.rng = np.random.default_rng(seed)
        self.parts = []
        self.count = 0

    def grid(self, points, normals, uv, strand, *, light=1., anchors=None, chest=0., stand=0., ground=None):
        """Store a surface. The length of the strand direction keeps how much light reaches it.

        Clipped hair stands on the scalp, so its strands point more along the normal than over the surface.
        Strands shine along the ground they were combed over, even where their roots rise from it."""
        rows, cols = points.shape[:2]
        flow = unit(unit(np.gradient(points if ground is None else ground, axis=0)) * (1 - stand) + unit(normals) * stand)
        flow = flow * np.broadcast_to(np.asarray(light, dtype=float), points.shape[:2])[..., None].clip(.04, 1)
        indices = np.arange(rows * cols).reshape(rows, cols)[:-1, :-1] + self.count
        faces = (indices.ravel()[:, None] + [0, 1, cols, 1, cols + 1, cols]).reshape(-1, 3)
        if np.sum(np.cross(np.diff(points, axis=1)[:-1], np.diff(points, axis=0)[:, :-1])
                  * normals[:-1, :-1]) < 0:
            faces = faces[:, [1, 0, 2]]
        rest = np.broadcast_to(np.asarray(chest, dtype=float), points.shape[:2])[..., None]
        attrs = (points, unit(normals), flow, uv, strand, points if anchors is None else anchors, rest)
        self.parts.append((faces, *[a.reshape(-1, a.shape[-1]) for a in attrs]))
        self.count += rows * cols

    def band(self, limits, x, span):
        """Pick a random window of the atlas that keeps the strands at their real width."""
        a, b = limits
        size = min(1., span) * (b - a)
        return a + self.rng.random() * (b - a - size) + (x * .5 + .5) * size

    def tone(self, t, u, bundles, strength):
        """Let bundles of strands catch a little more or less light, drifting slowly along their length."""
        out = np.ones(np.broadcast_shapes(t.shape, u.shape))
        for size, share in ((bundles, .6), (bundles * 2.7, .4)):
            knots = self.rng.normal(size=int(size) + 4)
            x = u * size + .5 * np.sin(t * self.rng.uniform(2, 4) + self.rng.uniform(0, 6.28)) + 1
            i = x.astype(int).clip(0, len(knots) - 2)
            f = ramp(0, 1, x - i)
            out -= strength * share * np.tanh(abs(knots[i] * (1 - f) + knots[i + 1] * f))
        return out

    def cover(self, sheet, rows, columns, *, panels=6, tip=10., ragged=.03, light=1., root=.84, bundles=14,
              strength=.22, relief=1.2, chest=0., stand=0., mold=.8, soft=0.):
        """Close the outer surface with panels that share their edges, so no gap shows the scalp.

        Mold tells how much the relief and the slope of the surface bend the normals of the sheet.
        Soft roots thin out over this length. They hide where a sheet starts on top of other hair."""
        sheet.steps, share = pace(sheet.paths, rows, tip)
        size = lengths(sheet.paths.mean(axis=1))[-1]
        rare = soft / size
        if soft:
            sheet.steps = np.sort(np.append(sheet.steps, rare))
            rows += 1
        t = sheet.steps[:, None]
        cuts = np.unique(np.round(np.linspace(0, columns - 1, panels + 1)).astype(int))
        u = np.linspace(0, 1, columns)
        short = ragged * abs(self.tone(t[:1], u[None], columns * .4, 1.) - 1)
        tone = self.tone(t, u[None], bundles, strength)
        p, n, anchor = sheet.at(t * (1 - short * ramp(.45, 1, t)), np.broadcast_to(u, (rows, columns)))
        p = p + n * (relief * 4 * (tone - 1) * ramp(0, .2, t))[..., None]
        n = unit(n + mold * shade(p))
        light = light * tone * (root + (1 - root) * ramp(0, .25, t))
        v = fray(t, 1 - share, size, rare)
        for a, b in zip(cuts, cuts[1:]):
            part = slice(a, b + 1)
            wide = self.fineness * np.linalg.norm(np.diff(p[:, part], axis=1), axis=-1).sum(axis=1).mean()
            x = np.linspace(-1, 1, b + 1 - a)
            tex = np.stack(np.broadcast_arrays(self.band(SHEET, x, wide / 40.), v), axis=-1)
            strand = np.stack(np.broadcast_arrays(self.rng.random() + x * .5 * wide / COMB, t * size / WAVER), axis=-1)
            self.grid(p[:, part], n[:, part], tex, strand, light=light[:, part], anchors=anchor[:, part], chest=chest,
                      stand=stand)

    def locks(self, sheet, count, rows=None, *, columns=5, size=(16., 30.), depth=1.6, lift=(1., 3.5), tip=14.,
              reach=(.9, 1.), start=(0., .25), light=1., drift=5., emerge=0., chest=0., limits=LOCK, span=1., length=None,
              slant=0., rear=(0., 0.), stand=0., curl=.35, arch=.75, hidden=(0., 0.)):
        """Lay separate locks with soft edges over a sheet. Each wanders a little off the comb direction.

        Without a number of rows they follow the cover below them.
        A length turns them into short tufts anywhere on the sheet, which may slant and rear up at the tip.
        The span is the share of the atlas band on one lock. A small one shows few, but thicker hairs.
        The curl turns the normals outwards at both sides, which makes a lock look round.
        The arch brings both sides down to the sheet, so that no gap shows below a lock seen from the side.
        Another layer may hide a share of the sheet, given across the strands. Locks start at its edge.
        Curls bring their own strands in the atlas, so the straight fibre noise of the shader is left out."""
        x = np.linspace(-1, 1, columns)
        steady = pace(sheet.paths, rows, tip)[0] if rows else sheet.steps
        breadth = np.linalg.norm(np.diff(sheet.paths, axis=1), axis=-1).sum(axis=1)
        for k in range(count):
            center = (k + .5 + self.rng.uniform(-.45, .45)) / count
            a, b = self.rng.uniform(*start), self.rng.uniform(*reach)
            a = max(a, np.interp(center, np.linspace(0, 1, len(hidden)), hidden) - .1)
            if a > b - .1:
                continue
            if length:
                b, end = a + self.rng.uniform(*length), self.rng.uniform(.94, 1.)
                a, b = (a, b) if b < end else (max(0., a + end - b), end)
            line = a + (b - a) * steady
            if not rows:
                line = np.concatenate(([a], steady[(steady > a + .02) & (steady < b - .02)], [b]))
            t = (line - a) / (b - a)
            total = lengths(sheet.at(line, np.full(len(t), center))[0])[-1]
            across = np.interp(line, np.linspace(0, 1, len(breadth)), breadth)
            half = .5 * self.rng.uniform(*size) / np.maximum(across, 40.)
            phase = self.rng.uniform(0, 6.28)
            wander = drift * np.sin(t * self.rng.uniform(1.5, 4) + phase) * ramp(0, .5, t)
            path = center + (wander + self.rng.normal(0, 1) * slant * t) / np.maximum(across, 60.)
            u = path[:, None] + x * (half * (1 - .5 * ramp(.5, 1, t)))[:, None]
            p, n, anchor = sheet.at(np.broadcast_to(line[:, None], u.shape), u)
            side = unit(np.gradient(p, axis=1))
            rise = self.rng.uniform(*lift) * ramp(-.05, .3, t)[:, None] * (1 - arch * x * x) + depth * (1 - x * x)
            rise = rise - emerge * ramp(.45, 0, t)[:, None] + self.rng.uniform(*rear) * t[:, None] ** 1.6
            ground, p = p, p + n * rise[..., None]
            wide = self.fineness * np.linalg.norm(np.diff(p, axis=1), axis=-1).sum(axis=1).mean()
            v = fray(t, 1 - min(.4, tip / total), total, .2 if a else 0.)
            tex = np.stack(np.broadcast_arrays(self.band(limits, x * self.rng.choice((-1, 1)), span), v[:, None]), axis=-1)
            strand = np.stack(np.broadcast_arrays(self.rng.random() + x * .5 * wide / COMB, t[:, None] * total / WAVER),
                              axis=-1)
            if limits is CURL:
                strand = np.broadcast_to(CLIPPED, strand.shape)
            shine = light * self.rng.uniform(.86, 1.) * (.84 + .16 * ramp(0, .2, line))[:, None] * (1 - .12 * x * x)
            self.grid(p, n + side * x[:, None] * curl, tex, strand, light=shine, anchors=anchor, chest=chest,
                      stand=stand, ground=ground)

    def wisps(self, sheet, count, rows=None, **options):
        """Break up the outline with narrow strands that leave the comb direction."""
        options = dict(columns=2, size=(3., 8.), depth=0., lift=(1.5, 5.), reach=(.6, 1.02), start=(0., .5),
                       drift=9., tip=24., limits=WISP, arch=0.) | options
        self.locks(sheet, count, rows, **options)

    def crop(self, sheet, rows, columns, *, density=1., light=1., combed=False, curly=False, relief=0.):
        """Lay short clipped hair or combed roots on the scalp and thin it out by density.

        Curly hair leaves out the strand coordinate, which makes the shader draw fine coils."""
        t, u = np.meshgrid(np.linspace(0, 1, rows), np.linspace(0, 1, columns), indexing="ij")
        p, n, anchors = sheet.at(t, u)
        if np.any(relief):
            p = p + n * np.broadcast_to(relief, t.shape)[..., None]
            n = unit(n + shade(p))
        along = lengths(p)
        across = np.cumsum(np.linalg.norm(np.diff(p, axis=1, prepend=p[:, :1]), axis=-1), axis=1)
        cover = np.broadcast_to(np.asarray(density(p) if callable(density) else density, dtype=float), t.shape)
        limits, scale = (SHEET, 45.) if combed else (CROP, 80.)
        wide = np.broadcast_to(across[len(across) * 2 // 3], t.shape)
        fold = abs((wide / scale + 1) % 2 - 1)
        tall = .01 + .47 * abs((along / 160. + 1) % 2 - 1)
        jitter = .03 * (4 * abs((along / 45. + .25) % 1 - .5) - 1) * ramp(1, .85, cover) * ramp(0, .15, cover)
        fading = TIPS + (.995 - TIPS) * (1 - cover) if combed else .5 + (BALD + .02 - .5) * (1 - cover) + jitter
        v = np.where(cover < 1, fading, tall)
        tex = np.stack((limits[0] + (limits[1] - limits[0]) * fold, v), axis=-1)
        strand = np.broadcast_to((0., 0.) if curly else CLIPPED, (*t.shape, 2))
        if combed:
            strand = np.stack((wide / COMB, along / WAVER), axis=-1)
        self.grid(p, n, tex, strand, light=light, anchors=anchors, stand=0. if combed else .72)

    def frizz(self, sheet, count, size, *, light=1., reach=(0., 1.), chest=0.):
        """Let small patches of loose coils stand on a surface, so that its outline dissolves."""
        t, u = self.rng.uniform(*reach, count), self.rng.random(count)
        p, n, anchor = sheet.at(t, u)
        side = unit(np.cross(n, self.rng.normal(size=n.shape)))
        lean = unit(n + .35 * self.rng.normal(size=n.shape))
        tall = size * self.rng.uniform(.7, 1.3, count)[:, None]
        x, y = np.array([-.5, .5, -.5, .5]), np.array([-.12, -.12, 1., 1.])
        points = p[:, None] + side[:, None] * (x[:, None] * tall[:, None] * .62) + lean[:, None] * (y[:, None] * tall[:, None])
        tex = np.stack((COILS[0] + (COILS[1] - COILS[0]) * (x + .5), PATCH[1] - (PATCH[1] - PATCH[0]) * (y + .12) / 1.12), axis=-1)
        faces = (np.arange(count)[:, None] * 4 + [0, 1, 2, 1, 3, 2]).reshape(-1, 3) + self.count
        normal = np.broadcast_to(unit(n + .4 * lean)[:, None], points.shape)
        attrs = (points, normal, normal * light, np.broadcast_to(tex, (count, 4, 2)), np.zeros((count, 4, 2)),
                 np.broadcast_to(anchor[:, None], points.shape), np.full((count, 4, 1), chest))
        self.parts.append((faces, *[a.reshape(-1, a.shape[-1]) for a in attrs]))
        self.count += count * 4

    def rope(self, path, radius, sides=6, *, flat=1., twist=0., hint=X, light=1., chest=0., anchors=None, gap=0.):
        """Sweep a tapered round or elliptical lock along a path. A twist turns the whole ellipse."""
        u, v = frame(path, hint)
        turn = np.linspace(0, twist, len(path))[:, None]
        u, v = u * np.cos(turn) + v * np.sin(turn), v * np.cos(turn) - u * np.sin(turn)
        a = np.broadcast_to(np.linspace(0, 2 * np.pi, sides + 1), (len(path), sides + 1))
        side, front = u[:, None] * np.cos(a)[..., None], v[:, None] * np.sin(a)[..., None]
        size = np.broadcast_to(np.asarray(radius, dtype=float), len(path))[:, None, None]
        p = path[:, None] + (side + flat * front) * size
        x = np.linspace(-1, 1, sides + 1)
        around = self.fineness * 2 * np.pi * float(np.mean(radius))
        s = lengths(path)[:, None]
        tex = np.stack(np.broadcast_arrays(self.band(SOLID, x, around / 34.), .01 + (ROPE - .02) * abs((s / 120. + 1) % 2 - 1)), axis=-1)
        strand = np.stack(np.broadcast_arrays(self.rng.random() + x * .5 * around / COMB, s / WAVER), axis=-1)
        if anchors is not None:
            anchors = np.broadcast_to(anchors[:, None], p.shape)
        self.grid(p, flat * side + front, tex, strand, light=light, anchors=anchors, chest=chest)

    def cord(self, path, width, pattern, *, flat=.6, light=1., chest=0., anchors=None):
        """Draw a thin plait or twist as a flat tube. Its pattern repeats, so each repeat gets its own piece.

        Bent pieces get more rows than straight ones."""
        s = lengths(path)
        bend = np.concatenate(([0], np.cumsum(np.linalg.norm(np.diff(unit(np.gradient(path, axis=0)), axis=0), axis=1))))
        size = width * 5.8
        count = max(1, int(np.ceil(s[-1] / size)))
        a = np.linspace(-np.pi, np.pi, 5)
        side, front = frame(path, X)
        for k in range(count):
            first, last = k * size, min((k + 1) * size, s[-1])
            line = np.linspace(first, last, 2 + min(5, int(np.interp(last, s, bend) / .22 - np.interp(first, s, bend) / .22)))
            if last == s[-1]:
                line = np.concatenate((line[:-1][line[:-1] < last - width], [last - .6 * width, last]))
            pick = lambda data: np.stack([np.interp(line, s, data[:, i]) for i in range(3)], axis=-1)
            p, u, v = pick(path), unit(pick(side)), unit(pick(front))
            thin = .5 * width * (1 - .30 * ramp(.55, 1, line / s[-1])) * np.interp(s[-1] - line, [0, .6 * width], [.45, 1])
            ring = u[:, None] * np.cos(a)[:, None] + flat * v[:, None] * np.sin(a)[:, None]
            tex = np.stack(np.broadcast_arrays(pattern[0] + (pattern[1] - pattern[0]) * (.5 + .5 * np.cos(a)),
                                               (REPEAT[0] + (REPEAT[1] - REPEAT[0]) * (line - k * size) / size)[:, None]), axis=-1)
            strand = np.broadcast_to(CLIPPED, tex.shape)
            anchor = None if anchors is None else np.broadcast_to(pick(anchors)[:, None], ring.shape)
            self.grid(p[:, None] + ring * thin[:, None, None], u[:, None] * np.cos(a)[:, None] * flat + v[:, None] * np.sin(a)[:, None], tex,
                      strand, light=light, chest=chest, anchors=anchor)

    def mirror(self):
        """Swap left and right. This also turns the faces over."""
        flip = np.array([-1, 1, 1])
        self.parts = [(faces[:, [1, 0, 2]], p * flip, n * flip, flow * flip, uv, strand, anchor * flip, rest)
                      for faces, p, n, flow, uv, strand, anchor, rest in self.parts]

    def bake(self):
        """Return the finished mesh with skin weights, head shapes and strand directions."""
        faces, points, normals, flow, uv, detail, anchors, chest = (np.concatenate(a) for a in zip(*self.parts))
        assert np.isfinite(points).all() and np.isfinite(normals).all() and len(points) < 65536
        mesh = SimpleNamespace(uv=uv, normals=normals, secondary=detail, triangles=np.stack((faces, faces), -1))
        return SimpleNamespace(mesh=mesh, positions=self.skull.origin + points * .001,
                               flow=flow * .5 + .5, targets=self.skull.offsets(points, anchors),
                               weights=self.skull.weights(points, anchors, chest[:, 0]))

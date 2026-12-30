"""Finishing touches of the negligees. Each function returns a trim that a finished gown can wear."""

import numpy as np

from corvane import negligees_sleeves
from underwear.panels import BAND, CLOTH, LACE, STITCH

RING = np.linspace(0, 2 * np.pi, 96, endpoint=False)


def flounce(top, length, **options):
    return lambda gown: gown.loose.flounce(top, length, **options)


def cape(length, edge="neck", inset=3, keep=None, **options):
    """Hang loose cloth from an opening, over shoulders and arms."""
    def sew(gown):
        v = gown.piece.values
        options.setdefault("out", 0.7 if edge == "arm" else -0.3)
        gown.loose.cape(v[edge] - inset, length, keep=None if keep is None else keep(v), **options)
    return sew


def sleeve(start, end, ease, **options):
    return lambda gown: negligees_sleeves.sew(gown.loose, gown.model, start, end, ease, **options)


def puff(start, end, size, **options):
    return lambda gown: negligees_sleeves.puff(gown.loose, gown.model, start, end, size, **options)


def fur(edge="neck", radius=13, inset=2, role=LACE, keep=None):
    """Run a fluffy roll along an opening."""
    def sew(gown):
        v = gown.piece.values
        for path, closed in gown.loose.edge(v[edge] - inset, None if keep is None else keep(v)):
            gown.loose.fur(path, radius, closed=closed, role=role)
    return sew


def hem_fur(radius=18, up=0, role=LACE):
    """Run a fluffy roll around the skirt, some mm above the hem."""
    def sew(gown):
        path = gown.drape.surface(RING, gown.drape.reach(RING) - 0.001 * up, 0.004)
        gown.loose.fur(path, radius, role=role, step=0.014)
    return sew


def girdle(down, width, *, lift=0.004, role=BAND, dip=0, tilt=0, arch=0.0015):
    """Close a belt around the body. A dip lowers its front, a tilt one hip."""
    def sew(gown):
        path = np.column_stack((RING, down + dip * np.maximum(0, np.cos(RING))**4 + tilt * np.sin(RING)))
        gown.loose.band(path, width, lift, role, closed=True, arch=arch)
    return sew


def sash(down, width, *, angle=0.35, tails=420, scale=2.2, **options):
    """Tie a belt whose ends fall from the knot."""
    def sew(gown):
        girdle(down, width, **options)(gown)
        gown.loose.bow(angle, down, scale, tails=tails, lift=0.008)
    return sew


def bow(angle, down, scale=1.6, **options):
    return lambda gown: gown.loose.bow(angle, down, scale, **options)


def nape(scale=1.7, ends=150, width=11):
    """Close a halter with a bow in the nape."""
    return lambda gown: gown.loose.nape(scale, ends, width)


def band(path, width, *, lift=0.004, role=BAND, **options):
    """Lay a ribbon along points of direction in radians and depth in mm."""
    return lambda gown: gown.loose.band(path, width, lift, role, **options)


def tapes(*paths, width=8, back=False, mirror=True, role=BAND, lift=2.5):
    """Lay ribbons over front or back. Mirrored ones cross at the centre."""
    def sew(gown):
        for i, path in enumerate(paths):
            path = np.asarray(path, float)
            for side in (1, -1) if mirror else (1,):
                gown.loose.tape(path * [side, 1], width, back=back, role=role, lift=lift + (side < 0) * 1.6 + 0.3 * i)
    return sew


def lacing(top, low, half, count, *, back=False, width=5):
    """Cross cords between two rows of eyelets."""
    levels = np.linspace(top, low, count + 1)
    rungs = [((half, a), (-half, b)) for a, b in zip(levels, levels[1:])]
    stays = tapes(((half + 3, top - 8), (half + 3, low + 8)), width=11, back=back, role=STITCH, lift=2)
    cords = tapes(*rungs, width=width, back=back, lift=4.5)

    def sew(gown):
        stays(gown)
        cords(gown)
        for x in (-half, half):
            for level in levels:
                gown.loose.button(x, level, 3.6, back=back, lift=4)
    return sew


def buttons(x, *levels, radius=6, back=False, lift=2):
    def sew(gown):
        for level in levels:
            gown.loose.button(x, level, radius, back=back, lift=lift)
    return sew


def cowl(half, top, low, sag, *, back=False, folds=3, depth=13, role=CLOTH):
    """Let a loose front swing in deep folds between both straps."""
    def sew(gown):
        across, fall = np.linspace(-1, 1, 21), np.linspace(0, 1, 17)
        x = np.array([across * half * (1 - 0.10 * t) for t in fall])
        y = np.array([top + (low - top) * t + sag * (1 - 0.72 * t) * (1 - across**2) for t in fall])
        hang = (1 - across**2)[None]
        wave = 0.5 - 0.5 * np.cos(2 * np.pi * (folds * fall[:, None] + 0.12))
        relief = 2.5 + depth * hang * wave * (1 - 0.55 * fall[:, None]) + 6 * hang * (1 - fall[:, None])
        relief *= 1 - 0.8 * fall[:, None]**6
        gown.loose.patch(np.dstack((x, y)), relief, back=back, role=role)
    return sew


def shawl(neck, depth, wide, *, notch=0, role=BAND, lift=5):
    """Turn a collar down along a V-neck of the given width and depth, with an optional notch in mm."""
    def sew(gown):
        t = np.linspace(0, 1, 19)
        y = -34 + (depth + 26) * t
        inner = np.clip((depth - y) * neck / (depth + 18), 2, neck) + 5
        outer = inner + 6 + wide * np.sin(np.pi * np.clip(0.12 + 0.88 * t, 0, 1))**0.8
        outer -= np.where((t > 0.30) & (t < 0.42), notch, 0)
        across = np.linspace(0, 1, 6)
        for side in (-1, 1):
            grid = [np.column_stack((side * (inner + u * (outer - inner)), y + 12 * u * t)) for u in across]
            relief = lift + 4 * np.sin(np.pi * across) + (side > 0) * 1.5
            gown.loose.patch(np.array(grid), relief[:, None], role=role, edge=STITCH)
    return sew


def crossover(depth, low, width=34, *, role=BAND):
    """Run both ends of a kimono collar from the point of the neck past each other to the belt."""
    return tapes(((22, depth - 52), (-30, low)), width=width, role=role, lift=4)


def collar(reach, *, gap=4, role=BAND, point=0):
    """Lay two flat leaves around the base of the neck, round or with points in mm."""
    def sew(gown):
        turn = np.linspace(0.05, 0.98, 13)
        for side in (-1, 1):
            grid = []
            for u in np.linspace(0, 1, 5):
                tip = point * u * np.exp(-((turn - 0.30) / 0.20)**2)
                x, y = gap + (45 + u * reach) * np.sin(turn), -84 + (56 + u * reach + tip) * np.cos(turn)
                grid.append(np.column_stack((side * x, y)))
            relief = 4 + 2 * np.sin(np.pi * np.linspace(0, 1, 5))[:, None]
            gown.loose.patch(np.array(grid), relief, role=role, edge=STITCH)
    return sew


def bib(half, top, low, tucks, *, role=CLOTH):
    """Press a starched front into narrow vertical tucks."""
    def sew(gown):
        across, fall = np.linspace(-1, 1, 6 * tucks + 1), np.linspace(0, 1, 11)
        x = across[None] * (half - 18 * fall[:, None]**8)
        y = np.repeat((top + (low - top) * fall)[:, None], len(across), axis=1)
        relief = 3 + 3.2 * abs(np.sin(tucks * np.pi * 0.5 * (across + 1)))
        gown.loose.patch(np.dstack((x, y)), np.broadcast_to(relief, x.shape), role=role)
    return sew


def obi(down, width, *, knot=62):
    """Wind a broad belt, tie a cord around it and fold the drum knot on the back."""
    def sew(gown):
        girdle(down, width, lift=0.007, arch=0.001)(gown)
        girdle(down, 11, lift=0.0105, role=STITCH)(gown)
        turn, fall = np.linspace(-1, 1, 11), np.linspace(-1, 1, 9)
        grid = np.dstack(np.meshgrid(knot * turn, down + 0.72 * width * fall))
        dome = 10 + 26 * (1 - abs(turn)**5)[None] * (1 - abs(fall)**4)[:, None]
        gown.loose.patch(grid, dome, back=True, role=BAND)
    return sew


def overskirt(down, length, opening, *, lift=0.010, flare=0.08, count=16, fold=7, role=CLOTH, border=()):
    """Drape a second skirt over the first and leave its front open."""
    span = (opening, 2 * np.pi - opening)
    return flounce(down, length, span=span, lift=lift, flare=flare, count=count, fold=fold, role=role,
                   border=border, rows=max(5, round(length / 60)), columns=max(48, 5 * count))


def fringe(top, length, **options):
    return lambda gown: gown.loose.fringe(top, length, **options)


def hood(wide=84, low=215):
    """Let an empty hood rest between the shoulder blades."""
    def sew(gown):
        across, fall = np.linspace(-1, 1, 17), np.linspace(0, 1, 15)
        x = across[None] * (wide * (0.82 + 0.75 * fall) * (1 - 0.72 * fall**3))[:, None]
        y = -52 + (low + 52) * fall[:, None] - 34 * across[None]**2 * fall[:, None]
        puffed = (1 - across**4)[None] * np.sin(np.pi * np.clip(0.08 + 0.92 * fall, 0, 1))[:, None]**0.6
        relief = 4 + 48 * puffed + 8 * np.cos(3 * np.pi * fall)[:, None] * puffed
        gown.loose.patch(np.dstack((x, y)), relief, back=True, edge=STITCH)
    return sew


def pocket(x, down, wide, deep, *, role=CLOTH):
    """Stitch on a patch pocket with a bound edge."""
    def sew(gown):
        for side in (-1, 1):
            angle = side * x / 165
            half = 0.5 * wide / 165
            path = np.linspace(angle - half, angle + half, 7)
            grid = [gown.hull.at(path, gown.hull.down(down + deep * t), 0.006) for t in np.linspace(0, 1, 5)]
            gown.loose.sheet(np.array(grid), [BAND, role, role, role])
    return sew

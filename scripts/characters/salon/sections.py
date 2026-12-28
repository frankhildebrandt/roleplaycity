"""Part the scalp into sections and comb each of them towards its own gathering point."""

import numpy as np
from scipy.ndimage import gaussian_filter1d, minimum_filter1d

from groom import unit
from .comb import fan
from .geometry import PI, X, Y, ramp
from .mesh import Sheet, shade

# A section quickly rises this far above its edge, so that the hair below never shows between its rows.
ROOM = 1.6


def tangent(pole):
    """Return two axes across a direction. The first one leans towards the face."""
    front = unit(np.cross(X, pole) if abs(pole[0]) < .9 else np.cross(Y, pole))
    front = front if front[2] < 0 else -front
    return front, np.cross(front, pole)


def around(pole, turn, angle):
    """Leave a gathering point in all directions of its tangent plane."""
    front, side = tangent(pole)
    out = np.cos(turn)[..., None] * front + np.sin(turn)[..., None] * side
    angle = np.asarray(angle)[..., None]
    return np.cos(angle) * pole + np.sin(angle) * out


class Border:
    """Tell whether directions lie inside the hairline, seen from the whorl.

    Trimming pulls the edge up at the sides and the back, but keeps it at the forehead."""

    def __init__(self, skull, *, trim=0., **options):
        u = np.linspace(-1, 1, 721)
        edge = fan(skull, u, 1 - trim * ramp(.14, .27, abs(u)), **options)
        self.whorl = fan(skull, np.zeros(1), 0.)[0]
        self.front = np.cross(self.whorl, X)
        turn, reach = self.polar(edge)
        order = np.argsort(turn, kind="stable")
        self.turn, self.reach = turn[order], reach[order]

    def polar(self, rays):
        return np.arctan2(rays @ X, rays @ self.front), np.arccos(np.clip(rays @ self.whorl, -1, 1))

    def inside(self, rays):
        turn, reach = self.polar(rays)
        return reach <= np.interp(turn, self.turn, self.reach)


def reach(border, pole, others, turn, gap=0., limit=2.9):
    """Measure from a gathering point to the hairline or to the parting beside the next section."""
    steps = np.linspace(.01, limit, 420)
    rays = around(pole, turn[None, :], np.broadcast_to(steps[:, None], (len(steps), len(turn))))
    inside = border.inside(rays)
    for other in others:
        inside &= rays @ pole - rays @ other > gap * np.linalg.norm(pole - other)
    first = np.where(inside.all(axis=0), len(steps) - 1, np.argmin(inside, axis=0))
    return steps[np.maximum(first, 1)]


def section(skull, border, pole, others=(), *, end=None, lift=(1.8, 6.), gap=0., columns=73, rows=24):
    """Return hair combed flat from the edge of a section to its gathering point, where the sheet starts.

    A low knot cannot be reached straight from the forehead. Its hair heads for the pole and then bends to the end.
    The lift at the edge may depend on the direction, so that a section rises over hair that stays open."""
    turn = np.linspace(-PI, PI, columns)
    size = reach(border, pole, others, turn, gap)
    if not others:
        size = gaussian_filter1d(minimum_filter1d(size, 3, mode="wrap"), .8, mode="wrap")
    t = np.linspace(0, 1, rows)
    rays = around(pole, np.broadcast_to(turn, (rows, columns)), t[:, None] * size)
    if end is not None:
        rays = unit(rays + (end - pole) * (1 - t[:, None, None]) ** 1.6)
    low, high = lift
    low = low(rays[-1]) if callable(low) else np.full(columns, low)
    paths = skull.surface(rays, low + ROOM * ramp(1, .86, t)[:, None] + (high - low - ROOM) * ramp(1, .15, t)[:, None])
    grown = ramp(0, .2, t)[:, None, None]
    return Sheet(paths, normals=unit(shade(paths, closed=True) * grown * .7 + skull.normal(rays)))


def base(g, *, light=.85, split=0.):
    """Grow short hair below the sections down to the sideburns. A split leaves a parting along the middle."""
    t = np.linspace(.02, 1, 14)[:, None]
    fading = np.clip((1 - np.linspace(0, 1, 14)) / .06, 0, 1)[:, None]
    for half in ((-1, 0), (0, 1)):
        paths = g.skull.surface(fan(g.skull, np.linspace(*half, 41), t, sideburn=.55), 1.1)
        flip = sum(half)
        paths[..., 0] = flip * np.maximum(paths[..., 0] * flip, split)
        g.crop(Sheet(paths), 14, 41, light=light, density=fading, combed=True)


def gather(g, pole, *, via=None, lift=(1.8, 6.), tip=7., locks=30, rows=17, columns=73, panels=8, strength=.24):
    """Comb all hair to a single point and cover the sideburns below."""
    base(g)
    end = unit(np.asarray(pole, dtype=float))
    start = end if via is None else unit(np.asarray(via, dtype=float))
    sheet = section(g.skull, Border(g.skull, sideburn=.25), start, end=end, lift=lift)
    sleek(g, sheet, tip=tip, locks=locks, rows=rows, columns=columns, panels=panels, strength=strength)


def pair(g, pole, *, via=None, lift=(1.8, 7.)):
    """Part the hair in the middle and comb both halves to mirrored gathering points."""
    base(g, split=1.3)
    border = Border(g.skull, sideburn=.25)
    for side in (1, -1):
        end = unit(np.asarray(pole, dtype=float) * [side, 1, 1])
        start = end if via is None else unit(np.asarray(via, dtype=float) * [side, 1, 1])
        sleek(g, section(g.skull, border, start, [start * [-1, 1, 1]], end=end, lift=lift), tip=2.4, locks=20, columns=81)
        yield side, end


def sleek(g, sheet, *, tip=7., locks=30, rows=17, columns=73, panels=8, strength=.24):
    """Cover a gathered section and let soft locks follow it."""
    g.cover(sheet, rows, columns, panels=panels, tip=tip, ragged=.012, strength=strength, bundles=26, relief=.8, root=.72)
    g.locks(sheet, locks, columns=4, size=(8., 20.), depth=1.1, lift=(.1, 1.), tip=tip * 1.6, drift=2.5, start=(0., .1),
            reach=(.86, .99))

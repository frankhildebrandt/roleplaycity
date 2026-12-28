"""Wrap hair around paths and knots: ponytails, ties, buns and rolls."""

import numpy as np

from groom import unit
from .geometry import PI, X, dot, frame, ramp, strands
from .mesh import Sheet


def outward(paths, center):
    """Average the surface normals of a closed grid and turn them away from its own centre."""
    ring = np.concatenate((paths[:, -3:-1], paths, paths[:, 1:3]), axis=1)
    n = np.cross(np.gradient(ring, axis=1), np.gradient(ring, axis=0))[:, 2:-2]
    n = np.where(np.linalg.norm(n, axis=-1, keepdims=True) < 1e-6, paths - center, n)
    return unit(n * np.where(dot(n, paths - center) < 0, -1, 1))


def tube(path, radius, columns=33, *, flat=1., swirl=0.):
    """Return strands that run along a path at a changing distance and may wind around it."""
    side, front = frame(path, X)
    t = np.linspace(0, 1, len(path))
    a = np.linspace(-PI, PI, columns) + swirl * t[:, None]
    ring = np.cos(a)[..., None] * side[:, None] + flat * np.sin(a)[..., None] * front[:, None]
    paths = path[:, None] + ring * np.broadcast_to(radius, len(path))[:, None, None]
    normals = np.cos(a)[..., None] * side[:, None] * flat + np.sin(a)[..., None] * front[:, None]
    return Sheet(paths, np.broadcast_to(path[0], paths.shape), unit(normals))


def tail(g, knots, width, *, tip=60., swirl=.5, chest=0., locks=15, wave=0.):
    """Let a gathered hank widen behind its tie and thin out towards the tips."""
    t = np.linspace(0, 1, 40)
    radius = width * (.40 + .60 * ramp(0, .18, t)) * (1 - .50 * ramp(.5, 1, t)) * (1 + wave * np.sin(t * 17) * ramp(.1, .4, t))
    path = g.skull.torso.clear(strands(np.asarray(knots, dtype=float), 40), radius + 7, -1 if chest else 1)
    g.cover(tube(path, radius * .55), 12, 13, panels=2, tip=tip, light=.7, chest=chest)
    outer = tube(path, radius, swirl=swirl)
    g.cover(outer, 22, 29, panels=5, tip=tip, ragged=.10, strength=.30, chest=chest)
    g.locks(outer, locks, columns=4, size=(12, 24), depth=2., lift=(.4, 3.), tip=tip * 1.2, drift=7., reach=(.78, 1.02),
            start=(0., .22), chest=chest)
    g.wisps(outer, locks * 2 // 3, chest=chest)
    return path, radius


def tuft(g, start, way, width, length, chest=0.):
    """Let the short tips of a plait fall out of its tie."""
    path = start + way * np.linspace(-3, length, 12)[:, None]
    sheet = tube(path, width * (.62 + .38 * ramp(0, .35, np.linspace(0, 1, 12))), 17)
    g.cover(sheet, 7, 13, panels=2, tip=length * .7, ragged=.12, chest=chest)
    g.locks(sheet, 5, columns=3, size=(7, 13), lift=(.2, 1.4), tip=length * .7, reach=(.8, 1.02), start=(0, .02), chest=chest)


def beads(g, path, width, count, chest=0.):
    """Bind a ponytail at even distances so that the hair swells between the ties."""
    path = g.skull.torso.clear(strands(path, count * 16 + 1), width + 6, 1)
    for k in range(count):
        part = path[16 * k:16 * k + 17]
        size = width * (1 - .07 * k)
        radius = 8.5 + (size - 8.5) * np.sin(PI * np.linspace(0, 1, 17)) ** .62
        sheet = tube(part, radius, swirl=.12)
        g.cover(sheet, 12, 25, panels=4, tip=2., ragged=0., strength=.26, root=.62, chest=chest)
        g.locks(sheet, 7, columns=4, size=(9, 17), depth=1.6, lift=(.2, 1.6), tip=3., drift=2., start=(0, .02),
                reach=(.98, 1.), chest=chest)
        tie(g, part[-1], part[-1] - part[-2], 9., thick=2.4, chest=chest)
    return path


def tie(g, center, axis, radius, thick=3.4, rows=17, chest=0.):
    """Wrap a strand of hair around a hank to hide the elastic."""
    a = np.linspace(-PI, PI, rows)[:, None]
    axis = unit(np.asarray(axis, dtype=float))
    side = unit(np.cross(axis, X if abs(axis[0]) < .8 else [0, 1, 0]))
    path = center + radius * (np.cos(a) * side + np.sin(a) * np.cross(axis, side))
    for k in (-1, 0, 1):
        g.rope(path + axis * k * thick * 1.15, thick, 5, hint=axis, light=.8 + .08 * k, chest=chest,
               anchors=np.broadcast_to(center, path.shape))


def bun(g, center, axis, radius, height, *, swirl=2.4, locks=22, rough=0.):
    """Swirl strands from the base over a round knot into its middle. A rough one lets strands stand off."""
    axis = unit(np.asarray(axis, dtype=float))
    side = unit(np.cross(axis, X if abs(axis[0]) < .8 else [0, 0, 1]))
    other = np.cross(axis, side)
    a = np.linspace(-PI, PI, 49)
    bumps = 1 + rough * (np.sin(3 * a + 1) + .7 * np.sin(5 * a + 2.2)) * .5
    knots = []
    for wide, tall, turn in ((.66, -.10, 0), (1., .26, .16), (.98, .62, .36), (.66, .94, .62), (.30, .98, .84), (.04, .82, 1)):
        spin = a + swirl * turn
        ring = np.cos(spin)[:, None] * side + np.sin(spin)[:, None] * other
        knots.append(center + ring * (radius * wide * bumps)[:, None] + axis * height * tall)
    paths = strands(np.stack(knots), 26)
    sheet = Sheet(paths, np.broadcast_to(center, paths.shape), outward(paths, center + axis * height * .42))
    g.cover(sheet, 17, 49, panels=8, tip=5, ragged=.0, strength=.34, bundles=20, relief=1.8)
    g.locks(sheet, locks, columns=4, size=(8, 17), depth=2.4, lift=(.2, 2. + 9 * rough), tip=16, drift=3 + 20 * rough,
            start=(0., .12), reach=(.72, .98))
    if rough:
        g.locks(sheet, 20, columns=4, size=(6, 12), depth=1.8, lift=(4., 11.), tip=18, drift=16., start=(0., .45),
                reach=(.62, 1.), emerge=6., rear=(0., 9.))

"""Guide open hair from its parting over the skull and let it hang past ears, neck and shoulders."""

import numpy as np

from groom import unit
from .geometry import PI, X, Z, dot, farther, heading, lengths, ramp, relax, slerp, spline, strands, vector
from .mesh import Sheet

# Space that the outer strands of a cut keep to the clothes below them.
REST = 13.
# Outer strands leave the scalp this close at the parting. Around the whorl the hair below already lifts them.
ROOT = 3.2
# Hair over the ears keeps this distance to them.
EAR = 3.5
# Share of the way along the hairline at which open hair leaves the temple.
TEMPLE = .26


def roots(skull, part, u):
    """Walk along the parting to the crown, then fan out around the whorl."""
    front = unit(skull.hairline(0.) + X * (part / 95.))
    whorl = unit(heading(PI, .42) + X * (part / 190.))
    shape = len(u), 3
    return slerp(np.broadcast_to(front, shape), np.broadcast_to(whorl, shape), ramp(0, .62, u))


def crest(skull, arch, f):
    """Follow a high front hairline from the parting at 0 to the temple at 1, where the hair falls a little over the skin."""
    height, peak, _ = arch
    f = np.asarray(f, dtype=float)
    low, high = (skull.hairline(TEMPLE * f, forehead=lift) for lift in (height, height + peak))
    front = np.broadcast_to(-Z, low.shape)
    return slerp(slerp(low, high, ramp(.35, 0, f)), front, .13 * ramp(.25, .75, f))


def hang(skull, cut, turn, release, tips, forward, rest):
    """Lead strands from the widest part of the head to their tips. They rest at a distance to the body."""
    knots = []
    wide = np.abs(release[:, 0]).max(), release[:, 2].max()
    target = np.maximum(turn, 2.25 + .32 * (turn - PI))
    across = np.linspace(56, 112, len(turn))
    for f in (.16, .38, .62, .82, 1.):
        y = release[:, 1] + (tips - release[:, 1]) * f
        fall = ramp(-62, -188, y)
        if forward:
            p = release.copy()
            fall = ramp(-88, -196, y)
            p[:, 0] += (across - p[:, 0]) * fall
            p[:, 1] = y
            p[:, 2] -= (farther(-p[:, 2], skull.torso.depth(p, -1) + rest, 8.) + p[:, 2]) * ramp(-84, -180, y)
        else:
            now = turn + (target - turn) * fall
            p = release + vector((np.sin(now) - np.sin(turn)) * wide[0], 0, (np.cos(turn) - np.cos(now)) * wide[1])
            p[:, 1] = y
            p[:, 2] += (farther(p[:, 2], skull.torso.depth(p, 1) + rest, 8.) - p[:, 2]) * ramp(1.5, 2.1, now) * ramp(-60, -130, y)
        p = p + unit(p * [1, 0, 1]) * (cut.flare * ramp(release[:, 1].mean(), -150, y))[:, None]
        p[:, 1] = y
        knots.append(p)
    return knots


def settle(paths, need):
    """Pass over the ears and hang straight from there instead of following the jaw."""
    y, z = paths[..., 1], paths[..., 2]
    need = need - 26 * (((z - 4) / 40) ** 2 + ((y + 30) / 46) ** 2)
    x = np.where(need > 40, farther(paths[..., 0], need, 5.), paths[..., 0])
    for i in range(1, len(x)):
        x[i] = np.where(y[i] < -5, np.maximum(x[i], x[i - 1] + .14 * (y[i] - y[i - 1])), x[i])
    paths[..., 0] = np.where(paths[..., 0] > 58, x, paths[..., 0])
    relax(paths, 3)


def spread(moved, paths, least=.35):
    """Keep neighbouring strands in order where a wave pushes them together. The last strand stays in place."""
    gaps = np.diff(paths, axis=1)
    lack = np.maximum(0, least * np.linalg.norm(gaps, axis=-1, keepdims=True) - dot(np.diff(moved, axis=1), unit(gaps)))
    moved[:, :-1] -= np.cumsum((lack * unit(gaps))[:, ::-1], axis=1)[:, ::-1]
    return moved


def style(paths, curl, wave, rng, share):
    """Turn the tips and lay waves along the strands. Disorder lets neighbouring strands fall out of step.

    Its pace depends on the share of the head below the strands, so those of a narrow section do not cross.
    The last strand keeps to the plain wave without swinging sideways, so that both sides meet in the middle of the back."""
    sheet = Sheet(paths)
    s = lengths(paths)
    total = s[-1:]
    out = paths + sheet.normals * (curl * ramp(-58, 0, s - total) ** 1.4)[..., None]
    if not wave:
        return out
    size, period, disorder = wave
    columns = paths.shape[1]
    u = np.linspace(0, 1, columns)
    drift = spline(rng.uniform(-1, 1, (max(4, int(columns / 4 * share)), 1)), u)[:, 0]
    phase = 2 * PI * (s / period + disorder * (drift - drift[-1]) + .35 * disorder * (u - 1))
    grow = size * ramp(45, -35, paths[..., 1])
    side = unit(np.gradient(paths, axis=1))
    out += (grow * np.sin(phase))[..., None] * sheet.normals * .75 + (grow * np.cos(phase) * ramp(1, .8, u))[..., None] * side
    return spread(out, paths)


def drape(skull, cut, side, rng, *, lift=0., share=1., curl=None, columns=40, rows=40, span=(0., 1.),
          forward=False):
    """Return one side of an open cut as a sheet, from the face to the middle of the back."""
    u = np.linspace(*span, columns)
    face = unit(np.array(cut.face, dtype=float))
    begin = np.arctan2(face[0], -face[2])
    turn = begin + (PI + .05 - begin) * u ** .92
    near = ramp(.42, 0, u)
    away = heading(turn, 1.36 + (np.arccos(face[1]) - 1.36) * near)
    start = roots(skull, cut.part * side, u)
    over = heading(turn, cut.bow + (.62 - cut.bow) * (1 - near))
    volume = cut.volume * (1 - (1 - cut.front) * near) + lift
    root = ROOT + .3 * lift + (.6 * volume - ROOT) * ramp(.3, .62, u)

    def rise(height, f):
        """Let hair grow out of the scalp instead of starting above it. A high front hairline holds it down for longer."""
        height = root + (height - root) * ramp(-.06, .42, f)
        return height + (cut.arch[2] + 7 * f + .12 * lift - height) * ramp(.34, 0, u) if cut.arch else height

    if cut.arch:
        start = slerp(start, crest(skull, cut.arch, np.zeros(columns)), near)
    knots = [skull.surface(start, rise(volume, 0.))]
    for f, grow in ((.12, .86), (.3, 1.), (.5, 1.05), (.75, 1.02)):
        way = unit((1 - f) ** 2 * start + 2 * f * (1 - f) * over + f * f * away)
        if cut.arch:
            way = slerp(way, crest(skull, cut.arch, np.full(columns, f)), near)
        knots.append(skull.surface(way, rise(np.maximum(volume * grow, 3.), f)))
    release = skull.surface(away, rise(volume + 2, 1.))
    knots.append(release)
    full = -(cut.side + (cut.back - cut.side) * ramp(*cut.slope, turn))
    tips = release[:, 1] + (full - release[:, 1]) * share
    knots = np.stack(knots + hang(skull, cut, turn, release, tips, forward, REST + lift))
    paths = strands(knots, rows)
    settle(paths, skull.ears + EAR + lift)
    anchors = paths.copy()
    for i in range(columns):
        below = np.where((paths[:, i, 1] < release[i, 1] - 12) & (np.arange(rows) > rows // 4))[0]
        if len(below):
            anchors[below[0]:, i] = paths[below[0], i]
    paths = style(paths, cut.curl if curl is None else curl, cut.wave, rng, span[1] - span[0])
    normals = Sheet(paths).normals
    grown = ramp(0, .22, np.linspace(0, 1, rows))[:, None, None]
    normals = unit(normals * grown + skull.normal(unit(paths)) * (1 - grown))
    flip = np.array([side, 1, 1])
    return Sheet(paths * flip, anchors * flip, normals * flip)

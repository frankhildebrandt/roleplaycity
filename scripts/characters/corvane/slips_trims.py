"""Buttons, rings, bows and frills that are sewn onto briefs as loose trim."""

import numpy as np

from underwear.flounces import Strand, spread, unit
from underwear.notions import fastener
from underwear.panels import BAND, BUTTON, CLOTH


def grip(piece, faces, across, up):
    """Find the triangle around the origin of two coordinates and return its rigging, centre and frame."""
    across, up = across[faces], up[faces]
    areas = np.stack([across[:, i] * up[:, j] - across[:, j] * up[:, i] for i, j in ((1, 2), (2, 0), (0, 1))], axis=1)
    total = areas.sum(axis=1, keepdims=True)
    mix = areas / np.where(abs(total) < 1e-9, np.inf, total)
    row = np.argmax(np.where(np.isclose(mix.sum(axis=1), 1), mix.min(axis=1), -1))
    assert mix[row].min() > -1e-6, "No cloth at this spot"
    v, face, mix = piece.values, faces[row], mix[row]
    centre, normal = mix @ v["outer"][face], unit(mix @ v["normal"][face])
    right = unit(np.cross([0, 1, 0], normal))
    return lambda key: mix @ v[key][face], centre, np.array([right, np.cross(normal, right), normal])


def pin(piece, x, height, behind=False):
    """Hold a spot on the front or the back."""
    v = piece.values
    faces = piece.faces[piece.material >= 0]
    faces = faces[(v["side"][faces].mean(axis=1) > 0) == behind]
    return grip(piece, faces, v["x"] - x, v["y"] - height)


def hip(piece, height, sign):
    """Hold a spot on the hip seam."""
    v = piece.values
    faces = piece.faces[piece.material >= 0]
    faces = faces[(v["x"][faces] * sign > 60).all(axis=1)]
    return grip(piece, faces, v["side"], v["y"] - height)


def fix(trim, place, points, faces, role):
    """Hold a rigid detail, given in millimetres, on one spot of the cloth."""
    value, centre, frame = place
    root = {key: value(key) for key in trim.data}
    trim.add(centre + points @ frame * 0.001, faces, role, spread(root, len(points)), np.zeros(len(points)))


def button(trim, place, size=1.0):
    points, faces, role = next(fastener(False))
    fix(trim, place, points * [size, size, 1], faces, role)


def frame(trim, place, width, height, bar=2.4, role=BUTTON, count=20):
    """Lay a flat ring or buckle around a spot of the cloth."""
    angle = np.arange(count) * 2 * np.pi / count
    ring = np.column_stack((np.cos(angle), np.sin(angle)))
    ring = np.sign(ring) * abs(ring)**0.55 if width != height else ring
    rows = [np.column_stack((ring * [width + dx, height + dx], np.full(count, z)))
            for dx, z in ((-bar, 1.2), (0, 3.4), (bar, 1.2), (0, -0.4))]
    grid = np.arange(4 * count).reshape(4, count)
    a, d = grid, np.roll(grid, -1, axis=0)
    b, c = np.roll(a, -1, axis=1), np.roll(d, -1, axis=1)
    fix(trim, place, np.vstack(rows), np.stack((a, b, c, a, c, d), axis=-1).reshape(-1, 3)[:, ::-1], role)


def bow(trim, place, scale=1.0, ribbons=0):
    """Tie a flat bow with two loose ends, on any side of the body."""
    for points, faces, role in fastener(True):
        fix(trim, place, points * scale * [1, 1, 0.7], faces, BAND)
    value, centre, axes = place
    root = {key: value(key) for key in trim.data}
    t = np.linspace(0, 1, 6)
    for side in (-1, 1) if ribbons else ():
        spine = centre + np.outer(0.0025 * scale + 0.010 * t, axes[2]) - np.outer(0.001 * ribbons * t, axes[1])
        spine += np.outer(side * (0.003 * scale + 0.00016 * ribbons * np.sin(1.7 * t)), axes[0])
        half = 0.0026 * scale * axes[0]
        grid = np.stack((spine - half, spine + half), axis=1)
        trim.sheet(Strand.at(root, axes[2]), grid, t, BAND, np.zeros(6), 0.02)


def buttons(*spots, size=1.0, behind=False):
    def pinned(trim):
        for x, height in spots:
            button(trim, pin(trim.piece, x, height, behind), size)
    return pinned


def bows(*spots, scale=1.0, ribbons=0, behind=False):
    def pinned(trim):
        for x, height in spots:
            bow(trim, pin(trim.piece, x, height, behind), scale, ribbons)
    return pinned


def sides(sew, *heights, signs=(-1, 1)):
    """Repeat a detail on the hip seams."""
    def pinned(trim):
        for sign in signs:
            for height in heights:
                sew(trim, hip(trim.piece, height, sign))
    return pinned


def buckle(x, height, width, tall, behind=False):
    return lambda trim: frame(trim, pin(trim.piece, x, height, behind), width, tall)


def frill(line, length, *, keep=None, role=CLOTH, **shape):
    """Gather a strip of cloth along a line of the pattern."""
    def pinned(trim):
        v = trim.piece.values
        trim.flounce(line(v), length, keep=keep(v) if keep else None, role=role, **shape)
    return pinned

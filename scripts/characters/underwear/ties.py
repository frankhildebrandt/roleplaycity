"""Tie a halter at the nape: both straps taper towards each other and end in a bow with loose ribbons."""

import numpy as np

from complexion import fade
from underwear.flounces import Trim, spread, unit
from underwear.notions import anchor
from underwear.panels import CLOTH

NAPE = 62
TURN = np.linspace(0, 2 * np.pi, 8, endpoint=False)


def strap(x, y, inner, outer, *, tip=5, height=NAPE):
    """Return the upper and lower edge of a strap that runs from the shoulder to the bow in millimetres.
    Both are positive on the cloth. The straps keep their width over the shoulder and narrow to twice the tip."""
    middle = height + 0.0024 * x**2
    half = tip + (0.5 * (outer - inner) - tip) * fade(14, inner, x)
    return np.maximum(x - inner, middle + half - y), np.minimum(outer - x, y - middle + half)


def ribbon(path, across, width, thickness=0.7):
    """Sweep a flat, softly rounded band along a path. Width and thickness are half measures."""
    along = unit(np.gradient(path, axis=0))
    across = unit(across - np.sum(across * along, axis=1, keepdims=True) * along)
    out = np.cross(along, across)
    flat = np.sign(np.cos(TURN)) * abs(np.cos(TURN))**0.6
    rings = (path[:, None] + (np.asarray(width)[:, None] * flat)[:, :, None] * across[:, None]
             + (thickness * np.sin(TURN))[None, :, None] * out[:, None])
    count, size = len(path), len(TURN)
    a = np.arange((count - 1) * size)
    b = a - a % size + (a + 1) % size
    fan = np.column_stack((np.zeros(size - 2, int), np.arange(1, size - 1), np.arange(2, size)))
    faces = np.vstack((np.column_stack((a, b, b + size)), np.column_stack((a, b + size, a + size)),
                       fan[:, ::-1], fan + (count - 1) * size))
    points = rings.reshape(-1, 3)
    volume = np.einsum("ij,ij->", points[faces[:, 0]], np.cross(points[faces[:, 1]], points[faces[:, 2]]))
    return points, faces if volume > 0 else faces[:, ::-1]


def loop(side):
    """Lead the ribbon out of the knot, round a soft turn and back behind itself."""
    s = np.linspace(-1, 1, 17)
    t = 0.5 + 0.35 * s + 0.15 * s**3
    swell = np.sin(np.pi * t)
    reach = 34 * swell**0.8
    front = np.cos(np.pi * t)
    path = np.column_stack((side * reach, 2.5 * front * swell - 0.006 * reach**2 + 0.10 * reach,
                            4.5 + 6.5 * front * swell**0.7 + 0.05 * reach))
    across = np.column_stack((side * 0.12 * swell, np.ones(17), np.zeros(17)))
    return ribbon(path, across, 3.2 + 7.3 * swell**0.8)


def knot():
    """Wrap one short turn of cloth around the crossing."""
    t = np.linspace(-1, 1, 9)
    path = np.column_stack((0.8 * t, 7.5 * t, 1 + 10.5 * np.sqrt(np.maximum(0, 1 - t**2))))
    return ribbon(path, np.tile([1.0, 0.1, 0], (9, 1)), 5.0 - 1.2 * (1 - t**2), 1.1)


def tail(side, length):
    """Let one end fall beside the spine, widening and turning slightly on its way."""
    t = np.linspace(0, 1, 13)
    path = np.column_stack((side * (1 + 0.24 * length * t**0.9 + 2.5 * np.sin(5 * t + side)), -length * t,
                            2.5 + 1.2 * np.sin(6 * t + side)))
    across = np.column_stack((np.ones(13), side * 0.35 * t**3, 0.35 * np.sin(5 * t + side)))
    return ribbon(path, across, 3.0 + 2.8 * fade(0, 0.5, t)), t


def settle(trim, points, height):
    """Lay loose cloth on the back at its own height in millimetres above the skin."""
    skin = trim.block.values
    distance, near = trim.tree.query(points, k=12)
    share = 1 / (0.004 + distance)**2
    share = (share / share.sum(axis=1, keepdims=True))[:, :, None]
    normal = unit(np.sum(share * skin["normal"][near], axis=1))
    above = np.sum((points - np.sum(share * skin["points"][near], axis=1)) * normal, axis=1)
    return points + (0.001 * height - above)[:, None] * normal


def parts(length):
    """Yield the pieces of the bow in millimetres across, up and off the neck, and how loosely each corner hangs."""
    for local, faces in (loop(-1), loop(1), knot()):
        yield local, faces, np.zeros(len(local))
    for side in (-1, 1):
        (local, faces), t = tail(side, length * (1 + 0.07 * side))
        yield local, faces, np.repeat(t, len(TURN))


def bow(trim, *, height=NAPE, scale=1, ribbons=95, role=CLOTH):
    """Tie both straps where they meet. Every part follows the back of the neck, the ends fall down the spine."""
    face, mix = anchor(trim.piece, height, back=True)
    values = trim.piece.values
    centre, normal = mix @ values["outer"][face], unit(mix @ values["normal"][face])
    across = unit(np.cross([0, 1, 0], normal))
    frame = np.array([across, np.cross(normal, across), normal])
    root = {key: mix @ values[key][face] for key in trim.data}
    for local, faces, free in parts(ribbons / scale):
        points = centre + 0.001 * scale * local @ frame
        if free.any():
            points = settle(trim, points, 1.6 + np.maximum(0, scale * local[:, 2]))
        trim.add(points, faces, role, spread(root, len(points)), free, swing=0.012)


def tie(piece, block, **shape):
    """Return the loose trim of a halter that has no other ornaments."""
    trim = Trim(piece, block)
    bow(trim, **shape)
    return trim

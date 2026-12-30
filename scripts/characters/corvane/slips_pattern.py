"""Draw briefs as a waist line and a leg line on evenly refined cloth. Every length is in millimetres."""

from contextlib import contextmanager

import numpy as np

from complexion import fade
from layers_mesh import boundary
from underwear.panels import CLOTH, LEGS, SKIN
from underwear.tangas import fit_waist

# Cloth that the next cuts must leave alone.
ASIDE = -5
# Longest edges along a curve, across the open cloth and along a line that needs no refinement.
FINE, COARSE, PLAIN = 20, 44, 90


def measure(piece, hip):
    """Publish the pattern coordinates. The side runs from the front (negative) over the hip seam to the back,
    and round counts from the centre front to the centre back."""
    x, y, z = piece.points.T
    piece.values.update(x=1000 * x, y=1000 * (y - hip), side=1000 * z + 35, back=fade(-0.080, 0.008, z),
                        round=150 * np.arctan2(abs(x), -z - 0.035))


def subdivide(piece, wanted):
    """Halve the wanted edges. Triangles with three of them keep their shortest edge for the next pass."""
    faces = piece.faces
    pairs = np.sort(np.stack((faces, np.roll(faces, -1, axis=1)), axis=2), axis=2)
    edges, side = np.unique(pairs.reshape(-1, 2), axis=0, return_inverse=True)
    side = side.reshape(-1, 3)
    length = np.linalg.norm(np.diff(piece.points[edges], axis=1)[:, 0], axis=1)
    marked = wanted(edges, 1000 * length)
    full = marked[side].all(axis=1)
    marked[side[full, length[side[full]].argmin(axis=1)]] = False
    if not marked.any():
        return False
    middle = np.where(marked, len(piece.points) + np.cumsum(marked) - 1, -1)
    a, b = edges[marked].T
    for key, data in piece.values.items():
        piece.values[key] = np.concatenate((data, (data[a] + data[b]) / 2))
    split(piece, middle[side])
    return True


def split(piece, middle):
    """Replace every triangle that owns one or two new middles by two or three smaller ones."""
    count = (middle >= 0).sum(axis=1)
    turn = np.where(count == 1, (middle >= 0).argmax(axis=1), ((middle < 0).argmax(axis=1) + 1) % 3)
    order = (turn[:, None] + np.arange(3)) % 3
    (a, b, c), (ua, ub, uc) = (np.take_along_axis(piece.faces, order, axis=1).T,
                               np.take_along_axis(piece.uv, order[:, :, None], axis=1).transpose(1, 0, 2))
    ab, bc, _ = np.take_along_axis(middle, order, axis=1).T
    uab, ubc = (ua + ub) / 2, (ub + uc) / 2
    one, two = count == 1, count == 2
    parts = [(count == 0, (a, b, c), (ua, ub, uc)),
             (one, (a, ab, c), (ua, uab, uc)), (one, (ab, b, c), (uab, ub, uc)),
             (two, (ab, b, bc), (uab, ub, ubc)), (two, (a, ab, bc), (ua, uab, ubc)), (two, (a, bc, c), (ua, ubc, uc))]
    piece.faces = np.vstack([np.column_stack(corners)[rows] for rows, corners, _ in parts])
    piece.uv = np.concatenate([np.stack(uv, axis=1)[rows] for rows, _, uv in parts])
    piece.material = np.concatenate([piece.material[rows] for rows, _, _ in parts])


def refine(piece, line, size=FINE, reach=2, only=CLOTH):
    """Halve long edges close to the zero of a line until its curves run smoothly."""
    for _ in range(6):
        distance = line(piece.values)
        inside = np.zeros(len(piece.points), bool)
        inside[piece.faces[piece.material == only]] = True
        inside[boundary(piece.faces)] = False

        def wanted(edges, length):
            near = distance[edges].min(axis=1) < reach + length / 2
            near &= distance[edges].max(axis=1) > -reach - length / 2
            return (length > size) & near & inside[edges].all(axis=1)

        if not subdivide(piece, wanted):
            return


def draw(piece, line, size=FINE):
    """Refine the cloth along a line and return its distance."""
    refine(piece, line, size)
    return line(piece.values)


def metric(piece, distance):
    """Scale a field by its slope on the cloth, so that bindings keep their width around every curve."""
    corners, values = piece.points[piece.faces] * 1000, distance[piece.faces]
    u, w = corners[:, 1] - corners[:, 0], corners[:, 2] - corners[:, 0]
    du, dw = values[:, 1] - values[:, 0], values[:, 2] - values[:, 0]
    normal = np.cross(u, w)
    area = np.maximum(1e-6, np.sum(normal**2, axis=1))
    slope = (du[:, None] * np.cross(w, normal) + dw[:, None] * np.cross(normal, u)) / area[:, None]
    steep = spread(piece.faces, np.linalg.norm(slope, axis=1), np.sqrt(area), len(distance))
    for _ in range(3):
        steep = spread(piece.faces, steep[piece.faces].mean(axis=1), np.sqrt(area), len(distance))
    return distance / np.clip(steep, 0.25, 4)


def spread(faces, values, area, count):
    """Average one value per triangle onto its corners, weighted by the area."""
    weights = np.repeat(area, 3)
    total = np.bincount(faces.ravel(), weights * np.repeat(values, 3), count)
    return total / np.maximum(1e-6, np.bincount(faces.ravel(), weights, count))


@contextmanager
def within(piece, line):
    """Limit the next cuts to the cloth where a line is positive."""
    piece.cut(draw(piece, line, PLAIN), ASIDE)
    yield
    piece.material[piece.material == ASIDE] = CLOTH


def mend(piece):
    """Close the gaps beside every point where two edges of the cloth touch."""
    while True:
        edges = boundary(piece.faces[piece.material >= 0])
        points, count = np.unique(edges[:, 0], return_counts=True)
        gaps = (piece.material < 0) & np.isin(piece.faces, points[count > 1]).any(axis=1)
        if not gaps.any():
            return
        piece.material[gaps] = CLOTH


def tailor(piece, block, cut):
    """Cut both lines and their edges, then add the details in order."""
    fit_waist(piece, block.hip)
    measure(piece, block.hip)
    refine(piece, lambda v: np.where((v["y"] > -140) & (v["y"] < 142), 0.0, 1e4), COARSE)
    refine(piece, cut.waist, cut.grain, reach=4)
    refine(piece, cut.leg, cut.grain, reach=cut.edge / 2)
    v = piece.values
    v["rise"], v["hem"] = metric(piece, cut.waist(v)), metric(piece, cut.leg(v))
    piece.cut(v["rise"], SKIN)
    if cut.band:
        piece.binding(piece.values["rise"], cut.band, cut.trim)
    for detail in cut.over:
        detail(piece)
    piece.cut(piece.values["hem"], LEGS)
    if cut.edge:
        piece.binding(piece.values["hem"], cut.edge, cut.binding)
    for detail in cut.details:
        detail(piece)
    mend(piece)

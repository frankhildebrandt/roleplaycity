"""Export finished cuts. A series only drafts the pattern, the skin below and the open edges follow from it."""

import numpy as np

from layers_mesh import boundary
from underwear import finish, hems, weights
from underwear.panels import LEGS, SKIN

# Metres between skin and cloth. Both halves of a body share the first value at the waist.
UPPER, LOWER = 0.0009, 0.0008
SEAM = 0.150


def pin(trim, name):
    """Publish loose ruffles, bows and fringes as a part of their own."""
    if trim is not None and trim.count:
        trim.export(name)


def torso(block, draft):
    """Draft the upper half. The draft receives the piece and returns its loose trim or None."""
    piece = block.piece(block.torso)
    finish.prepare(piece, block, thickness=UPPER)
    return piece, draft(piece, block)


def legs(block, draft, ease=0, thickness=LOWER):
    piece = block.piece(block.legs)
    weights.stride(piece, block, waist=(0.080, 0))
    finish.prepare(piece, block, ease, lower=True, thickness=thickness)
    return piece, draft(piece, block)


def upper(block, index, draft):
    """Bake one bra or shirt with the skin of the torso around it."""
    piece, trim = torso(block, draft)
    finish.skin(piece, block.model, f"torso{index}")
    finish.garment(piece, block.model, f"bra{index}", elastic=True)
    pin(trim, f"braTrim{index}")


def lower(block, index, draft, *, ease=0):
    """Bake briefs, waist and legs. An ease of 4 mm or more leaves the legs hanging freely around the thigh."""
    piece, trim = legs(block, draft, ease)
    hems.loosen(piece, ease)
    finish.skin(piece, block.model, f"waist{index}")
    finish.skin(piece, block.model, f"legs{index}", LEGS)
    hems.garment(piece, block.model, f"briefs{index}")
    pin(trim, f"briefsTrim{index}")


def joint(piece, block):
    """Return the edges on the ring that joins both halves of a body."""
    edges = boundary(piece.faces)
    height = piece.points[edges, 1] - block.hip - SEAM
    return edges[(abs(height) < 0.025).all(axis=1)]


def key(points):
    return [tuple(row) for row in np.round(points, 6)]


def match(piece, other, block):
    """Repeat every seam that ends on the shared ring of the other half, so that no edge runs past a corner."""
    known = set(key(piece.points[np.unique(joint(piece, block))]))
    corners = np.unique(joint(other, block))
    for corner in corners[[row not in known for row in key(other.points[corners])]]:
        edges = joint(piece, block)
        a, b = piece.points[edges].transpose(1, 0, 2)
        along = b - a
        share = np.clip(np.sum((other.points[corner] - a) * along, axis=1) / np.sum(along**2, axis=1), 0, 1)
        nearest = np.linalg.norm(a + share[:, None] * along - other.points[corner], axis=1).argmin()
        start, end = edges[nearest]
        distance = np.zeros(len(piece.points))
        distance[start], distance[end] = share[nearest], share[nearest] - 1
        piece._split(np.sort(edges[nearest])[None], distance)
        for name, data in piece.values.items():
            if name in ("points", "outer", "normal", "weights", "backEase", *block.model.deltas):
                data[-1] = other.values[name][corner]


def rims(piece, block):
    """Return every open edge of the cloth except the shared ring."""
    ring = joint(piece, block)
    return [rim for rim in hems.loops(piece.faces[piece.material >= 0]) if not np.isin(rim, ring).all()]


def bodysuit(block, index, top, bottom):
    """Bake a one-piece from two drafts whose cloth covers the whole shared ring at the waist."""
    (first, collar), (second, skirt) = torso(block, top), legs(block, bottom, thickness=UPPER)
    match(first, second, block)
    match(second, first, block)
    finish.skin(first, block.model, f"torso{index}")
    finish.garment(first, block.model, f"bra{index}", elastic=True, rings=rims(first, block))
    if (second.material == SKIN).any():
        finish.skin(second, block.model, f"waist{index}")
    finish.skin(second, block.model, f"legs{index}", LEGS)
    finish.garment(second, block.model, f"briefs{index}", elastic=True, rings=rims(second, block))
    pin(collar, f"braTrim{index}")
    pin(skirt, f"briefsTrim{index}")

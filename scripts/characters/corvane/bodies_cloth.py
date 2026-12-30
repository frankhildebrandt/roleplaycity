"""Work on a limited part of the cloth and split its coarse triangles where a pattern needs more of them."""

import numpy as np

from underwear.panels import CLOTH

ASIDE = -5


def within(piece, field, work):
    """Limit a step to the cloth where the field is negative."""
    piece.cut(-field, ASIDE)
    work()
    piece.material[piece.material == ASIDE] = CLOTH


def grid(piece, field, offsets):
    """Split the cloth along parallel lines, so that folds keep their shape."""
    for offset in offsets:
        piece.cut(field(piece.values) - offset, CLOTH)


def lattice(piece, region, step):
    """Split the coarse cloth inside a region into small squares, so that corners and tight curves stay smooth."""
    def split():
        for key in ("mm", "h"):
            inside = piece.values[key][np.unique(piece.faces[piece.material == CLOTH])]
            grid(piece, lambda v: v[key], np.arange(inside.min() + step / 2, inside.max(), step))
    within(piece, region, split)

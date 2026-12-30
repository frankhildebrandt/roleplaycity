"""Tuck a shirt tail into the trousers together with the skin it covers."""

import numpy as np

from underwear.finish import back_ease, unit


def tail(piece, hip, tuck):
    """Return the tail inside the waistband. Keep the way down to it for the covered skin."""
    inside = piece.values["untucked"].copy()
    inside[:, 2] += back_ease(inside[:, 1], inside[:, 2], hip)
    shrink = (inside + [0, 0, 0.026]) * [0.09, 0, 0.09]
    inside -= shrink
    inward = unit(shrink)
    depth = np.sum((piece.points - inside + 0.3 * shrink) * inward, axis=1)
    piece.values["recess"] = (tuck * np.maximum(0, depth))[:, None] * inward
    return inside


def recess(piece):
    """Sink the covered skin below the tail and return the way back to the body."""
    way = piece.values.pop("recess")
    piece.points[:] -= way
    return way

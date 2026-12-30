"""Seams, panels, windows, plies and gathers for briefs. Each function returns a detail to apply to a finished cut."""

import numpy as np

from corvane.slips_pattern import FINE, PLAIN, draw, refine, within
from gltf import normals
from underwear.panels import BAND, SKIN, STITCH


def lift(piece, millimetres):
    """Move the outer cloth away from the skin and tilt the shading with it."""
    v = piece.values
    before = normals(v["outer"], piece.faces)
    v["outer"] = v["outer"] + 0.001 * millimetres[:, None] * v["normal"]
    v["normal"] = v["normal"] + normals(v["outer"], piece.faces) - before
    v["normal"] /= np.linalg.norm(v["normal"], axis=1)[:, None]


def front(v):
    return -v["side"]


def rear(v):
    return v["side"]


def calm(v, reach=14):
    """Fade every relief out before it meets an elastic."""
    return np.clip(np.minimum(v["rise"], v["hem"]) / reach, 0, 1)


def seam(line, width=2.5, role=STITCH, where=None, size=FINE):
    """Sew a flat strip along a line."""
    def detail(piece):
        if where:
            with within(piece, where):
                piece.seam(draw(piece, line, size), width, role)
        else:
            piece.seam(draw(piece, line, size), width, role)
    return detail


def panel(line, role=BAND, piping=0, where=None):
    """Set in another cloth where a line is negative."""
    def sew(piece):
        if piping:
            piece.seam(draw(piece, line), piping, STITCH)
        piece.cut(draw(piece, line), role)

    def detail(piece):
        if where:
            with within(piece, where):
                sew(piece)
        else:
            sew(piece)
    return detail


def window(line, width=4, role=BAND, size=7):
    """Leave the skin bare where a line is negative and bind the opening."""
    def detail(piece):
        piece.cut(draw(piece, line, size), SKIN)
        if width:
            piece.binding(line(piece.values), width, role)
    return detail


def ply(line, height=1.6, where=None, width=2.5, role=STITCH):
    """Lay a second layer on the positive side of a line, with a stitched and slightly raised edge."""
    def detail(piece):
        seam(line, width, role, where)(piece)
        v = piece.values
        inside = np.clip(line(v) / width + 0.5, 0, 1) * calm(v, 5)
        if where:
            inside = inside * np.clip(where(v) / 6, 0, 1)
        lift(piece, height * inside)
    return detail


def gather(along, across, height=2.6, pitch=15, reach=44, size=9):
    """Crease the cloth towards a drawn line. The folds fan out along it and fade away across it."""
    def detail(piece):
        refine(piece, lambda v: np.maximum(0, abs(across(v)) - reach), size, reach=0)
        v = piece.values
        distance = abs(across(v))
        fold = 0.5 + 0.5 * np.cos(2 * np.pi * (along(v) - 0.16 * distance) / pitch)
        fall = np.clip(1 - distance / reach, 0, 1)
        lift(piece, height * fold * fall * np.clip(distance / 4, 0.25, 1) * calm(v))
    return detail


def puff(height, shade):
    """Give a panel a soft volume, weighted from zero to one."""
    def detail(piece):
        lift(piece, height * shade(piece.values) * calm(piece.values, 20))
    return detail


def stripes(field, starts, width, role=BAND, where=None):
    """Repeat a strip at several distances of one field."""
    def detail(piece):
        for start in starts:
            seam(lambda v, start=start: field(v) - start, width, role, where, PLAIN)(piece)
    return detail


def crossed(piece):
    """Cross two bands over the belly. They leave the low front at one hip and join the high back at the other."""
    with within(piece, lambda v: np.minimum(front(v), v["y"] + 20)):
        for tilt in (-0.21, 0.21):
            piece.seam(draw(piece, lambda v: v["y"] - 84 - tilt * v["x"]), 15, BAND)
        piece.seam(draw(piece, lambda v: v["y"] - 48), 11, BAND)
        piece.cut(draw(piece, lambda v: 48 - v["y"]), SKIN)
    piece.binding(piece.values["rise"], 13, BAND)

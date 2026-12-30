"""Sew casings, closures and loose trim onto a bra that has already been cut."""

import numpy as np

from complexion import fade
from corvane.bras_cups import wire
from corvane.bras_outline import BACK, FRONT, Line, beyond, copies, crease, inside, smooth, tape, whole
from underwear.flounces import Trim, spread, unit
from underwear.notions import anchor, fastener
from underwear.panels import BAND, BUTTON, CLOTH, LACE, STITCH

EVERY = (CLOTH, BAND, LACE)


def sew(piece, line, role=STITCH, base=(CLOTH,)):
    """Lay a tape of its own material onto the cloth, or also over the bands and laces named in base."""
    for kind in base:
        if (piece.material == kind).any():
            crease(piece, line, kind)
            piece.values["tape"] = -tape(piece, line)
            piece.cut(piece.values["tape"], role, kind)


def inlay(piece, insert):
    """Replace the cloth within a closed outline by another material on both halves."""
    for shape in copies((insert.shape,)):
        v = piece.values
        depth = inside(smooth(shape.points, closed=True), v["x"], v["y"]) - beyond(piece, shape.side)
        v["insert"] = -depth
        if insert.role == LACE:
            v["lace"] = np.where(depth > 0, np.clip(depth / 16, 0, 1), v.get("lace", np.ones(len(depth))))
        piece.cut(v["insert"], insert.role)


def finish(piece, cut):
    """Bind the edges, set off the straps and close the seams of the cups."""
    v = piece.values
    if cut.webbing != CLOTH:
        piece.cut(v["body"], cut.webbing)
    piece.binding(piece.values["hem"], cut.band, BAND)
    if cut.windows:
        piece.binding(piece.values["window"], 5, BAND)
    for insert in cut.inserts:
        inlay(piece, insert)
    width, role = cut.neck
    if width:
        v = piece.values
        v["rim"] = v["edge"] * (1 + (width / 3 - 1) * fade(0, -45, v["body"]) * (width > 3))
        piece.binding(v["rim"], width, role)
    if cut.wired:
        for line in copies((Line(wire(cut.cup), 4.5),)):
            sew(piece, line, BAND)
    for line in copies(cut.seams):
        sew(piece, line)
    for work in cut.work:
        work(piece)
    if cut.hooks:
        closure(piece, cut)
    if cut.sliders:
        adjusters(piece, cut)


def closure(piece, cut):
    """Fold the hook tape over the spine and set its rows of hooks."""
    top, low = (np.interp(0, *smooth(whole(line)).T) for line in (cut.rear, cut.tail))
    for x in (-11, 11):
        sew(piece, Line(((x, low), (x, top)), 2.4, BACK, False), STITCH, EVERY)
    for i in range(cut.hooks):
        height = low + (top - low) * (i + 0.5) / cut.hooks
        sew(piece, Line(((-5, height), (5, height)), 5, BACK, False), BUTTON, EVERY)


def adjusters(piece, cut):
    """Slip a flat metal slider onto every strap that runs over the shoulder."""
    for line in copies(cut.straps):
        if line.side == FRONT and line.points[-1][1] > 60:
            path = smooth(line.points)
            level = max(-14, path[:, 1].min() + 12)
            middle = np.interp(level, path[:, 1], path[:, 0])
            half = line.width / 2 + 1
            sew(piece, Line(((middle - half, level), (middle + half, level)), 5, FRONT, False), BUTTON, EVERY)


def stud(trim, x, height, scale=1, bow=False):
    """Pin a button or a tied bow to the front."""
    face, mix = anchor(trim.piece, height, x)
    values = trim.piece.values
    centre, normal = mix @ values["outer"][face], unit(mix @ values["normal"][face])
    across = unit(np.cross([0, 1, 0], normal))
    frame = np.array([across, np.cross(normal, across), normal])
    root = {key: mix @ values[key][face] for key in trim.data}
    for local, faces, role in fastener(bow):
        points = centre + local @ frame * 0.001 * scale
        trim.add(points, faces, role, spread(root, len(points)), np.zeros(len(points)))


def bow(height, scale=0.5, x=0):
    return lambda trim: stud(trim, x, height, scale, True)


def hooks(low, high, count, *, x=0):
    """Close the front with a row of flat hooks between two tapes."""
    def close(piece):
        for side in (-1, 1):
            sew(piece, Line(((x + 9 * side, low), (x + 9 * side, high)), 2.6, FRONT, False), STITCH, EVERY)
        for height in np.linspace(low + 9, high - 9, count):
            sew(piece, Line(((x - 4, height), (x + 4, height)), 5, FRONT, False), BUTTON, EVERY)
    return close


def tapes(role, *lines, base=(CLOTH,)):
    """Lay broad tapes over the finished cloth."""
    def lay(piece):
        for line in copies(lines):
            sew(piece, line, role, base)
    return lay


def buttons(*heights, scale=0.7, x=0):
    def pin(trim):
        for height in heights:
            stud(trim, x, height, scale)
    return pin


def ruffle(key, inset, length, *, side=None, level=None, **shape):
    """Gather a strip along the neckline, the hem or the straps."""
    def pin(trim):
        v = trim.piece.values
        keep = np.ones(len(v["x"]), bool)
        if side is not None:
            keep &= abs(v["back"] - side) < 0.5
        if level is not None:
            keep &= v["y"] > level
        trim.flounce(v[key] - inset, length, keep=keep, **shape)
    return pin


def pinned(piece, block, details):
    """Collect the loose trim, or return None when a bra has none."""
    if not details:
        return None
    trim = Trim(piece, block)
    for detail in details:
        detail(trim)
    return trim

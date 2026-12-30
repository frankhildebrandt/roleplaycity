"""Fray the cutoffs and tear real openings in the thigh and knee panels."""

import numpy as np

from bottoms.applique import panel
from bottoms.insets import split
from bottoms.night_shorts import fringe
from bottoms.night_trim import sample
from bottoms.sewing import garment
from complexion import fade
from dresses.shell import loops, unit
from tops.sewing import surface
from underwear.finish import fit_back, skin
from underwear.panels import BAND, CLOTH, LEGS, SKIN, STITCH


TEAR = 7


def doubled(piece, model, thickness, edge):
    """Turn a thin second ply behind each pocket bag or strap with identical skinning."""
    shell = surface(piece, model)
    faces = shell.faces[0]
    ids = np.unique(faces)
    rows = shell.rows[0][ids]
    rows[:, :3] -= thickness * unit(piece.values["normal"][ids])
    inside = shell.add(rows)
    shell.bindings.append((ids, inside))
    shell.panel(inside[np.searchsorted(ids, faces[:, ::-1])], CLOTH)
    for outline in loops(faces):
        shell.band(inside[np.searchsorted(ids, outline)], outline, edge)
    return shell


def pockets(pattern, cut):
    """Let two wide pocket bags hang free beneath the sloping front edges."""
    piece = pattern.blank(cut)
    v = piece.values
    fit_back(piece, pattern)
    _, cz = pattern.axis(v["d"])
    arc = np.arctan2(v["along"], cz - piece.points[:, 2])
    v["bag"] = (arc - 0.62) / 0.74
    piece.cut(100 * (1 - abs(v["bag"])), SKIN)
    piece.cut(27 - v["hem"], SKIN)
    v["lip"] = 223 - 34 * v["bag"] - 27 * v["bag"]**4 - v["d"]
    piece.cut(v["lip"], SKIN)
    piece.binding(v["lip"], 3, BAND)
    loose = fade(0, -89, v["hem"])
    width = 0.004 + loose * (0.008 + 0.003 * np.sin(6 * v["bag"]))
    v["outer"] = piece.points + width[:, None] * unit(v["normal"])
    shell = doubled(piece, pattern.model, 0.0012, BAND)
    shell.fall = np.zeros_like(piece.points)
    shell.fall[:, 1] = -0.005 * loose
    garment(shell, pattern.model, "streetShortsPockets", rise=0.001 * cut.rise)


def fray(shell, pattern):
    """Unpick the side seam and scuff the weft just above the raw front lip."""
    with panel(shell, pattern, fitted=True) as front:
        for side in (-1, 1):
            t = np.linspace(0, 1, 19)
            x = side * (0.029 + 0.104 * t)
            for i, depth in enumerate((116, 128, 138, 146)):
                d = depth - 59 * t + 2.5 * np.sin(5.3 * t + i) + 1.8 * np.cos(22 * t + side)
                start = (7 * i + 2 * side + 5) % 9
                span = slice(start, 18 - i)
                path = np.column_stack((x, pattern.hip - d * pattern.scale))[span]
                width = 0.0007 + 0.0028 * np.sin(33 * t[span] + 1.8 * i)**2
                broken = np.column_stack((np.zeros_like(width), width))
                front.patch(path - broken, path + broken, STITCH, columns=2)
    for edge in loops(shell.faces[0]):
        rim = shell.rows[0][edge]
        if rim[:, 1].mean() > pattern.hip:
            continue
        axis = rim[:, :3].mean(axis=0)
        roots = sample(np.vstack((rim, rim[0])), np.arange(93) / 93)
        for i, root in enumerate(roots):
            if (abs(root[0]) > 0.175 and i % 3) or (abs(root[0]) > 0.036 and i % 9 == 0):
                fringe(shell, root, axis, i)


def slit(x, d, centre, length, width, slant):
    """Keep long strips along the grain between unequal tears on the two legs."""
    t = (d - centre + slant * x + 3 * np.sin(x * 0.12)) / length
    drift = 5 * np.sin(5 * t) + 8 * t
    taper = 0.93 - 0.24 * t**4 + 0.11 * np.sin(4 * t + slant)
    return np.maximum(abs(x + drift) - width * taper, length * (abs(t) - 1))


def openings(piece):
    """Subdivide the front only so the scalloped outline survives the knee bend."""
    v = piece.values
    front = (v["rear"][piece.faces].mean(axis=1) < 0.41) & (v["d"][piece.faces].mean(axis=1) > 85)
    piece.material[~front & (piece.material == CLOTH)] = -4
    for level in (*range(154, 334, 13), *range(380, 582, 14)):
        split(piece, v["d"] - level)
    x, d = v["along"] * 1000, v["d"]
    side = np.sign(piece.points[:, 0])
    thigh = slit(x - 5, d, 226 + 16 * side, 76 + 4 * side, 40, 0.38 + 0.11 * side)
    knee = slit(x, d, 484 - 9 * side, 94 - 12 * side, 33, -0.29 - 0.09 * side)
    tears = np.minimum(thigh, knee) + 3 * np.sin(0.17 * x + d * 0.06) + 3 * np.sin(d * 0.18 + side)
    v["tear"] = tears
    piece.cut(tears, TEAR)
    piece.binding(v["tear"], 5, STITCH)
    piece.material[piece.material == -4] = CLOTH


def weft(view, rim):
    """Pin surviving white yarn into both edges before cutting away the denim beneath it."""
    y = rim[:, 1]
    for i, level in enumerate((0.16, 0.19, 0.78, 0.85)):
        height = y.min() + level * np.ptp(y)
        above = y > height
        cross = above != np.roll(above, 1)
        a, b = rim[cross, :2], np.roll(rim[:, :2], 1, axis=0)[cross]
        x = a[:, 0] + (b[:, 0] - a[:, 0]) * (height - a[:, 1]) / (b[:, 1] - a[:, 1])
        t = np.linspace(0, 1, 16)
        arc = np.linspace(x.min() - 0.002, x.max() + 0.002, len(t))
        slack = (0.004 + 0.002 * np.sin(i + t * 9)) * np.sin(t * np.pi)
        view.tape(np.column_stack((arc, height - slack)), 0.0018, STITCH, 0.002)


def unpick(shell, pattern):
    """Remove the four temporary inserts and expose the pale broken warp at each edge."""
    outside = shell.trim[0][:, 0] != TEAR
    holes = list(loops(shell.faces[0][~outside]))
    assert len(holes) == 4
    with panel(shell, pattern, fitted=True) as front:
        for edge in holes:
            weft(front, shell.rows[0][edge])
    shell.faces[0] = shell.faces[0][outside]
    shell.trim[0] = shell.trim[0][outside]
    for edge in holes:
        rim = shell.rows[0][edge]
        inner = rim.copy()
        inner[:, 2] += 0.002
        shell.band(edge, shell.add(inner), STITCH)
        roots = sample(np.vstack((rim, rim[0])), np.arange(79) / 79)
        middle = rim[:, :3].mean(axis=0)
        for i, root in enumerate(roots):
            if i % 4 == 0:
                continue
            thread = np.repeat(root[None], 3, axis=0)
            along = unit((middle - root[:3]) * [1, 1, 0])
            width = np.cross(along, [0, 0, 1]) * 0.0016
            thread[:, :3] += np.array([[-0.002], [0.004], [0.007 + 0.007 * np.sin(i)**2]]) * along
            thread[:, 2] -= [0.001, 0.002, 0]
            a, b = thread.copy(), thread.copy()
            a[:, :3] -= width
            b[:, :3] += width
            thread[:, 2] += 0.0009
            shell.facing([a, b], [STITCH], thread, closed=False)


def legs(pattern, cut):
    """Retain the original skin chart through the tears and tuck both ends behind intact cloth."""
    piece = pattern.blank(cut)
    piece.cut(piece.values["d"] - 109, SKIN)
    piece.cut(piece.values["d"] - 635, LEGS)
    skin(piece, pattern.model, "streetRippedLegs", LEGS)

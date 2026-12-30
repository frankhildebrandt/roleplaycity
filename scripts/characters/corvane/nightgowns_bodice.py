"""Sew the upper half of a nightgown on the continuous block and leave the seam for the falling panels."""

import numpy as np

from complexion import fade
from dresses import cuffs
from dresses.shell import Shell, loops, packed
from tops.edges import open_rim
from underwear.finish import skin
from underwear.panels import BAND, CLOTH, LACE, LEGS, SKIN, STITCH

from .nightgowns_pattern import outline
from .nightgowns_volume import shape


def draft(block, cut, hull):
    """Cut neck, sleeves and the lower seam into the shaped cloth."""
    piece = block.piece(block.values["points"][block.faces, 1].mean(axis=1) > block.hip + 0.070)
    x, y, z = piece.points.T
    v = piece.values
    side, drop, back = x * 175 / block.width, 1000 * (block.shoulder - y), fade(-0.055, 0.008, z)
    v.update(x=side, drop=drop, back=back)
    v["neck"], v["arm"] = outline(cut, piece.points, block.model.joints, side, drop, back)
    shape(piece, block, cut, hull)
    level = cut.seam - v["drop"]
    level[abs(level) < 4] = 0
    piece.cut(np.maximum(level, 1000 * abs(x) - 250), LEGS)
    for edge in ("arm", "neck"):
        piece.cut(v[edge], SKIN)
    return piece


def edges(piece, cut):
    """Sort the open rims into the lower seam, the necklines and the arms, left before right."""
    v = piece.values
    rings = list(loops(piece.faces[piece.material >= 0]))
    seam, = [ring for ring in rings if np.ptp(v["drop"][ring]) < 9 and abs(v["drop"][ring].mean() - cut.seam) < 5]
    others = sorted((ring for ring in rings if ring is not seam), key=lambda ring: v["x"][ring].mean())
    arms = [ring for ring in others if abs(v["x"][ring].mean()) > 110]
    assert len(arms) == 2 or not cut.sleeve, (len(others), len(arms))
    return seam, [ring for ring in others if not any(ring is arm for arm in arms)], arms


def under(piece, block, cut):
    """Export the bare skin with a strip that continues inside each sleeve."""
    v = piece.values
    if cut.sleeve:
        hang = np.where((abs(v["x"]) > 108) & (v["neck"] > 12), 0.001 * v["arm"], 1)
        for _ in range(2 if cut.sleeve < 0.7 else 1):
            cuffs.tuck(piece.points, piece.faces[piece.material != LEGS], (1, 2), block.model, cut, hang)
        depth = 85 if cut.style in cuffs.BELLS else 60
        piece.material[piece.material >= CLOTH] = CLOTH
        distance = np.maximum(v["arm"] - depth, 100 * (0.28 - v["sleeve"]))
        distance[abs(distance) < 3] = 0
        piece.cut(distance, SKIN)


def sew(block, cut, hull, line):
    """Return the shell, its lower seam, the neck rings, the arm rings and the piece for raised details."""
    piece = draft(block, cut, hull)
    if line:
        line(piece)
    v = piece.values
    seam, necks, arms = edges(piece, cut)
    level = block.shoulder - 0.001 * cut.seam
    v["outer"][seam, 1] = level
    fixed = necks if cut.sleeve else [*necks, *arms]
    for ring in fixed:
        piece.points[ring] += 0.35 * (v["outer"][ring] - piece.points[ring])
        v["outer"][ring] = piece.points[ring]
    shell = Shell()
    shell.add(packed(v["outer"], {key: v[key] for key in block.model.deltas}, v["weights"]))
    keep = piece.material >= 0
    trim = np.repeat(piece.material[keep, None], 3, axis=1)
    if LACE in piece.material:
        far = v["lace"][piece.faces[keep]] > 0.5
        trim = np.where((trim == LACE) & far, 5, trim)
    shell.panel(piece.faces[keep], trim)
    if cut.sleeve:
        for ring in arms:
            open_rim(shell, piece, ring, 0.0014, STITCH if cut.band[0] == STITCH else BAND,
                     lining=STITCH, movable=not cuffs.snug(cut))
    return shell, seam, necks, arms, piece


def expose(piece, block, cut, index):
    """Cut the covered skin away and export the rest for tattoos."""
    under(piece, block, cut)
    skin(piece, block.model, f"dressTrim{index}")

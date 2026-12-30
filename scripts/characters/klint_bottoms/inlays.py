"""Tailor flying side seams, cuff returns and knee darts on the welded block."""

import numpy as np

from bottoms.night_patterns import hip_room
from bottoms.volume import drape
from complexion import fade
from kaje.trousers import outseam
from sielkante.fit import reinforcement
from underwear.panels import BAND, STITCH


# Side sweep, number of half waves and width of the facing, in mm.
BRAID = {
    97: (0, 0, 4), 104: (0, 0, 22), 105: (0, 0, 32), 109: (17, 1, 10),
    110: (19, 1, 14), 111: (46, 3, 37), 113: (-30, 2, 22), 114: (32, 2, 9),
    118: (53, 2, 24), 122: (24, 1, 8), 123: (57, 1, 9), 126: (-24, 2, 11),
    132: (26, 1, 13), 133: (-9, 1, 12), 134: (-38, 1, 24), 136: (22, 1, 42),
    137: (42, 2, 17), 139: (-53, 1, 14), 140: (13, 3, 10), 143: (-24, 2, 24),
    149: (16, 2, 7), 151: (26, 1, 9), 152: (-34, 1, 19), 159: (0, 0, 12),
    160: (-40, 1, 13), 164: (34, 1, 12), 165: (-60, 2, 39), 166: (71, 3, 26),
    168: (57, 2, 27), 172: (47, 1, 29),
}

# Position above hem, slope and width of the cross-grain insert.
CUFF = {
    98: (63, 0, 4), 99: (52, 0, 6), 101: (37, 0, 4), 102: (68, 0, 8),
    106: (65, 0.39, 13), 108: (119, -0.57, 21), 115: (57, 0.3, 6),
    116: (83, -0.42, 12), 117: (86, 0, 17), 119: (163, 0.43, 36),
    121: (83, 0.25, 9), 124: (33, 0, 4), 127: (66, 0, 9), 129: (73, 0, 6),
    130: (58, -0.24, 12), 135: (96, -0.8, 23), 136: (42, 0, 9), 138: (108, 0.31, 8),
    141: (59, 0, 6), 142: (77, 0.42, 8), 143: (179, 0.63, 41), 144: (49, 0, 11),
    145: (77, 0, 24), 147: (81, -0.33, 14), 148: (77, 0, 26), 150: (46, 0, 5),
    153: (49, 0, 12), 154: (70, 0, 5), 157: (84, 0.45, 16), 161: (55, -0.23, 8),
    162: (55, 0, 5), 163: (63, 0, 8), 167: (98, -0.48, 23), 169: (152, 0.57, 28),
    170: (243, -0.85, 32), 171: (157, 0.59, 14), 172: (113, 0.55, 19),
}

GUARDS = {
    112: (362, 517, 40, -0.66, False), 116: (258, 586, 64, 0.56, False),
    119: (319, 549, 58, 0.38, True), 122: (367, 510, 43, -0.31, False),
    131: (405, 551, 53, -0.4, True), 141: (334, 547, 49, 0.31, False),
    143: (332, 583, 66, 0.67, True), 145: (250, 671, 57, -0.36, True),
    149: (298, 529, 52, 0.56, False), 171: (369, 532, 42, 0.49, True),
}


def tailor(pattern, piece, cut, index):
    """Split the seam lines before draping so the inlays carry matching joint weights."""
    v = piece.values
    if index in BRAID:
        sweep, waves, width = BRAID[index]
        edge = v["side"] + sweep * np.sin(waves * np.pi * v["d"] / cut.length)
        stripes = [(0, width, BAND)]
        if width >= 12:
            stripes.append((-width / 2 - 6, 4, STITCH))
        if index in (105, 133, 136, 159, 165):
            stripes.append((width + 7, width / 2, BAND))
        outseam(piece, edge, stripes)
    if index in CUFF:
        offset, slope, width = CUFF[index]
        piece.seam(v["hem"] - offset + slope * 1000 * v["along"], width, BAND)
    if index in GUARDS:
        reinforcement(piece, *GUARDS[index])
    if index in (111, 118, 126, 135, 137, 166, 168):
        for sign in (-1, 1):
            piece.seam(v["d"] - 440 + sign * (80 + 490 * v["along"]), 8, BAND)
    drape(pattern, piece, cut)
    hip_room(pattern, piece)
    if index in (98, 99, 102, 117, 129, 154, 162, 163):
        turn = fade(cut.hem + 4, cut.hem - 3, v["hem"])
        v["outer"] += (0.004 * turn)[:, None] * v["normal"]
    if index == 122:
        v["outer"][:, 1] += 0.044 * fade(120, 0, v["hem"]) * (piece.points[:, 0] > 0)
    if index == 170:
        turn = fade(125, 0, v["hem"])
        v["outer"][:, 1] += turn * (0.015 + 0.65 * (piece.points[:, 1] - v["outer"][:, 1]))
    if index == 107:
        peak = np.interp(v["x"], [0, 53, 134], [-5, 11, 0])
        v["backEase"][:, 1] += 0.001 * peak * v["rear"] * fade(60, 0, v["rise"])

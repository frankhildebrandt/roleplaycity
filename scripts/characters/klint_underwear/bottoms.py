"""Klint lower pieces, including running cuts, long liners and individually shaped side bands."""

import numpy as np

from backbord import briefs as active
from backbord.briefs import Cut as Leg
from underwear import briefs, finish, hems, notions, tangas, weights
from underwear.briefs import Cut
from underwear.panels import BAND, LEGS, STITCH
from underwear.shifts import INSERT, PIPING
from underwear.tangas import Cut as Wing

# Cut uses outer and inner hem heights. Leg follows knee distance, Wing uses front and rear widths.
CUTS = {
    # Alltag
    42: (Cut("boxer", 88, -193, -224, 28, 13, 5), "welt"),
    43: (Cut("shorts", 84, -221, -259, 29, 13, 10), "arc"),
    44: (Cut("hipster", 59, -58, -136, 19, 10), "petal"),
    45: (Cut("classic", 75, -24, -127, 13, 6), "bib"),
    46: (Cut("high", 107, 34, -128, 22, 7), "welt"),
    47: (Cut("waist", 112, -30, -141, 22, 10), "wave"),
    48: (Cut("retro", 105, -154, -189, 27, 16, 5), "dart"),
    49: (Cut("chevron", 99, -13, -134, 20, 9), "arc"),
    50: (Cut("double", 115, -8, -135, 13, 8), "bib"),
    51: (Cut("panty", 116, -81, -151, 34, 17), "petal"),
    52: (Cut("rib", 98, -164, -199, 19, 9, 4), "rib"),
    53: (Wing("wrap", 86, 51, 74, 15, (74, 114, 173), (93, 150, 171, 190)), "welt"),
    54: (Leg("boxer", 86, 26, 250, 13, 15), "dart"),
    55: (Leg("trunk", 64, 21, 189, 11), "arc"),
    56: (Leg("brief", 96, 20, 132, 9), "welt"),
    # Sport
    57: (Cut("cycle", 108, -310, -333, 42, 24), "rail"),
    58: (Cut("track", 97, -141, -223, 35, 10, 9), "arc"),
    59: (Cut("relay", 80, -219, -286, 21, 10), "sprint"),
    60: (Leg("sprint", 101, 41, 337, 25), "arc"),
    61: (Leg("split", 86, 28, 253, 12, 9), "rail"),
    62: (Leg("ski", 119, 43, 624, 42), "dart"),
    63: (Leg("liner", 110, 39, 373, 38), "rail"),
    64: (Leg("trunk", 78, 33, 201, 15), "sprint"),
    65: (Cut("double", 111, 14, -130, 18, 8), "arc"),
    66: (Cut("thermal", 115, -587, -610, 28, 33), "rail"),
    67: (Cut("saddle", 96, -279, -312, 28, 23), "gusset"),
    68: (Cut("cycle", 84, -369, -351, 27, 33), "dart"),
    69: (Cut("track", 70, -191, -258, 24, 17, 7), "sprint"),
    70: (Leg("sprint", 73, 28, 282, 19), "rail"),
    71: (Leg("split", 82, 35, 203, 15, 5), "arc"),
    # Schlicht
    72: (Cut("boxer", 62, -181, -199, 21, 8, 2), "dart"),
    73: (Cut("hipster", 42, -84, -152, 13, 6), "welt"),
    74: (Cut("classic", 80, -39, -136, 21, 9), "dart"),
    75: (Cut("high", 88, 30, -134, 14, 6), "arc"),
    76: (Cut("waist", 123, -9, -126, 28, 7), "welt"),
    77: (Cut("overlay", 68, -26, -137, 13, 9), "dart"),
    78: (Cut("retro", 93, -122, -164, 20, 9, 3), "welt"),
    79: (Cut("chevron", 82, 7, -128, 19, 6), "dart"),
    80: (Cut("tanga", 89, 46, -128, 19, 7), "arc"),
    81: (Cut("brazilian", 64, 3, -131, 12, 13), "welt"),
    82: (Cut("panty", 102, -107, -166, 25, 12), "dart"),
    83: (Wing("low", 58, 39, 53, 14, (53, 81, 132), (25, 69, 103, 140)), "welt"),
    84: (Wing("tee", 76, 52, 69, 12, (55, 81, 134), (8, 8, 8, 8)), "dart"),
    85: (Wing("piped", 115, 93, 104, 18, (61, 93, 157), (73, 112, 149, 181)), "welt"),
    86: (Leg("johns", 107, 24, 709, 59), "dart"),
    # Verspielt
    87: (Cut("hipster", 70, -74, -143, 23, 12), "wave"),
    88: (Cut("string", 97, 77, -132, 15, 6), "petal"),
    89: (Cut("retro", 122, -115, -172, 33, 14, 6), "wave"),
    90: (Wing("wrap", 106, 69, 91, 16, (64, 103, 162), (79, 134, 161, 179)), "petal"),
    91: (Cut("waist", 108, -44, -146, 24, 13), "bib"),
    92: (Cut("shorts", 75, -191, -238, 23, 19, 12), "wave"),
    93: (Cut("lace", 79, -33, -134, 25, 21), "petal"),
    94: (Cut("panty", 120, -91, -171, 31, 25), "wave"),
    95: (Cut("brazilian", 57, -22, -139, 14, 20), "petal"),
    96: (Wing("fork", 102, 47, 38, 13, (54, 74, 112), (9, 9, 24, 28)), "arc"),
    97: (Wing("shell", 70, 50, 59, 12, (79, 142, 187), (100, 158, 183, 189)), "wave"),
    98: (Wing("petal", 93, 76, 85, 29, (63, 94, 143), (26, 76, 116, 153)), "petal"),
    99: (Cut("classic", 59, -45, -140, 16, 11), "wave"),
    100: (Wing("vee", 100, 48, 69, 17, (57, 78, 125), (23, 45, 70, 110)), "dart"),
    101: (Wing("piped", 109, 88, 99, 14, (69, 109, 175), (78, 122, 159, 180)), "wave"),
    # Extravagant
    102: (Wing("petal", 106, 66, 87, 38, (52, 85, 136), (18, 60, 99, 138)), "fan"),
    103: (Cut("lace", 91, -17, -128, 34, 27), "wave"),
    104: (Wing("yoke", 110, 87, 101, 29, (53, 76, 107), (8, 8, 29, 90)), "fan"),
    105: (Wing("twin", 96, 45, 86, 9, (55, 78, 124), (8, 8, 8, 8)), "dart"),
    106: (Cut("waist", 124, 9, -138, 38, 14), "fan"),
    107: (Wing("fan", 89, 52, 71, 12, (54, 85, 133), (18, 53, 94, 132)), "fan"),
    108: (Leg("boxer", 105, 35, 290, 12, 14), "arc"),
    109: (Wing("shell", 63, 42, 57, 10, (70, 131, 174), (98, 152, 174, 182)), "petal"),
    110: (Wing("vee", 119, 53, 71, 19, (49, 69, 103), (15, 39, 57, 93)), "fan"),
    111: (Wing("fork", 121, 61, 35, 12, (53, 71, 110), (8, 8, 17, 25)), "dart"),
    112: (Wing("wrap", 99, 42, 79, 17, (60, 99, 154), (66, 121, 154, 168)), "fan"),
    113: (Cut("double", 122, 23, -129, 12, 8), "petal"),
    114: (Cut("tanga", 83, 55, -129, 17, 9), "fan"),
    115: (Wing("piped", 122, 101, 111, 28, (52, 77, 132), (56, 90, 121, 155)), "fan"),
    116: (Cut("retro", 108, -165, -215, 31, 20, 4), "bib"),
}


def panels(piece, cut, style):
    """Continue the flatlock seams through the briefs or down the leg of a racing liner."""
    v = piece.values
    x, y = abs(v["x"]), v["y"]
    if style == "welt":
        piece.seam(v["hem"] - cut.binding - 5 if isinstance(cut, Cut) else v["hem"] - 13, 2)
    elif style == "dart":
        piece.seam(x - 37 - 0.003 * (y + 53)**2 - 34 * v["back"], 3)
    elif style == "rail":
        v["rail"] = 1000 * piece.points[:, 2] + 30
        for offset in (-11, 11):
            piece.seam(v["rail"] + offset, 6, PIPING)
    elif style == "sprint":
        v["rush"] = 121 - x - 0.17 * y - 45 * np.exp(-((y + 159) / 58)**2)
        piece.seam(v["rush"] - 8, 4, PIPING)
        piece.cut(v["rush"], INSERT)
    elif style == "fan":
        v["ray"] = x - 0.39 * (y + 108)
        piece.seam(v["ray"], 5, BAND)
        piece.seam(v["ray"] + 0.17 * (v["y"] + 108), 3)
    elif style == "rib":
        piece.seam(114 - x - 0.28 * y, 7, BAND)
        piece.seam(v["hem"] - 19, 4)
    else:
        inset = {
            "wave": v["rise"] - 49 - 9 * np.cos(x / 16),
            "arc": v["rise"] - 48 - 0.0015 * x**2,
            "bib": 96 - x + 0.23 * y,
            "petal": 93 - x + 0.003 * (y + 10)**2,
            "gusset": x - np.interp(y, [-310, -133, -64, 87], [70, 37, 46, 83]),
        }
        v["inset"] = inset[style]
        piece.seam(v["inset"], 4, STITCH)
        if style != "arc":
            piece.cut(v["inset"], INSERT)


def bake(block, index):
    cut, style = CUTS[index]
    piece = block.piece(block.legs)
    weights.stride(piece, block, waist=(0.080, 0))
    finish.prepare(piece, block, getattr(cut, "ease", 0), lower=True, thickness=0.0007)
    if isinstance(cut, Wing):
        tangas.tailor(piece, block, cut)
    else:
        tangas.fit_waist(piece, block.hip)
        if isinstance(cut, Leg):
            active.outline(piece, block, cut)
            if cut.style in ("boxer", "brief"):
                active.fly(piece, cut)
            elif cut.style == "johns":
                active.fly(piece, cut)
                piece.seam(piece.values["hem"] - cut.binding - 10, 4)
            elif cut.style == "ski":
                active.winter(piece, block, cut)
            elif cut.style == "sprint":
                active.pocket(piece)
            else:
                active.sport(piece, cut)
        else:
            briefs.tailor(piece, block, cut)
    panels(piece, cut, style)
    hems.loosen(piece, getattr(cut, "ease", 0))
    finish.skin(piece, block.model, f"waist{index}")
    finish.skin(piece, block.model, f"legs{index}", LEGS)
    if cut.style in ("boxer", "retro", "lace", "chevron", "tanga"):
        notions.attach(piece, cut.style)
    hems.garment(piece, block.model, f"briefs{index}")

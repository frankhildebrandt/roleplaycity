"""Klint tops, measured at the shoulder in millimetres. Each row has its own draft and panel layout."""

import numpy as np

from underwear import bras, finish, notions, ties
from underwear.bras import Cut
from underwear.panels import BAND, BUTTON, STITCH
from underwear.shifts import INSERT, PIPING

# Front and back neckline, strap position and width, drop, underband, edging.
CUTS = {
    # Alltag
    28: (Cut("bustier", 61, 93, 88, 52, 234, 23, 8), "bib"),
    29: (Cut("bralette", 99, 138, 96, 27, 214, 21, 12), "petal"),
    30: (Cut("wire", 69, 144, 106, 23, 209, 15, 6), "cup"),
    31: (Cut("longline", 77, 117, 103, 27, 244, 22, 7), "fan"),
    32: (Cut("bandeau", 67, 94, 0, 0, 208, 21, 8), "wave"),
    33: (Cut("camisole", 72, 81, 95, 31, 295, 15, 7), "welt"),
    34: (Cut("wrap", 95, 112, 90, 40, 247, 26, 6), "bias"),
    35: (Cut("halter", 62, 153, 82, 31, 225, 28, 6), "sail"),
    36: (Cut("balconette", 65, 110, 117, 20, 214, 18, 15), "cup"),
    37: (Cut("sweetheart", 79, 125, 0, 0, 198, 10, 17), "petal"),
    38: (Cut("cross_front", 99, 101, 90, 34, 222, 23, 6), "fan"),
    39: (Cut("cross_back", 65, 143, 96, 32, 235, 27, 7), "welt"),
    40: (Cut("henley", 55, 55, 82, 55, 276, 17, 7), "placket"),
    41: (Cut("square", 83, 106, 101, 28, 225, 22, 7), "bib"),
    42: (Cut("zip", 53, 79, 86, 51, 218, 26, 8), "zip"),
    # Sport
    43: (Cut("sport", 44, 37, 76, 62, 246, 40, 7), "chevron"),
    44: (Cut("racer", 33, 18, 82, 54, 242, 31, 7), "sail"),
    45: (Cut("tank", 19, 16, 74, 73, 281, 31, 7), "dart"),
    46: (Cut("cross_back", 40, 129, 89, 39, 253, 41, 9), "arc"),
    47: (Cut("zip", 24, 27, 74, 77, 266, 44, 10), "zip"),
    48: (Cut("pulse", 30, 25, 82, 60, 242, 18, 9), "bias"),
    49: (Cut("bustier", 42, 65, 84, 55, 252, 45, 12), "sail"),
    50: (Cut("camisole", 54, 49, 90, 45, 269, 26, 9), "arc"),
    51: (Cut("cross_front", 79, 69, 86, 40, 240, 33, 7), "dart"),
    52: (Cut("one_shoulder", 51, 46, 75, 74, 256, 39, 9), "bias"),
    53: (Cut("sport", 17, 23, 78, 76, 216, 26, 12), "arc"),
    54: (Cut("racer", 62, 32, 77, 53, 206, 16, 11), "chevron"),
    55: (Cut("tank", 37, 28, 78, 59, 234, 36, 8), "sail"),
    56: (Cut("pulse", 20, 12, 80, 56, 278, 22, 7), "dart"),
    57: (Cut("zip", 66, 43, 90, 42, 234, 34, 6), "zip"),
    # Schlicht
    58: (Cut("bustier", 82, 136, 99, 33, 195, 13, 5), "welt"),
    59: (Cut("sport", 56, 72, 88, 55, 233, 28, 6), "dart"),
    60: (Cut("bralette", 116, 121, 102, 17, 197, 10, 7), "cup"),
    61: (Cut("wire", 83, 124, 114, 19, 203, 16, 4), "welt"),
    62: (Cut("longline", 56, 84, 95, 35, 274, 18, 5), "arc"),
    63: (Cut("bandeau", 78, 120, 0, 0, 181, 10, 5), "welt"),
    64: (Cut("racer", 46, 14, 81, 49, 228, 22, 6), "dart"),
    65: (Cut("camisole", 91, 102, 103, 19, 284, 10, 5), "arc"),
    66: (Cut("wrap", 109, 78, 96, 33, 214, 16, 6), "welt"),
    67: (Cut("halter", 36, 129, 74, 29, 196, 16, 5), "cup"),
    68: (Cut("balconette", 74, 131, 117, 18, 207, 10, 7), "dart"),
    69: (Cut("plunge", 121, 106, 98, 29, 218, 19, 6), "welt"),
    70: (Cut("sweetheart", 89, 113, 0, 0, 202, 14, 8), "cup"),
    71: (Cut("cross_back", 86, 157, 97, 23, 204, 14, 4), "arc"),
    72: (Cut("square", 60, 72, 89, 46, 243, 14, 6), "welt"),
    # Verspielt
    73: (Cut("bralette", 106, 145, 106, 19, 232, 24, 17), "wave"),
    74: (Cut("sweetheart", 76, 102, 0, 0, 214, 24, 10), "fan"),
    75: (Cut("camisole", 77, 129, 105, 18, 266, 16, 10), "petal"),
    76: (Cut("wrap", 89, 92, 81, 49, 241, 24, 14), "wave"),
    77: (Cut("balconette", 62, 117, 121, 23, 193, 13, 12), "fan"),
    78: (Cut("bandeau", 61, 102, 0, 0, 193, 11, 7), "petal"),
    79: (Cut("wire", 76, 137, 103, 26, 221, 23, 10), "wave"),
    80: (Cut("longline", 80, 122, 114, 21, 267, 35, 10), "petal"),
    81: (Cut("halter_v", 97, 146, 78, 27, 230, 29, 8), "fan"),
    82: (Cut("keyhole", 12, 87, 87, 40, 216, 19, 6), "arc"),
    83: (Cut("halter", 55, 161, 81, 20, 237, 28, 6), "wave"),
    84: (Cut("bustier", 78, 128, 99, 29, 220, 22, 11), "petal"),
    85: (Cut("henley", 38, 26, 77, 63, 259, 11, 6), "placket"),
    86: (Cut("cross_front", 95, 132, 95, 27, 235, 27, 6), "wave"),
    87: (Cut("one_shoulder", 30, 75, 95, 42, 229, 24, 7), "petal"),
    # Extravagant
    88: (Cut("plunge", 143, 142, 110, 19, 233, 32, 10), "fan"),
    89: (Cut("balconette", 81, 139, 123, 14, 222, 22, 26), "petal"),
    90: (Cut("keyhole", 4, 114, 91, 32, 251, 36, 8), "fan"),
    91: (Cut("one_shoulder", 60, 52, 104, 35, 214, 17, 6), "sail"),
    92: (Cut("longline", 69, 133, 111, 20, 286, 39, 11), "wave"),
    93: (Cut("halter_v", 123, 162, 73, 23, 224, 18, 9), "fan"),
    94: (Cut("bandeau", 78, 113, 0, 0, 224, 32, 15), "bias"),
    95: (Cut("sweetheart", 84, 131, 0, 0, 229, 20, 17), "wave"),
    96: (Cut("cross_front", 106, 124, 99, 25, 224, 25, 7), "arc"),
    97: (Cut("cross_back", 96, 158, 99, 27, 219, 21, 6), "fan"),
    98: (Cut("wrap", 115, 107, 96, 26, 265, 33, 10), "sail"),
    99: (Cut("halter", 74, 159, 80, 22, 217, 14, 11), "bias"),
    100: (Cut("bralette", 121, 161, 105, 16, 222, 15, 18), "petal"),
    101: (Cut("wire", 85, 151, 110, 16, 213, 17, 14), "fan"),
    102: (Cut("square", 92, 122, 109, 29, 262, 25, 8), "chevron"),
}


def panels(piece, cut, style):
    """Split the surface along shaped princess seams, a yoke, or a functioning placket line."""
    v = piece.values
    x, y, back = v["x"], v["y"], v["back"]
    if style in ("zip", "placket"):
        v["tape"] = abs(x) + 145 * back
        if style == "placket":
            v["tape"] = np.maximum(v["tape"], -y - 162)
        piece.seam(v["tape"] - 16, 3)
        piece.cut(v["tape"] - 12, BAND)
        if style == "zip":
            piece.cut(v["tape"] - 3, BUTTON, BAND)
            piece.cut(np.maximum(v["tape"] - 6, abs(v["y"] + cut.front + 21) - 12), BUTTON, BAND)
            piece.cut(v["tape"] - 1, STITCH, BUTTON)
        return
    if style == "welt":
        piece.seam(v["neck"] - cut.binding - 5, 2)
        return
    if style == "fan":
        v["ray"] = abs(x) - 0.53 * (y + cut.drop) - 6
        piece.seam(v["ray"], 5, BAND)
        piece.seam(v["ray"] + 0.25 * (v["y"] + cut.drop), 3)
        return
    contours = {
        "bib": -y - cut.front - 35 + 0.26 * abs(x),
        "cup": abs(x) - 68 - 0.32 * (y + 120) - back * 33,
        "wave": v["hem"] - cut.band - 18 - 10 * np.cos(x / 17),
        "arc": v["hem"] - cut.band - 12 - 0.0014 * x**2,
        "petal": 126 - abs(x) - 0.003 * (y + 111)**2,
        "bias": y + 121 - 0.49 * x,
        "dart": 99 - abs(x) + 0.003 * (y + 143)**2,
        "sail": 127 - abs(x - 0.41 * (y + 122)),
        "chevron": -y - 127 + 0.53 * abs(x),
    }
    v["joining"] = contours[style]
    if cut.style == "one_shoulder":
        v["joining"] += 2 if style == "sail" else -2
    if style in ("arc", "dart", "cup"):
        piece.seam(v["joining"], 3)
    else:
        piece.seam(v["joining"], 4, PIPING if style in ("chevron", "sail") else STITCH)
        piece.cut(v["joining"], INSERT)


def bake(block, index):
    cut, style = CUTS[index]
    piece = block.piece(block.torso)
    finish.prepare(piece, block, thickness=0.00085)
    bras.tailor(piece, block, cut)
    panels(piece, cut, style)
    finish.skin(piece, block.model, f"torso{index}")
    if cut.style in ("henley", "wire", "bralette", "balconette", "bandeau"):
        notions.attach(piece, cut.style)
    finish.garment(piece, block.model, f"bra{index}")
    if cut.style in bras.HALTERS:
        ties.tie(piece, block).export(f"braTrim{index}")

"""Insert opaque colour blocks into the fabric itself, including back and side views."""

import numpy as np

from underwear.panels import BAND, STITCH
from swimwear.tailor import EDGE


def twin(piece, distance, width, offset):
    """Run a narrow parallel welt along the broad stripe."""
    piece.values["stripe"] = distance
    piece.seam(distance, width, EDGE)
    piece.seam(piece.values["stripe"] - offset, 6, EDGE)


def suits(piece, style):
    """Give the classic cut a wave belt and the two performance cuts different side panels."""
    v = piece.values
    x, y = v["x"], v["y"]
    if style == "pool":
        twin(piece, v["h"] - 144 - 27 * np.sin(x * 0.016), 21, 22)
    elif style == "bias":
        twin(piece, y + 216 - 0.78 * x, 72, -55)
    elif style == "race":
        curve = np.interp(v["h"], [-310, -150, 25, 177, 321, 445], [174, 143, 95, 106, 118, 166])
        v["lane"] = curve - v["side"]
        piece.cut(v["lane"], EDGE)
        piece.seam(v["lane"] - 12, 5, EDGE)
        piece.seam(v["leg"] - 35, 5, BAND)
    elif style == "dress":
        piece.seam(v["h"] - 148, 32, EDGE)
        piece.seam(v["neck"] - 23, 5, EDGE)


def bikinis(piece, style):
    """Carry the upper motif into the matching belt, hip inset or leg band."""
    v = piece.values
    x, y, h = abs(v["x"]), v["y"], v["h"]
    if style == "triangle":
        piece.seam(v["neck"] - 12, 3, BAND)
        piece.cut(np.maximum(114 - v["side"], v["h"] - 85), EDGE)
    elif style == "bandeau":
        piece.cut(np.maximum(x - 14 - 0.26 * abs(y + 146) + 52 * v["rear"], -y - 230), EDGE)
        piece.seam(v["h"] + 20 - 0.29 * v["side"], 13, EDGE)
    elif style == "square":
        piece.cut(np.maximum(108 + 0.17 * h - v["side"], h - 156), EDGE)
        piece.seam(v["h"] - 93, 5, EDGE)
    elif style == "racer":
        twin(piece, y + 161 - 0.42 * x, 29, -29)
        piece.cut(np.maximum(132 - v["side"], v["h"] - 104), EDGE)
    elif style == "retro":
        piece.seam(v["leg"] - 24, 6, EDGE)
        piece.seam(v["h"] - 71, 8, EDGE)
    elif style == "tank":
        curve = 91 + 0.0015 * (y + 235)**2
        piece.cut(np.maximum(curve - x, -y - 370), EDGE)
        piece.seam(v["hem"] - 24, 6, EDGE)
    elif style == "laced":
        piece.seam(np.maximum(x - 25, -y - 201), 13, EDGE)
        piece.cut(np.maximum(123 - v["side"], v["h"] - 88), EDGE)
    elif style == "string":
        piece.cut(np.maximum(103 - v["side"], v["h"] - 84), EDGE)
    elif style == "slim":
        piece.cut(np.maximum(x - 12 + 40 * v["rear"], -y - 214), EDGE)
        piece.seam(np.maximum(v["rise"] - 18, 107 - v["side"]), 6, EDGE)


def beach(piece, style):
    """Split the warm-up top, square-leg shorts, pocketed boardshorts and raglan sleeves."""
    v = piece.values
    x, y, h = v["x"], v["y"], v["h"]
    if style == "brief":
        piece.cut(np.minimum(-y - 95, np.maximum(86 - v["side"], h - 80)), EDGE)
        piece.seam(v["y"] + 114, 7, EDGE)
    elif style == "boxer":
        piece.cut(np.minimum(-y - 122 + 0.26 * abs(x), np.maximum(137 - v["side"], h - 94)), EDGE)
        piece.seam(v["leg"] - 27, 8, EDGE)
    elif style == "board":
        twin(piece, np.maximum(v["leg"] - 131 - 0.22 * x, x + 23), 40, -37)
        piece.seam(v["y"] + 228 + 33 * np.cos(v["x"] * 0.019), 7, EDGE)
    elif style == "guard":
        raglan = 104 - abs(x) - 0.71 * y
        piece.cut(np.maximum(raglan, 110 - h), EDGE)
        twin(piece, v["h"] + 75 + v["x"] * 0.23, 16, -18)


def neoprene(piece, block, style):
    """Follow the shoulder and knee pivots with flexible yokes and reinforced pads."""
    v = piece.values
    x, y = abs(v["x"]), v["y"]
    if style == "shorty":
        panel = np.interp(v["h"], [-333, -146, 10, 175, 320, 382], [163, 147, 129, 83, 106, 190])
        piece.cut(panel - v["side"], EDGE)
        piece.seam(v["arm"] - 37, 7, BAND)
    elif style == "surf":
        piece.cut(np.maximum(-y - 140 + 0.34 * x, x - 222), EDGE)
        piece.seam(v["y"] + 155 - 0.34 * abs(v["x"]), 6, EDGE)
        knee = block.model.joints["calf_r"]
        v["pad"] = np.hypot(v["side"] - knee[0] * 1000, (v["points"][:, 1] - knee[1]) * 630)
        v["pad"] += 1.65 * np.maximum(0, 1000 * (v["points"][:, 2] - knee[2]) + 27)
        piece.seam(v["pad"] - 56, 10, EDGE)
        piece.cut(v["pad"] - 44, BAND)
        piece.seam(v["leg"] - 42, 7, EDGE)
        piece.seam(v["arm"] - 42, 7, EDGE)

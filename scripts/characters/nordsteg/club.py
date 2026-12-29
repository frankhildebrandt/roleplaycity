"""Klangbeton. Knit ribbing, folded satin, insulated channels and club hardware."""

import numpy as np

from coats.badges import Badge
from coats.baltic_parts.panels import hemline, reshape
from coats.rider_parts.panels import stripes
from coats.shift_parts.panels import zip_track
from complexion import fade
from needlework import FACING, embroidery, piping
from trade.trim import snap
from underwear.panels import BAND, BUTTON, STITCH

from .marks import meter
from .pattern import bevel, gather
from .trim import buckle, buttons, slider, welt


NEON = 12


def letterman(piece, cut):
    """Sew contrasting set-in sleeves to a roomy wool body and stripe the waist and cuffs."""
    v = piece.values
    v["rib"] = np.minimum(v["wrist"], v["hem"])
    piece.cut(v["rib"] - 33, FACING, BAND)
    piece.cut(v["rib"] - 21, BAND, FACING)
    piece.seam(97 * v["arm"] - 55, 6, STITCH)
    piece.cut(57 - 97 * v["arm"], BAND)
    gather(piece, cut, 13, 14)
    hemline(piece, 12 * v["back"])


def blockparty(front, back, gap):
    """Repeat the housing blocks as a chest monogram and an oversized chenille badge."""
    buttons(front, gap, np.linspace(54, 461, 7), 7.6, offset=12)
    meter(front, -116, 113, 1.36)
    meter(back, 0, 184, 4.65)
    for side in (-1, 1):
        welt(front, (side * 144, 279), (side * 84, 390), 23)
        piping(back, [(side * 29, 294), (side * 68, 294), (side * 104, 277)], 7, BAND, 2)


def souvenir(piece, cut):
    """Run a raglan stripe down the satin sleeve and gather the cut close to the waist."""
    v = piece.values
    zip_track(piece)
    v["raglan"] = abs(v["x"]) - 121 - 0.41 * np.minimum(v["y"], 139)
    piece.seam(v["raglan"], 8, BUTTON)
    piece.cut(3 - v["raglan"], FACING)
    piece.seam(v["hem"] - cut.hem - 9, 5, STITCH)
    gather(piece, cut, 9, 11)
    hemline(piece, 17 * fade(152, 49, abs(v["x"])) * (1 - v["back"]))


def heron(back):
    """Embroider a paper heron with one high wing and a long broken reflection."""
    badge = Badge(back, 0, 166)
    embroidery(badge, [(-101, -68, -65), (-48, -56, -22), (11, -30, 23), (22, -24, 28)], BUTTON, 2.0)
    embroidery(badge, [(-71, 72, 76), (-38, 21, 64), (14, -29, 27), (32, -19, 4)], BUTTON, 2.8)
    embroidery(badge, [(-13, -110, -105), (8, -69, 13), (19, -36, 34),
                       (31, -23, 12), (44, -9, -1)], BUTTON, 4.1)
    piping(back, [(16, 183), (68, 152), (86, 128), (122, 136)], 11, BUTTON, 3.9)
    piping(back, [(-48, 91), (2, 170), (-9, 193), (36, 181)], 4, FACING, 5.2)
    piping(back, [(-92, 238), (-21, 238), (17, 253), (82, 253)], 4, BUTTON, 2.2)
    piping(back, [(-53, 269), (7, 269)], 5, BUTTON, 2.2)


def platter(front, back, gap):
    """Point the pocket openings and the smaller folded wings towards the zip."""
    heron(back)
    slider(front, gap, 389)
    for side in (-1, 1):
        welt(front, (side * 137, 278), (side * 76, 353), 12)
        piping(front, [(side * 79, 136), (side * 103, 113), (side * 144, 126)], 8, BUTTON, 2.6)
        piping(front, [(side * 96, 143), (side * 108, 132), (side * 135, 140)], 5, BAND, 2.4)
    meter(back, 0, 333, 0.77)


def baffles(piece, cut):
    """Pad wide offset channels below a flat yoke while keeping the zip and armholes flat."""
    v = piece.values
    zip_track(piece)
    arm = fade(0.13, 0.79, v["arm"])
    v["channel"] = (1 - arm) * (v["y"] + 0.12 * abs(v["x"])) + arm * (v["along"] + 37)
    piece.cut(v["channel"] - 112, FACING)
    for level in range(119, 535, 101):
        piece.seam(v["channel"] - level, 4, STITCH)
    radius = np.hypot(abs(v["x"]) - 175, v["y"] - 97)
    loft = np.sin(np.pi * (v["channel"] - 119) / 101)**2
    loft *= fade(119, 152, v["channel"]) * fade(27, 81, radius) * fade(16, 74, v["gap"])
    loft *= fade(24, 64, v["wrist"]) * fade(22, 75, v["hem"])
    reshape(piece, (loft * (0.014 - 0.007 * v["arm"]))[:, None] * v["clothNormal"])
    hemline(piece, 21 * v["back"] - 26 * (1 - v["back"]))


def subwoofer(front, back, gap):
    """Set broad zip pockets clear of the deep hem. Unequal cord ends hang below the hood."""
    slider(front, gap, 479, shift=5)
    meter(front, -112, 62, 1.12)
    for side in (-1, 1):
        welt(front, (side * 136, 310), (side * 87, 427), 19, zippered=True)
        end = (side * 80, 183 - side * 16)
        piping(front, [(side * 89, -12), (side * 76, 68), end], 5.4, BAND, 3.3)
        snap(front, *end, 5, 4.4, FACING)


def harness(piece, cut):
    """Slice the short waist on a bias and follow the opposite diagonal with a luminous seam."""
    v = piece.values
    bevel(piece, [(0, 0), (64, 13), (201, -8), (352, -4)])
    zip_track(piece)
    stripes(piece, (113, 19, FACING), (129, 5, NEON))
    v["sash"] = v["y"] + 0.51 * v["x"] - 119 + 168 * v["arm"]
    piece.seam(v["sash"], 26, FACING)
    piece.seam(v["sash"] + 20, 4, NEON)
    hemline(piece, 0.19 * v["x"] + 13 * v["back"])
    ease = fade(118, 28, v["hem"]) * v["back"] * fade(0.5, 0.1, v["arm"])
    reshape(piece, ease[:, None] * [0, 0, 0.008])


def laser(front, back, gap):
    """Thread a short webbing harness through the two sliders at the clavicle."""
    slider(front, gap, 301, shift=-5)
    for s in (-1, 1):
        piping(front, [(s * 126, -29), (s * 113, 83), (s * 138, 179)], 23, FACING, 3)
        buckle(front, s * 114, 85, 26, 30)
        piping(front, [(s * 135, 212), (s * 101, 266), (s * 87, 268)], 5, NEON, 2.6)
    meter(back, 0, 223, 1.94)


def softshell(piece, cut):
    """Wrap a reinforced yoke around the armholes and give the elbow a separate insert."""
    v = piece.values
    zip_track(piece)
    v["yoke"] = v["y"] + 0.29 * abs(v["x"]) - 144 - 20 * v["back"]
    piece.cut(v["yoke"], FACING)
    piece.seam(v["yoke"] - 7, 2.6)
    elbow = abs(v["along"] - 245) - 63 + 95 * (1 - v["arm"])
    piece.cut(np.maximum(elbow, 25 - v["outer"][:, 2] * 1000), FACING)
    hemline(piece, 31 * v["back"] - 14 * fade(115, 177, abs(v["x"])))


def bouncer(front, back, gap):
    """Keep the radio loop, upright Napoleon pocket and gloved hand openings within reach."""
    slider(front, gap, 388)
    welt(front, (-91, 91), (-89, 209), 12, zippered=True)
    meter(front, 113, 138, 0.81)
    piping(front, [(101, 34), (142, 34)], 16, BAND, 2.4)
    piping(front, [(109, 21), (109, 47)], 6, FACING, 3.8)
    for side in (-1, 1):
        welt(front, (side * 135, 249), (side * 104, 373), 13, zippered=True)
        piping(back, [(side * 108, 164), (side * 84, 289), (side * 116, 394)], 3, BAND, 1.9)

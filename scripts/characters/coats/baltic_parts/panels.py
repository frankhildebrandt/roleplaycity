"""Shape the hems and join fabric panels before turning the edges and pinning the trim."""

import numpy as np

from complexion import fade
from gltf import normals
from source import BONES
from underwear.panels import BAND, BUTTON, STITCH
from underwear.weights import blend


def reshape(piece, offset):
    """Preserve the interpolated normals at untouched edges, particularly the narrow cuffs."""
    v = piece.values
    v["outer"] += offset
    moved = np.any(offset, axis=1)
    v["clothNormal"][moved] = normals(v["outer"], piece.faces)[moved]


def zip_track(piece):
    """Run the metal teeth along the open edge of each facing."""
    piece.cut(piece.values["gap"] - 4, BUTTON, BAND)


def lap(piece, cut):
    """Lift each open front over the nearer thigh as the wearer sits or takes a long stride."""
    v = piece.values
    x, _, z = v["outer"].T
    front = fade(0.018, -0.115, z) * fade(0.30, 0.06, v["arm"])
    lift = 0.90 * fade(0, 130, cut.drop) * fade(125, -40, v["hem"] - cut.drop)
    blend(v["weights"], BONES, front * lift, thigh_l=x < 0, thigh_r=x >= 0)


def hemline(piece, drop):
    """Blend a change in hem length through the lower body, leaving the sleeves in place."""
    v = piece.values
    amount = fade(168, 0, v["hem"]) * fade(0.35, 0.06, v["arm"])
    reshape(piece, (drop * amount)[:, None] * [0, -0.001, 0])


def rain(piece, cut):
    """Lift the curved storm yoke and round the corners of the shorter front."""
    lap(piece, cut)
    v = piece.values
    piece.seam(v["wrist"] - cut.cuff - 6, 4)
    v["shield"] = v["y"] + 0.0026 * v["x"]**2 + 220 * (1 - v["back"]) - 143
    piece.seam(v["shield"], 9, BAND)
    lift = fade(-88, -15, v["shield"]) * fade(18, -5, v["shield"])
    reshape(piece, 0.009 * lift[:, None] * v["clothNormal"])
    hemline(piece, 28 * v["back"] - 36 * fade(68, 0, v["gap"]) * (1 - v["back"]))


def regatta(piece, cut):
    """Let one diagonal colour break cross the chest, back and both upper sleeves."""
    zip_track(piece)
    v = piece.values
    arm = fade(0.10, 0.75, v["arm"])
    diagonal = v["y"] - 0.34 * v["x"]
    v["sail"] = (1 - arm) * diagonal + arm * (v["along"] - 41 * np.sign(v["x"]))
    piece.cut(v["sail"] - 95, BAND)
    piece.seam(v["sail"] - 110, 8)
    piece.seam(v["wrist"] - cut.cuff - 19, 13, BAND)


def shipyard(piece, cut):
    """Turn up a double cuff and join the square yoke along the shoulder blades."""
    lap(piece, cut)
    v = piece.values
    piece.seam(v["wrist"] - cut.cuff - 8, 5)
    piece.seam(np.maximum(v["y"] - 72, 0.38 * abs(v["x"]) - 61 + 94 * (1 - v["back"])), 5)


def fishtail(piece, cut):
    """Draw two points either side of the centre seam, with a much shorter front."""
    lap(piece, cut)
    v = piece.values
    piece.seam(v["y"] - 296 - 180 * v["arm"], 18, BAND)
    x = abs(v["outer"][:, 0]) * 1000
    tails = np.interp(x, [0, 68, 182, 232], [-50, 61, -22, -36])
    hemline(piece, tails * v["back"] - 54 * (1 - v["back"]))


def quilt(piece, cut):
    """Continue the padded chevrons around the arms and taper them before the zip and ribbing."""
    zip_track(piece)
    v = piece.values
    arm = fade(0.14, 0.82, v["arm"])
    bias = v["y"] + 0.34 * abs(v["x"])
    v["channel"] = (1 - arm) * bias + arm * (v["along"] + 48)
    for level in range(84, 502, 69):
        piece.seam(v["channel"] - level, 4, STITCH)
    loft = np.sin(np.pi * (v["channel"] - 84) / 69)**2
    loft *= fade(38, 101, np.hypot(abs(v["x"]) - 175, v["y"] - 102))
    loft *= fade(18, 54, v["gap"]) * fade(9, 64, v["channel"])
    loft *= fade(cut.cuff, cut.cuff + 43, v["wrist"]) * fade(cut.hem, cut.hem + 39, v["hem"])
    loft *= 0.009 - 0.004 * v["arm"]
    reshape(piece, loft[:, None] * v["clothNormal"])


def trench(piece, cut):
    """Set a narrow cuff strap and a centre vent below the back belt."""
    lap(piece, cut)
    v = piece.values
    piece.seam(v["wrist"] - cut.cuff - 17, 18, BAND)
    hemline(piece, -72 * v["back"] * fade(47, 0, 1000 * abs(v["outer"][:, 0])))


def cutter(piece, cut):
    """Extend the contrast at each armhole into a broad shoulder guard."""
    zip_track(piece)
    v = piece.values
    piece.cut(131 - abs(v["x"]) + 0.16 * v["y"], BAND)
    piece.seam(v["hem"] - cut.hem - 8, 5)


def duffle(piece, cut):
    """Carry the yoke around the upper arms and split off a second cuff band."""
    lap(piece, cut)
    v = piece.values
    piece.seam(v["y"] + 0.23 * abs(v["x"]) - 111, 7, BAND)
    piece.seam(v["wrist"] - cut.cuff - 25, 16, BAND)


def shell(piece, cut):
    """Cut the short jacket away over the ribs into a pair of curved front points."""
    v = piece.values
    piece.seam(v["wrist"] - cut.cuff - 10, 5)
    x = abs(v["outer"][:, 0]) * 1000
    hemline(piece, 43 * fade(146, 63, x) * (1 - v["back"]) - 23 * fade(117, 170, x))


def pontoon(piece, cut):
    """Cut an angled contrast hem and carry a pair of narrow tapes around each arm."""
    v = piece.values
    for offset in (10, 24):
        piece.seam(v["wrist"] - cut.cuff - offset, 6, BAND)
    hemline(piece, -0.23 * v["x"])


def marsh(piece, cut):
    """Round the shirt tails and reinforce the shoulder seams against the rain."""
    lap(piece, cut)
    v = piece.values
    piece.seam(abs(v["x"]) - 133 - 0.42 * v["y"], 7, BAND)
    hemline(piece, 19 * v["back"] - 33 * fade(114, 191, abs(v["x"])))

"""Finish the tops 263-275, each in the idea of the suspender belt it is sold with."""

import numpy as np

from complexion import fade
from corvane.garters_belts import above, below, edged, front, rear, side, within
from corvane.garters_bodices import bridge, refine, track
from gltf import normals
from underwear import atelier, ties
from underwear.panels import BAND, CLOTH, SKIN

CUP = 68, -110


def raised(v):
    """Positive where the finished cloth lies, above every hem and below every neckline."""
    return np.minimum(np.minimum(v["neck"], v["arm"]), v["hem"]) - 2


def shape(piece, heights):
    """Move the cloth of a moulded cup forward and turn its shading with it."""
    v = piece.values
    cloth = piece.faces[piece.material >= 0]
    v["outer"][:, 2] -= 0.001 * heights
    formed = normals(v["outer"], cloth)
    share = np.clip(heights / 2, 0, 1)[:, None]
    v["normal"] = v["normal"] * (1 - share) + formed * share


def bullet(piece, trim):
    """Form pointed cups with rows of circular stitching."""
    refine(piece, *CUP, 63)
    v = piece.values
    reach = np.hypot(side(v) - CUP[0], v["y"] - CUP[1]) + 300 * v["back"]
    tip = 6 if trim.block.model.gender == "male" else 15
    shape(piece, tip * (1 - fade(-22, 60, reach)) / (1 - fade(-22, 60, np.zeros(1))))
    for radius in (35, 50):
        v = piece.values
        piece.seam(np.hypot(side(v) - CUP[0], v["y"] - CUP[1]) - radius + 300 * v["back"], 2.2)
    trim.tie(0, -112, 1.2, lift=1)


def longline(piece, trim):
    """Bone a straight long bodice and carry it on wide straps set far out."""
    for start in (18, 58, 98, 134):
        v = piece.values
        piece.seam(side(v) - start - 0.10 * (v["y"] + 190), 5, BAND)
    bridge(piece, *track(lambda v: side(v) - 119, 17), lambda v: v["y"] + 112)
    trim.tie(0, -98, 1.3)


def side_laced(piece, trim):
    """Flatten the front with vertical tucks and lace both sides, as in the twenties."""
    for x in (12, 24, 36, 48):
        v = piece.values
        piece.seam(side(v) - x + 300 * v["back"], 2)
    piece.values["seam"] = 1000 * piece.points[:, 2] + 40
    atelier.lacing(piece, "y", "seam", -222, -132, 16, (side(piece.values) < 88).astype(float))
    bridge(piece, *track(lambda v: side(v) - 91, 13), lambda v: v["y"] + 95, role=CLOTH)
    for hand in (-1, 1):
        trim.tie(hand * 88, -76, 1.1, ribbons=46)


def halter(piece, trim):
    """Open a drop below the throat and tie the straps at the nape."""
    refine_drop(piece, -100, 27)
    trim.buttons((0, -58), scale=0.9, lift=1)
    ties.bow(trim)


def refine_drop(piece, y, size):
    """Cut a drop into the middle of the front and bind it."""
    height = piece.values["y"] - y
    piece.values["window"] = np.hypot(side(piece.values) * (1.5 + 0.02 * height), height) - size + 300 * piece.values["back"]
    piece.cut(piece.values["window"], SKIN)
    piece.binding(piece.values["window"], 6, BAND)


def off_shoulder(piece, trim):
    """Let two tiers of ruffles fall over the bust and both upper arms."""
    v = piece.values
    trim.flounce(v["neck"] - 30, 42, flare=0.22, fold=5, pitch=36, step=0.006, keep=v["arm"] > 40)
    trim.flounce(v["neck"] - 5, 50, flare=0.30, fold=5, pitch=36, step=0.006)
    trim.band(lambda v: v["neck"] - 5, 9, lift=2.4)
    trim.tie(0, -100, 1.8, ribbons=64, lift=5)


def yoke(piece, trim):
    """Set a yoke of narrow bars above full cups."""
    inside = lambda v: 110 - side(v)
    for height in (-72, -46, -20):
        bridge(piece, *track(lambda v: v["y"] - height - 0.0009 * v["x"]**2, 9), inside, front)
    upright = track(lambda v: side(v) - 26, 9)
    bridge(piece, *upright, below(-20), above(-112), front)
    bridge(piece, *upright, below(-40), above(-130), rear)
    bridge(piece, *track(lambda v: v["y"] + 44, 9), inside, rear)


def ribbon_back(piece, trim):
    """Leave the front plain and cross three pairs of ribbons over the open back."""
    piece.seam(side(piece.values) - 74 - 0.2 * (piece.values["y"] + 130) + 300 * piece.values["back"], 3)
    for middle in (-40, -84, -128):
        for lean in (-1, 1):
            bridge(piece, *track(lambda v: v["y"] - middle - 0.24 * lean * v["x"], 8), lambda v: 92 - side(v), rear)
    trim.tie(0, -190, 2.2, ribbons=110, back=True, lift=1)


def fanned(piece, trim):
    """Fan three straps out from every shoulder to the edge of the cups."""
    for low, high in ((46, 84), (84, 97), (121, 110)):
        def line(v):
            ahead = np.interp(v["y"], [-110, 10], [low, high])
            behind = np.interp(v["y"], [-126, 10], [high - 30, high])
            return side(v) - ahead - v["back"] * (behind - ahead)
        bridge(piece, *track(line, 8), lambda v: v["y"] + 135)
    points = below(-170, lambda v: 24 * abs((v["turn"] / 45) % 1 - 0.5))
    trim.panel(raised, points, details=edged(points, 5), lift=1.8)


def braces(piece, trim):
    """Button braces with a Y-shaped back onto a ribbed vest."""
    for x in (30, 60, 112):
        piece.seam(side(piece.values) - x, 2)
    fall = lambda v: np.clip((v["y"] + 150) / 150, 0.07, 1)
    line = lambda v: side(v) - 88 + v["back"] * 88 * (1 - fall(v))
    trim.band(line, 21, above(-262), role=BAND, lift=3)
    for hand in (-1, 1):
        trim.metal(*trim.place(hand * 88, -176, False, 3.4), (30, 15))
    trim.buttons((-94, -254), (94, -254), (-82, -254), (82, -254), scale=0.8, lift=3)
    trim.buttons((0, -254), scale=0.8, lift=3, back=True)
    trim.metal(*trim.place(0, -146, True, 3.6), (32, 24))


def henley(piece, trim):
    """Give an undershirt cap sleeves and a buttoned placket."""
    trim.panel(within(lambda v: v["x"], 15), below(-6), above(-150), front, role=CLOTH, lift=1.8)
    trim.buttons(*((0, y) for y in (-32, -62, -92, -122)), scale=0.8)


def draped(piece, trim):
    """Drape folds from one shoulder and hold them with a slanted band."""
    slope = lambda v: v["y"] + 172 - 0.24 * v["x"]
    refine(piece, 72, -112, 66, step=9)
    v = piece.values
    angle = np.degrees(np.arctan2(v["x"] - 112, 40 - v["y"]))
    share = fade(5, 30, slope(v)) * fade(2, 24, v["neck"]) * fade(4, 26, v["arm"]) * (1 - v["back"])
    v["outer"] += (0.0038 * share * (0.5 + 0.5 * np.cos(np.radians(30 * angle))))[:, None] * v["normal"]
    trim.band(slope, 26, raised, lift=3)
    trim.buttons((44, -161), (62, -157), (80, -153), lift=3)


def cuffed(piece, trim):
    """Fold a petalled cuff outwards over a strapless bodice."""
    petals = lambda v: 46 - v["neck"] - 14 * (1 - abs(np.sin(np.radians(3 * v["turn"] + 90)))**0.6)
    trim.panel(lambda v: v["neck"], petals, role=CLOTH, lift=4, details=edged(petals, 7, BAND), fine=(-150, -60))
    for start in (30, 92):
        piece.seam(side(piece.values) - start, 4, BAND)
    trim.buttons((0, -150), (0, -172), (0, -194), (0, -216), lift=1)


def crossing(piece, trim):
    """Cross two bands in a ring above the cups and repeat them behind."""
    for facing, height in ((front, -84), (rear, -84)):
        for lean in (-1, 1):
            bridge(piece, *track(lambda v: v["y"] - height - 0.62 * lean * v["x"], 9), lambda v: 112 - side(v), facing)
        trim.ring(0, height, 24, back=facing is rear, lift=1.6)
    bridge(piece, *track(lambda v: v["y"] + 214, 10))
    bridge(piece, *track(lambda v: v["x"], 10), above(-214), below(-150))
    bridge(piece, *track(lambda v: v["turn"] - 90, 5), above(-214), below(-150))


TOPS = {
    263: bullet, 264: longline, 265: side_laced, 266: halter, 267: off_shoulder, 268: yoke, 269: ribbon_back,
    270: fanned, 271: braces, 272: henley, 273: draped, 274: cuffed, 275: crossing,
}

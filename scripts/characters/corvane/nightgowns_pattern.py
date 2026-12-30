"""The measurements of a nightgown and the lines that its neck, armholes and sleeves are cut along."""

from dataclasses import dataclass

import numpy as np

from complexion import fade
from dresses.cuts import Cut
from tops.tailor import cuff
from underwear.bras import scoop
from underwear.panels import STITCH
from underwear.ties import strap

NAPE = 50  # Millimetres above the shoulder where a halter is tied.
# The dress checks read from the style whether a cuff hangs open, grips the arm or swings as a bell.
STYLES = {"open": "aline", "bell": "kaftan", "flutter": "aline", "kimono": "kaftan",
          "puff": "knit", "bishop": "knit", "tight": "knit"}


@dataclass(frozen=True)
class Gown(Cut):
    """Neck and yoke lines are millimetres below the shoulder, half widths are millimetres from the spine."""

    front: float = 40
    back: float = 5
    inside: float = 80
    outside: float = 0
    cuff: str = "open"
    seam: float = 190
    snug: float = 0         # 0 hangs from the bust, 1 follows the figure down to the seam
    flare: float = 1.25
    gather: float = 0       # depth of the folds directly below the seam in metres
    edge: str = "level"
    dip: float = 0          # height of the shaped hem in metres
    tiers: tuple = ()
    border: str = "plain"
    panel: str = ""
    belt: tuple = ()        # bands as (mm below the seam, width in mm)
    pinch: float = 0        # how far a tie draws the waist in, in metres
    rim: tuple = (STITCH, 6)
    band: tuple = (STITCH, 9)


def gown(neck, sleeve, hem, width, folds, ripple, ease=0.014, *, cuff="open", **more):
    """Choose the dress style from the cuff and keep the rest of the measurements."""
    return Gown(STYLES[cuff], neck, sleeve, hem, width, folds, ripple, ease, cuff=cuff, **more)


def slope(side, drop, depth, steep):
    """Measure the distance to a straight edge that rises from the breastbone."""
    return (steep * side + drop - depth) / np.hypot(steep, 1)


def fronts(cut, x, drop):
    """Draw the front edge. Positive distance keeps the cloth."""
    side, depth, inside = abs(x), cut.front, cut.inside
    shape = cut.neck
    if shape in ("vee", "slit"):
        steep = 1.25 if shape == "vee" else 3.6
        above = drop + 25 + side if shape == "vee" else drop + 14 + 0.4 * side
        return np.minimum(np.maximum(slope(side, drop, depth, steep), side - inside), 0.7 * above)
    if shape == "surplice":
        return np.maximum(slope(abs(x + 16), drop, depth, 1.1), side - inside)
    if shape == "square":
        return scoop(side, -drop, inside, -depth, 12)
    if shape == "wide":
        return scoop(side, -drop, inside, 0.22 * (np.hypot(side, 32) - 32) - depth, 34)
    if shape == "heart":
        lobes = 24 * np.exp(-((side - 72) / 40)**2) - 26 * np.exp(-(side / 26)**2)
        return scoop(side, -drop, inside, lobes - depth, 16)
    if shape == "straight":
        return scoop(side, -drop, inside, -depth - 14 * fade(70, 150, side), 10)
    if shape == "bardot":
        return drop - depth + 22 * np.sin(np.minimum(side, 150) * np.pi / 182)
    if shape == "single":
        return np.maximum(x - inside, drop + np.maximum(-depth, 0.80 * x - 48))
    if shape == "halter":
        return scoop(side, -drop, inside, -depth, 40)
    if shape == "keyhole":
        return np.minimum(scoop(side, -drop, inside, -depth, 60), np.hypot(1.5 * x, drop - 62) - 30)
    assert shape in ("round", "racer"), shape
    return scoop(side, -drop, inside, -depth, min(inside, 70))


def backs(cut, x, drop):
    """Draw the back edge in the same way."""
    side, depth, inside = abs(x), cut.back, cut.inside
    if cut.neck == "bardot":
        return drop - depth + 0.10 * np.minimum(side, 150)
    if cut.neck == "single":
        return np.maximum(x - inside, drop + np.maximum(-depth, 0.84 * x - 70))
    if cut.neck == "halter":
        return np.maximum(drop - depth + 0.12 * side, strap(side, -drop, inside, cut.outside, height=NAPE)[0])
    if depth > 110:
        return np.maximum(slope(side, drop, depth, 1.5), side - inside)
    return scoop(side, -drop, inside, -depth, min(inside, 60))


def outline(cut, points, joints, x, drop, back):
    """Return the distances to the neckline and to the armhole or cuff in millimetres."""
    neck = fronts(cut, x, drop)
    neck += back * (backs(cut, x, drop) - neck)
    if cut.neck == "halter":
        neck = np.minimum(neck, drop + NAPE + 38)
    if cut.sleeve:
        return neck, np.maximum(cuff(points, joints, cut.sleeve), 190 - abs(x))
    descent = np.clip((drop + 25) / 164, 0, 1)
    outer = cut.outside + (182 - cut.outside) * descent**2
    if cut.neck == "racer":
        outer -= 58 * back * fade(-25, 45, drop) * fade(165, 80, drop)
    arm = outer - abs(x)
    if cut.neck == "halter":
        arm += back * (np.maximum(np.minimum(drop - cut.back + 40, 182 - abs(x)),
                                  strap(abs(x), -drop, cut.inside, cut.outside, height=NAPE)[1]) - arm)
    return neck, np.maximum(arm, np.minimum(drop - 165, 214 - abs(x)))

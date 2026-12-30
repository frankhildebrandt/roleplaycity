"""Necklines, armholes and leg lines of the bodies as signed distances in millimetres. Cloth lies where they are positive.

The upper half measures x to the shoulder joint at 175 and y from the shoulder. The lower half measures from the pelvis.
Both halves share mm, h and rear, so that a seam drawn with them runs through the waist without a step."""

import numpy as np
from scipy.interpolate import PchipInterpolator

from complexion import fade
from corvane.bodies_cloth import lattice
from underwear.atelier import throat
from underwear.bras import scoop as rounded
from underwear.openwork import rounded as corner
from underwear.panels import LEGS, SKIN, STITCH
from underwear.tangas import fit_waist
from underwear.ties import strap


def common(piece, block):
    """Publish the coordinates that both halves share."""
    x, y, z = piece.points.T
    piece.values.update(mm=1000 * x, h=1000 * (y - block.hip), rear=fade(-0.060, 0.004, z), depth=1000 * z)


def scoop(inner, depth, radius):
    """Round neckline between two straps. A small radius makes it square."""
    return lambda piece, x, y: rounded(abs(x), y, inner, -depth, radius)


def vee(inner, depth, slope):
    """Pointed neckline that climbs by the slope until it meets the strap."""
    return lambda piece, x, y: np.maximum(abs(x) - inner, (abs(x) * slope - depth - y) / np.hypot(1, slope))


def crew(gap):
    """Follow the base of the throat at an even distance."""
    return lambda piece, x, y: throat(piece) - gap


def racer(depth, inner=62):
    """Close the back up to the nape between two cut-in armholes."""
    return lambda piece, x, y: rounded(abs(x), y, inner * fade(-26, 58, y), -depth, 25)


def straight(depth, dip=0):
    """Run the upper edge across the chest without straps, optionally lower in the middle."""
    return lambda piece, x, y: -depth - dip * np.exp(-(x / 45)**2) - y


def heart(depth, rise, inner=None):
    """Arch over both cups with a notch in the middle, between straps if an inner edge is given."""
    def field(piece, x, y):
        edge = rise * np.exp(-((abs(x) - 74) / 40)**2) - rise * np.exp(-(x / 22)**2) - depth
        return edge - y if inner is None else rounded(abs(x), y, inner, edge, 16)
    return field


def armhole(outer, *, low=159, power=2, cutaway=0, racer=0):
    """Swing from the outer edge of the strap to the side seam. A cutaway bares the front of the shoulder and
    a racer the shoulder blades."""
    def field(x, y, back):
        edge = outer - cutaway * fade(20, -70, y) * fade(-190, -90, y) - racer * back * fade(47, -38, y)
        return edge + (185 - edge) * np.clip((16 - y) / low, 0, 1)**power - abs(x)
    return field


def bare(x, y, back):
    """Leave out the armhole of a strapless top."""
    return 185 - abs(x)


def nape(inner, outer):
    """Taper both straps of a halter towards the bow at the nape. Returns their upper edge."""
    return lambda piece, x, y: strap(abs(x), y, inner, outer)[0]


def neckholder(inner, outer, depth, low=150):
    """Lower edge of the halter straps. The back stays free down to the given depth."""
    front = armhole(outer, low=low, power=1.6)

    def field(x, y, back):
        bare_back = np.minimum(-depth - y, 185 - abs(x))
        tied = np.maximum(bare_back, strap(abs(x), y, inner, outer)[1])
        return front(x, y, back) * (1 - back) + back * tied
    return field


def shoulder(front, behind, arm, *, bind=6, role=STITCH, edge=None):
    """Cut the upper half from a neckline in front, one behind and an armhole. The edge sets another armhole binding.
    The seam to the head stays free of cloth."""
    def draft(piece, block):
        common(piece, block)
        v = piece.values
        x, y = v["mm"] * 0.175 / block.width, 1000 * (piece.points[:, 1] - block.shoulder)
        back = fade(-0.055, 0.005, piece.points[:, 2])
        v.update(x=x, y=y, back=back)
        line = front(piece, x, y) * (1 - back) + behind(piece, x, y) * back
        v["neck"] = np.minimum(line, throat(piece) - 5)
        v["arm"] = arm(x, y, back)
        for key in ("arm", "neck"):
            piece.cut(piece.values[key], SKIN)
        piece.binding(piece.values["arm"], bind if edge is None else edge, role)
        piece.binding(piece.values["neck"], bind, role)
    return draft


def bottom(line, bind, role, *, curved=False):
    """Cut both leg openings along a line, which receives the pattern values and the block. A curved line needs
    smaller triangles."""
    def draft(piece, block):
        fit_waist(piece, block.hip)
        common(piece, block)
        v = piece.values

        def hem():
            v.update(x=v["mm"], y=v["h"], back=fade(-0.080, 0.008, piece.points[:, 2]))
            return line(v, block)

        if curved:
            lattice(piece, abs(hem()) - 7, 18)
        v["hem"] = hem()
        piece.cut(v["hem"], LEGS)
        piece.binding(v["hem"], bind, role)
    return draft


def edge(v, knots, side):
    """Measure the distance to a curve through (height, half width) pairs that ends at the side seam."""
    heights, widths = zip(*knots, (side, 186), (side + 6, 270))
    curve, x = PchipInterpolator(widths, heights), np.clip(abs(v["x"]), widths[0], 269)
    return (v["y"] - curve(x)) / np.hypot(1, curve(x, 1))


def panel(v, front, seat, side):
    """Measure a leg line given as (height, half width) pairs in front and behind."""
    ahead = edge(v, ((-135, 24), (-98, 40), *front), side)
    behind = edge(v, ((-125, 15), (-103, 30), *seat), side)
    return corner(v["y"] + 131 - 12 * v["back"], ahead + v["back"] * (behind - ahead), radius=7)


def brief(front, seat, side, *, bind=4, role=STITCH):
    """Cut both leg openings of a brief. The side is the height of the opening on the hip."""
    return bottom(lambda v, block: panel(v, front, seat, side), bind, role, curved=True)


def leg(v, block, outside, inside, power=1):
    """Measure the hem of a trouser leg, scaled to the length of the thigh."""
    scale = (block.hip - block.model.joints["calf_r"][1]) / 0.440
    return v["y"] - scale * (inside + fade(24, 194, abs(v["x"]))**power * (outside - inside))


def short(outside, inside, *, bind=9, role=STITCH, power=1):
    """Cut two legs whose hems run from the inside of the thigh to the outside."""
    return bottom(lambda v, block: leg(v, block, outside, inside, power), bind, role)


def uneven(front, seat, side, outside, inside, *, bind=7, role=STITCH):
    """Give the left side a short leg and the right one the opening of a brief."""
    def line(v, block):
        high, low = panel(v, front, seat, side), leg(v, block, outside, inside)
        return high + fade(-14, 14, v["x"]) * (low - high)
    return bottom(line, bind, role)

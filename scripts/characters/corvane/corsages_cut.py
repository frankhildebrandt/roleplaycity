"""Necklines, straps, backs and leg lines of the corsages. Every pattern returns distances in millimetres."""

import numpy as np

from complexion import fade
from underwear import bras
from underwear.atelier import throat
from underwear.bras import scoop
from underwear.ties import strap

WITHOUT_HEM = 900


def classic(style, front, back, strap=0, width=0):
    """Take a proven neckline and strap run from the bras."""
    def draft(f):
        cut = bras.Cut(style, front, back, strap, width, WITHOUT_HEM, 0, 5)
        return bras.straps(cut, f.side, f.y, f.back)
    return draft


def strapless(front, back, shape=lambda f: 0):
    """Close the cloth straight around the chest and add a shape to its upper front edge."""
    def draft(f):
        edge = f.split(shape(f) - front, -back) - f.y
        return np.minimum(edge, 215 - 2 * f.side - f.y), 179 - f.side
    return draft


def heart(peak, dip):
    """Raise both cups and dip between them."""
    return lambda f: peak * np.exp(-((f.side - 78) / 46)**2) - dip * np.exp(-(f.side / 23)**2)


def shoulders(front, back, inner, width, *, round=(24, 24), reach=16):
    """Join free front and back necklines to one strap. Both receive the form and return the height of their edge, which
    turns into the strap with the given radii."""
    def draft(f):
        neck = f.split(scoop(f.side, f.y, inner, front(f), round[0]), scoop(f.side, f.y, inner, back(f), round[1]))
        outer = inner + width
        descent = np.clip((reach - f.y) / 159, 0, 1)
        return neck, outer + (180 - outer) * descent**2 - f.side
    return draft


def vee(depth, slope):
    """Fall in a straight line towards the centre."""
    return lambda f: slope * f.side - depth


def flat(depth):
    return lambda f: np.full_like(f.y, -depth)


def steps(depth, *stairs):
    """Climb towards the strap in the right angles of the Art Deco."""
    return lambda f: -depth + sum(fade(start, start + 5, f.side) * height for start, height in stairs)


def collar(back, *, outer=66, drop=190):
    """Close the cloth up to the throat. The back opens to the given depth, or stays shut without one."""
    def draft(f):
        neck = throat(f.piece) - 8
        arm = outer + (180 - outer) * np.clip((40 - f.y) / drop, 0, 1)**1.7 - f.side
        if back:
            hollow = np.hypot(np.maximum(0, f.side - 24), np.maximum(0, abs(f.y + back / 2 + 8) - back / 2 + 22)) - 30
            f.piece.values["window"] = hollow + 300 * (1 - f.back)
        return neck, arm
    return draft


def halter(front, back, inner=34, width=46):
    """Taper the front towards a bow behind the neck and leave the shoulder blades free. The bow is `nape`."""
    def draft(f):
        outer = inner + width
        reverse, tied = strap(f.side, f.y, inner, outer)
        neck = f.split(scoop(f.side, f.y, inner, front(f), 30), reverse)
        arm = outer + (184 - outer) * np.clip((16 - f.y) / 150, 0, 1)**1.35 - f.side
        return neck, f.split(arm, np.maximum(np.minimum(-back - f.y, 179 - f.side), tied))
    return draft


def slanted(high, low, back, slope=0.62):
    """Hold the cloth on one shoulder only."""
    def draft(f):
        _, arm = bras.straps(bras.Cut("one_shoulder", high, back, 87, 54, WITHOUT_HEM, 0, 5), f.side, f.y, f.back)
        depth = f.split(high, back)
        return np.maximum(f.x - 87, np.maximum(-low, slope * f.x - depth) - f.y), arm
    return draft


def crossed(front, back, strap, width, style="cross_back"):
    """Cross both straps, behind the shoulders or over the collarbones."""
    def draft(f):
        cut = bras.Cut(style, front, back, strap, width, WITHOUT_HEM, 0, 5)
        neck, arm = bras.straps(cut, f.side, f.y, f.back)
        return bras.crossed(f.piece, cut, f.side, f.y, f.back, neck, arm)
    return draft


def windowed(neck, hole):
    """Add an opening to any neckline."""
    def draft(f):
        edges = neck(f)
        f.piece.values["window"] = hole(f)
        return edges
    return draft


def panel(bib, seat, hip):
    """Shape the leg like briefs: half-widths at -65 and 0 mm in front and -65, 0 and 45 mm behind. The leg line leaves
    the front at the given height on the hip."""
    def draft(f):
        front = np.interp(f.down, [-135, -98, -65, 0, hip], [24, 39, *bib, 205])
        rear = np.interp(f.down, [-125, -103, -65, 0, 45, max(60, hip)], [13, 24, *seat, 210])
        return np.minimum(f.down + 131 - 12 * f.seat, front + f.seat * (rear - front) - abs(f.wide))
    return draft


HIGH = panel((50, 74), (52, 96, 132), 112)
CLASSIC = panel((56, 100), (64, 122, 164), 62)
FULL = panel((68, 142), (96, 166, 196), 30)


def shorts(outside, inside):
    """Cut a leg straight around the thigh."""
    def draft(f):
        return f.down - inside - fade(24, 194, abs(f.wide)) * (outside - inside)
    return draft


def lopsided(short=26):
    """Give the right side a short leg and the left a high cut."""
    def draft(f):
        low = f.down + 158 - short * fade(40, 180, abs(f.wide))
        return low + fade(14, -14, f.wide) * (HIGH(f) - low)
    return draft


def hollow(x, y, wide, high, *, back=False, tilt=0):
    """Measure the distance to an oval opening on both sides of the front or the back."""
    def distance(f):
        across, along = f.side - x + tilt * (f.y - y), f.y - y
        reach = np.hypot(across / wide, along / high)
        return (reach - 1) * min(wide, high) + 400 * (1 - f.back if back else f.back)
    return distance

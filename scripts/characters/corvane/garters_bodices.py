"""Cut the necklines, straps and hems of the tops 263-287."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from layers_mesh import boundary
from underwear import atelier, bras
from underwear.bras import scoop
from underwear.panels import BAND, CLOTH, LACE, SKIN, STITCH

# Distance of the sleeve ends from the middle in millimetres. The shared arms start behind them.
SLEEVE = 218
# Bare skin on which a strap is being drawn, and cloth that is being split into smaller triangles.
BARE, PATCH = -6, -4


class Top(NamedTuple):
    """A bra pattern or an outline of its own, with the materials of its hem and neckline."""

    cut: bras.Cut
    outline: object = None
    lower: int = BAND
    upper: int = STITCH


def halter(cut, x, y, back):
    """Leave the neck free for a tied halter whose straps are drawn on the skin."""
    return -cut.front - 0.10 * x + back * (cut.front - cut.back) - y, 179 - x


def bardot(cut, x, y, back):
    """Let the neckline rise towards both upper arms, where the ruffle runs on around them."""
    return -cut.front + 128 * (x / 238)**2.4 - 8 * back * fade(200, 100, x) - y, SLEEVE - x


def sleeved(cut, x, y, back):
    """Close the shoulders and the upper arms. The throat alone limits the neckline."""
    return 900 - y, SLEEVE - x


def sleeveless(cut, x, y, back):
    """Close the shoulders up to the neck."""
    descent = np.clip((24 - y) / 165, 0, 1)
    return 900 - y, cut.strap + (180 - cut.strap) * descent**2.2 - x


def deep(slope):
    """Open a straight V whose shoulder starts beside the neck."""
    def outline(cut, x, y, back):
        neck, arm = bras.straps(cut._replace(style="tank"), x, y, back)
        point = np.maximum(x - cut.strap, 0.55 * (slope * x - cut.front - y))
        return point + back * (scoop(x, y, cut.strap, -cut.back, 40) - point), arm
    return outline


def boat(cut, x, y, back):
    """Close the front straight across and open the back in a deep V."""
    front = np.maximum(x - cut.strap, -cut.front - 6 * (x / 100)**2 - y)
    behind = np.maximum(x - cut.strap, 0.55 * (1.30 * x - cut.back - y))
    return front + back * (behind - front), bras.straps(cut._replace(style="tank"), x, y, back)[1]


def open_back(cut, x, y, back):
    """Keep a high front and reduce the back to a frame for ribbons."""
    neck, arm = bras.straps(cut._replace(style="tank"), x, y, back)
    return neck + back * (scoop(x, y, cut.strap, -cut.back, 30) - neck), arm


def singlet(cut, x, y, back):
    """Cut a deep scoop in front and a narrow bridge between the shoulder blades."""
    neck, arm = bras.straps(cut._replace(style="racer"), x, y, back)
    return neck, arm - 14 * fade(0, -90, y) * fade(-160, -100, y)


Cut = bras.Cut
TOPS = {
    263: Top(Cut("wire", 84, 130, 112, 20, 208, 15, 6)),
    264: Top(Cut("bandeau", 89, 108, 0, 0, 272, 10, 8)),
    265: Top(Cut("bandeau", 73, 80, 0, 0, 238, 12, 22), upper=LACE, lower=LACE),
    266: Top(Cut("halter", 46, 150, 66, 28, 206, 24, 7)),
    267: Top(Cut("bardot", 92, 80, 0, 0, 204, 14, 8), bardot, upper=BAND),
    268: Top(Cut("wire", 92, 122, 104, 22, 214, 18, 6)),
    269: Top(Cut("tank", 58, 178, 86, 46, 216, 20, 7), open_back),
    270: Top(Cut("bandeau", 94, 126, 0, 0, 200, 14, 7)),
    271: Top(Cut("tank", 40, 34, 70, 62, 292, 9, 9)),
    272: Top(Cut("sleeved", 0, 0, 0, 0, 294, 12, 12), sleeved),
    273: Top(Cut("one_shoulder", 44, 60, 87, 52, 218, 12, 7)),
    274: Top(Cut("sweetheart", 92, 112, 0, 0, 230, 10, 7)),
    275: Top(Cut("plunge", 146, 138, 106, 16, 190, 12, 7)),
    276: Top(Cut("wrap", 128, 74, 84, 44, 222, 9, 7), deep(1.35)),
    277: Top(Cut("sleeveless", 0, 0, 124, 0, 226, 12, 8), sleeveless),
    278: Top(Cut("sailor", 128, 60, 74, 66, 212, 24, 7), deep(1.70)),
    279: Top(Cut("waistcoat", 168, 20, 78, 52, 262, 6, 6), deep(2.05)),
    280: Top(Cut("racer", 104, 34, 84, 30, 288, 44, 10), singlet),
    281: Top(Cut("balconette", 80, 112, 124, 18, 206, 10, 10)),
    282: Top(Cut("mandarin", 0, 0, 134, 0, 224, 10, 7), sleeveless),
    283: Top(Cut("boat", 24, 186, 112, 40, 218, 26, 8), boat, upper=BAND),
    284: Top(Cut("bandeau", 82, 104, 0, 0, 212, 10, 7)),
    285: Top(Cut("halter", 80, 132, 46, 15, 198, 16, 8), halter),
    286: Top(Cut("square", 80, 86, 92, 36, 262, 8, 6)),
    287: Top(Cut("flapper", 104, 150, 98, 12, 236, 7, 6), deep(1.15)),
}


def hem(cut, x, y, back):
    """Shape the lower edge of the few tops that do not end straight."""
    if cut.style == "waistcoat":
        return y + cut.drop - np.minimum(abs(abs(x) - 42) * 0.75, 38) * (1 - back) - 34 * back
    if cut.style == "one_shoulder":
        return y + cut.drop - 0.12 * x
    if cut.style == "flapper":
        return y + cut.drop - 0.32 * np.minimum(abs(x), 100)
    return y + cut.drop


def tailor(piece, block, top):
    """Publish the pattern values, cut the outline and bind its edges."""
    cut, v = top.cut, atelier.upper(piece, block)
    x, y, back = v["x"], v["y"], v["back"]
    v["turn"] = np.degrees(np.arctan2(abs(piece.points[:, 0]), -(piece.points[:, 2] + 0.040)))
    if cut.style == "one_shoulder":
        _, arm = bras.straps(cut, abs(x), y, back)
        depth = cut.front + back * (cut.back - cut.front)
        neck = np.maximum(x - cut.strap, np.maximum(-104, 0.58 * x - depth) - y)
    else:
        across = 1000 * abs(piece.points[:, 0]) if top.outline in (bardot, sleeved) else abs(x)
        neck, arm = (top.outline or bras.straps)(cut, across, y, back)
    neck = np.minimum(neck, atelier.throat(piece) - (13 if top.outline in (sleeved, sleeveless) else 5))
    v.update(neck=neck, arm=arm, hem=hem(cut, x, y, back))
    for edge in ("arm", "hem", "neck"):
        piece.cut(piece.values[edge], SKIN)
    piece.binding(piece.values["hem"], cut.band, top.lower)
    piece.binding(piece.values["arm"], min(cut.binding, 8), STITCH)
    piece.binding(piece.values["neck"], cut.binding, top.upper)


def bridge(piece, *fields, role=BAND):
    """Draw a strap on bare skin where every field is positive. It joins the cloth at both ends
    and leaves the seams to the head, the arms and the waist alone. The last fields cut first and save triangles."""
    inner = ~np.isin(piece.faces, boundary(piece.faces)).any(axis=1)
    piece.material[inner & (piece.material == SKIN)] = BARE
    for field in reversed(fields):
        piece.cut(field(piece.values), SKIN, BARE)
    piece.material[piece.material == BARE] = role


def track(field, width):
    """Return the two edges of a strap around the line where a field is zero."""
    return lambda v: width / 2 - field(v), lambda v: width / 2 + field(v)


def refine(piece, x, y, size, step=9):
    """Split the cloth of both cups into small triangles for tight curves."""
    v = piece.values
    piece.cut(np.maximum(abs(abs(v["x"]) - x), abs(v["y"] - y)) - size + 300 * v["back"], PATCH)
    for offset in np.arange(-size, size + 1, step):
        piece.cut(abs(piece.values["x"]) - x - offset, PATCH, PATCH)
        piece.cut(piece.values["y"] - y - offset, PATCH, PATCH)
    piece.material[piece.material == PATCH] = CLOTH

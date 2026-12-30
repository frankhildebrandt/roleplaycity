"""Pin buttons, bows, lace and ruffles onto finished shorts."""

import numpy as np

from underwear.flounces import spread, unit
from underwear.notions import anchor, fastener
from underwear.panels import CLOTH, LACE


def buttons(*heights, across=(0,), scale=1.0):
    """Sew flat buttons onto the front, in one row or in several."""
    def pin(cloth, trim):
        for height in heights:
            for x in across:
                stud(cloth.piece, trim, x, height, scale)
    return pin


def stud(piece, trim, x, height, scale):
    face, mix = anchor(piece, height, x)
    values = piece.values
    centre, normal = mix @ values["outer"][face], unit(mix @ values["normal"][face])
    across = unit(np.cross([0, 1, 0], normal))
    frame = np.array([across, np.cross(normal, across), normal])
    root = {key: mix @ values[key][face] for key in trim.data}
    for local, faces, role in fastener(False):
        points = centre + local @ frame * 0.001 * scale
        trim.add(points, faces, role, spread(root, len(points)), np.zeros(len(points)))


def bows(x, height, scale=1.2, *, ribbons=0, depth=0.8, both=False):
    """Tie one bow in front, or one onto each side."""
    def pin(_, trim):
        for side in (-1, 1) if both else (1,):
            trim.bow(side * x, height, scale, ribbons=ribbons, depth=depth)
    return pin


def ruffle(line, length, *, keep=None, role=CLOTH, **shape):
    """Gather a strip along any line of the pattern."""
    shape = {"rows": 4, "step": 0.0068, **shape}

    def pin(cloth, trim):
        trim.flounce(line(cloth), length, keep=None if keep is None else keep(cloth) > 0, role=role, **shape)
    return pin


def hem_lace(length, *, gap=3, pitch=24, fold=1.6, flare=0.12):
    """Hang a narrow lace from the leg line."""
    return ruffle(lambda c: c.v["hem"] - gap, length, role=LACE, rows=4, flare=flare, fold=fold, pitch=pitch)


def drawstring(height, *, ribbons=74, scale=1.25):
    """Tie a flat cord in front of the waistband."""
    return bows(0, height, scale, ribbons=ribbons, depth=0.6)


def tie_tails(x, height, *, length=120):
    """Knot a wide sash at one hip."""
    return bows(x, height, 2.3, ribbons=length, depth=0.55)


def apron(length, *, half=150):
    """Hang one smooth panel over the front."""
    return ruffle(lambda c: c.v["rise"] - c.v["band"] - 1, length, keep=lambda c: np.minimum(half - c.ax, 0.4 - c.back),
                  flare=0.24, fold=3, pitch=62, rows=8, taper=0.004)

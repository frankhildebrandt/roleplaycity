"""Dockside rainwear and a handed-down work jacket."""

import numpy as np

from needlework import darn, piping, pocket
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from ..facings import fold


def quay(front, back):
    """Keep the zip underneath a rain guard and seal both pocket slits."""
    flap = [(84, 6), (78, 111), (66, 217), (61, 336), (79, 497)]
    piping(front, flap, 20, CLOTH, 3.2)
    piping(front, np.add(flap, [8, 0]), 2, STITCH, 4.6)
    front.tape([(-79, 42), (-87, 67)], 5, BUTTON, 4)
    for side in (-1, 1):
        path = [(side * 139, 275), (side * 94, 387)]
        piping(front, path, 18, BAND, 2.5)
        piping(front, path, 3, STITCH, 3.8)
        piping(back, [(side * 104, 161), (side * 110, 341), (side * 145, 532)], 2)
    back.tape([(-16, 160), (0, 176), (16, 160)], 7, BAND, 4)


def heirloom(front, back):
    """Mend a missing pocket with a scrap and carry the worn seam across the back."""
    for side in (-1, 1):
        edge = fold(front, side, [(-52, 86, 104), (-24, 81, 115), (3, 79, 121),
                                  (43, 87, 121), (75, 106, 110)], BAND, 5)
        piping(front, edge, 2, STITCH, 6.5)
    for x, y in ((79, 83), (72, 202), (66, 321), (76, 440)):
        front.stud(x, y, 4.3, 2.5)
        front.tape([(-x + 3, y), (-x - 6, y + 1)], 2, STITCH, 2)
    pocket(front, -114, 289, 68, 109, -6)
    darn(front, 80, 271, 65, 132, 11)
    darn(front, -132, 135, 47, 63, -15, STITCH)
    darn(back, -101, 135, 119, 178, -27)
    for x in (-77, -62, -47, -32):
        piping(back, [(x, 137), (x + 5, 281)], 2, CLOTH, 4)
    darn(back, 43, 321, 71, 62, 18, STITCH)

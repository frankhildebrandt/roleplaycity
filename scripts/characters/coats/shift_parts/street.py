"""Street layers with a shared embroidered crow, discreet pocket zips and metal pins."""

from needlework import crow, piping
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from ..badges import Badge
from ..facings import fold


def static(front, back):
    """Stud only one pointed lapel and lace the two sides of a slashed back panel."""
    for side in (-1, 1):
        drop = 167 if side == 1 else 216
        edge = fold(front, side, [(-52, 91, 103), (-17, 81, 116), (22, 84, 133),
                                  (48, 87, 117), (57, 86, 143), (104, 86, 134),
                                  (136, 81, 110), (drop, 77, 80)], BAND, 5)
        piping(front, edge, 2, STITCH, 6.2)
        piping(front, [(side * 131, 242), (side * 83, 295)], 4, BUTTON, 2.2)
        front.stud(side * 128, 246, 4, 2.8)
    for x, y in ((99, 13), (114, 24), (129, 68), (113, 74), (98, 80), (111, 95), (99, 112)):
        front.stud(x, y, 3.7, 5.2)
    front.tape([(-119, 77), (-92, 107)], 21, CLOTH, 8)
    for y in (70, 81, 92):
        front.tape([(-119, y), (-101, y + 15)], 3, STITCH, 10)
    for x in (-54, 1, 56):
        piping(back, [(x - 32, 105), (x + 20, 237)], 14, BAND, 2.3)
        for i in range(5):
            pos = x - 30 + 10 * i
            y = 124 + 24 * i
            back.tape([(pos - 8, y + 11), (pos + 20, y - 9)], 3, STITCH, 4.2)


def detour(front, back):
    """Keep both zip sliders and a small rear ticket pocket close to the shell."""
    for side in (-1, 1):
        path = [(side * 139, 227), (side * 81, 329)]
        piping(front, path, 15, BAND, 2.4)
        piping(front, path, 2.6, BUTTON, 3.8)
        front.tape([path[0], (side * 132, 245)], 5, BUTTON, 5)
    front.tape([(72, 44), (79, 60)], 5, BUTTON, 4)
    piping(back, [(-58, 323), (58, 323)], 10, BAND, 2.5)
    piping(back, [(-47, 323), (47, 323)], 2, STITCH, 3.7)


def crows(front, back):
    """Echo the crew's wing embroidery above a pair of piped hand warmers."""
    crow(Badge(back, 0, 156, 1.12))
    crow(Badge(front, -108, 121, 0.286))
    for side in (-1, 1):
        path = [(side * 135, 253), (side * 89, 362)]
        piping(front, path, 16, BAND, 2.5)
        piping(front, path, 3, STITCH, 3.7)
    for x, y in ((78, 49), (72, 124), (63, 199), (60, 274), (61, 349), (67, 424)):
        front.stud(x, y, 4.5, 2.4)
        front.stud(-x, y, 3.4, 1.7)

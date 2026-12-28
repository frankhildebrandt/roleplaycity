"""Carpenter's hammer and rule, brush and roller, in local tool coordinates."""

from underwear.panels import BAND, BUTTON, STITCH

from .hardware import Mount


def hammer(view, side):
    """Hang a claw hammer through a broad keeper on the outer thigh."""
    at = view.leg(side, 272)
    tool = Mount(view, at, 0.042)
    tool.bar((-14, -123, 0), (12, 118, 0), 11, STITCH, 8, 0.78)
    tool.bar((-15, -127, 0), (-6, -45, 0), 14, BAND, 10, 0.89)
    tool.bar((-15, -132, 0), (-14, -121, 0), 15, BUTTON, 11)
    tool.bar((-23, 114, 0), (45, 106, 0), 20, BUTTON, 15, 0.89)
    tool.bar((45, 106, 0), (63, 104, 0), 11, STITCH, taper=1.42)
    tool.bar((61, 104, 0), (73, 103, 0), 18)
    for z in (-8, 8):
        tool.bar((-21, 118, z), (-45, 112, z), 13, BUTTON, 7, 0.72)
        tool.bar((-45, 112, z), (-71, 92, z), 10, BUTTON, 6, 0.32)
    view.pad(at + [0, 0.036], 0.079, 0.041, 0.064, BAND)
    view.button(*(at + [0.026, 0.037]), 0.005, 0.058)


def rule(view, side):
    """Bind the folded leaves with brass pivots and bury their bases inside a long pouch."""
    at = view.leg(side, 273)
    tool = Mount(view, at, 0.023)
    for n in range(4):
        x = 10 * n - 14
        tool.bar((x - 6, -68, 0), (x + 5, 116, 0), 4, BAND if n % 2 else BUTTON, 6)
        tool.bar((x + 4, 101, -6), (x + 5, 107, -6), 3, STITCH, 2)
    view.pad(at + [0, -0.021], 0.085, 0.171, 0.041, STITCH, BAND)
    view.pad(at + [0, 0.036], 0.089, 0.019, 0.046, BAND)


def brush(view, side):
    """Leave the ferrule and three groups of bristles visible above the pocket."""
    at = view.leg(side, 251)
    tool = Mount(view, at, 0.020)
    tool.bar((-21, -83, 0), (4, 43, 0), 11, STITCH, 8, 1.34)
    tool.bar((4, 40, 0), (10, 70, 0), 28, BUTTON, 9)
    tool.bar((10, 69, 0), (19, 118, 0), 27, BAND, 8, 1.19)
    for x in (-17, 0, 17):
        tool.bar((x + 12, 81, -8), (x + 20, 118, -8), 1.5, STITCH)
    view.pocket(at + [0, -0.026], 0.115, 0.126, 0.034)


def roller(view, side):
    """Bend a wire handle around the exposed end of the paint roller."""
    at = view.leg(side, 256)
    tool = Mount(view, at, 0.040)
    tool.bar((13, -97, 0), (10, 14, 0), 12, STITCH, taper=0.77)
    tool.bar((10, 14, 0), (-60, 53, 0), 4)
    tool.bar((-60, 50, 0), (-60, 103, 0), 4)
    tool.bar((-60, 101, 0), (58, 101, 0), 4)
    tool.bar((-49, 101, 0), (71, 101, 0), 22, BAND)
    tool.bar((65, 101, 0), (74, 101, 0), 19, STITCH)
    view.pad(at + [0.007, -0.026], 0.092, 0.037, 0.062, BAND)

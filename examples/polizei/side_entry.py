"""Secondary access to the custody corridor from the east footpath."""

from functools import lru_cache

from PIL import Image, ImageDraw

from joinery import medallion
from printshop import GOLD, NAVY, SEA, SNOW, label
from signs import sign


@lru_cache
def direction():
    image = Image.new("RGB", (880, 144), NAVY)
    d = ImageDraw.Draw(image)
    d.rectangle((736, 0, 880, 144), SEA)
    d.rectangle((0, 134, 880, 144), GOLD)
    d.line([(761, 67), (850, 67)], fill=SNOW, width=14)
    d.line([(812, 30), (850, 67), (812, 104)], fill=SNOW, width=14, joint="curve")
    label(d, (365, 66), "Gewahrsam", 92, width=644)
    return image


def wegweiser(m):
    sign(m, 2.12, .384, direction())


def aussentuer(m):
    """Weatherproof steel leaf, sliding to the right on the external rail."""
    m.solid("leaf", (0, 0, 1.19), (1.65, .116, 2.38))
    m.box("navy", (0, 0, 1.197), (1.65, .116, 2.362), .025)
    m.box("frost", (0, 0, 1.794), (1.286, .13, .549), .032)
    if m.lod == 2:
        return
    m.box("steel", (0, 0, .144), (1.59, .13, .213), .013)
    m.box("blue", (0, 0, .774), (1.319, .123, .934), .029)
    m.box("gold", (0, 0, 1.34), (1.623, .129, .052))
    for x in (-.323, 0, .323):
        m.box("ink", (x, 0, 1.798), (.034, .155, .556))
    for face in (-1, 1):
        m.box("brass", (-.687, face*.098, 1.09), (.052, .049, .428), .019)
        if not m.lod:
            for z in (.90, 1.28):
                m.disc("gold", (-.687, face*.075, z), .041, .056, "+y", 12)
            m.panel(medallion(), (0, face*.066, .813), .563, .563, (0, 0, 90+90*face), sides=36)
            for x in (-.73, -.33, .33, .73):
                m.disc("slate", (x, face*.066, .152), .016, .011, "+y", 8)
    if not m.lod:
        for x in (-.61, .61):
            m.box("zinc", (x, 0, 2.394), (.115, .079, .097))


def seitendach(m):
    """Mount the rear lower edge against the wall, above the sliding track."""
    m.solid("hood", (0, -.77, .23), (2.24, 1.35, .46))
    m.box("navy", (0, -.731, .215), (2.24, 1.462, .43))
    if m.lod < 2:
        m.box("gold", (0, -.741, .025), (2.268, 1.483, .049))
        m.box("zinc", (0, -.757, .46), (2.364, 1.521, .077))
        m.box("ivory", (0, -.782, .009), (2.046, 1.295, .031))
        if not m.lod:
            for i in range(-3, 4):
                m.box("steel", (i*.348, -.756, .507), (.023, 1.506, .031))
            for x in (-1.124, 1.124):
                for i in range(5):
                    m.box("sea", (x, -.242-i*.233, .244), (.021, .051, .252))

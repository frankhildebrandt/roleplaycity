"""An opaque pocket door with a brass pull on each face, and two fixed signs."""

from grafik import header
from schilder import enamel


def schiebetuer(m):
    m.solid("blatt", (0, 0, 1.218), (1.36, .12, 2.436))
    m.box("navy", (0, 0, 1.22), (1.36, .099, 2.44))
    m.box("petrol", (0, 0, 1.245), (1.252, .113, 2.274), .015)
    if m.lod == 2:
        return
    m.box("steel", (0, 0, .138), (1.276, .117, .185))
    for s in (-1, 1):
        m.box("lagoon", (0, s*.061, 1.76), (1.123, .02, .948), .009)
        m.box("gold", (0, s*.061, 1.239), (1.217, .019, .026))
        m.box("ink", (-.526, s*.066, 1.001), (.107, .026, .355), .009)
        m.box("gold", (-.526, s*.09, 1.001), (.041, .043, .316), .013)
        if not m.lod:
            for i in range(-4, 5):
                m.box("petrol", (i*.12, s*.074, 1.76), (.02, .012, .93))
            for z in (.853, 1.149):
                m.disc("honey", (-.526, s*.086, z), .034, .065, "+y", 12)
            for i, size in enumerate((.27, .395, .52)):
                m.box("foam", (0, s*.063, .481+i*.078), (size, .018, .029))


def bueroschild(m):
    enamel(m, header("BÜRO"), 1.44, .24)


def wcschild(m):
    enamel(m, header("WC"), 1.44, .24)

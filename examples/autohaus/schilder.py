"""Mounting origin is the centre of the bottom edge against the wall, front towards -Y."""

from math import cos, degrees, sin, tau

from grafik import fascia, header
from kueste import panorama


def enamel(m, image, width, height):
    z = height/2+.115
    m.images["druck"] = image
    if m.lod == 0:
        m.slab("lagoon", (0, -.076, z), (width+.28, height+.23, .153), .117, (90, 0, 0))
        m.slab("gold", (0, -.16, z), (width+.15, height+.13, .047), .069, (90, 0, 0))
        for s in (-1, 1):
            m.disc("cream", ((width/2+.102)*s, -.153, z), .025, .02, "-y", 8)
    elif m.lod == 1:
        m.box("gold", (0, -.087, z), (width+.255, .174, height+.23))
    m.box("navy", (0, -.107, z), (width+.077, .214, height+.063))
    m.panel("druck", (0, -.234, z), width, height)


def fassadenschild(m):
    enamel(m, fascia(), 8.64, 1.08)


def uebergabeschild(m):
    enamel(m, header("ÜBERGABE"), 3.6, .6)


def wandbild(m):
    m.images["motiv"] = panorama()
    m.box("navy", (0, -.043, 1.047), (5.714, .086, 2.094), .015)
    if m.lod < 2:
        m.box("ash", (0, -.097, 1.047), (5.662, .057, 2.059))
    if m.lod == 0:
        for x in (-1.9, 0, 1.9):
            m.box("ink", (x, -.181, 2.17), (.042, .359, .043))
            m.box("gold", (x, -.365, 2.147), (.71, .104, .087), .017)
            m.box("white", (x, -.373, 2.102), (.606, .067, .026))
    m.panel("motiv", (0, -.148, 1.047), 5.558, 1.985)


def hafenuhr(m):
    z = .671
    m.disc("navy", (0, -.105, z), .67, .21, "-y", 48)
    if m.lod < 2:
        m.disc("gold", (0, -.209, z), .614, .064, "-y", 40)
    m.ring("cream", (0, -.256, z), .563, turn=(90, 0, 0), sides=48)
    if m.lod < 2:
        for i in range(12):
            t = i*tau/12
            m.panel("petrol", (.482*sin(t), -.268, z+.482*cos(t)),
                    .045, .133 if i % 3 == 0 else .081, turn=(0, degrees(t), 0))
        for s in (-1, 1):
            for i, paint in enumerate(("gold", "cream", "turquoise")):
                m.box(paint, (s*(1.213-.135*i), -.11, .666-i*.139), (1.19-.27*i, .093, .085))
        for a, length in ((-tau/6, .337), (tau/6, .426)):
            p = (length*.42*sin(a), -.291, z+length*.42*cos(a))
            m.box("navy", p, (.069, .053, length*1.14), turn=(0, degrees(a), 0))
        m.disc("coral", (0, -.311, z), .058, .047, "-y", sides=12)

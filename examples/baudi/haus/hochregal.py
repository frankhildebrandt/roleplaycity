"""Bolt-together warehouse bays. Shelf tops and pallet positions are measured in metres."""

from functools import lru_cache

from PIL import Image, ImageDraw

from grafik import text


@lru_cache
def capacity():
    image = Image.new("RGB", (432, 84), "#fff6dc")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 86, 84), "#11444d")
    text(d, 43, 42, "A", 56)
    text(d, 258, 42, "1 800 kg", 54, "#11444d")
    return image


def upright(m, x, side):
    m.solid(f"rahmen_{side}", (x, 0, 2.32), (.12, 1.188, 4.64))
    if m.lod == 2:
        m.box("petrol", (x, 0, 2.32), (.112, 1.157, 4.64))
        return
    for s in (-1, 1):
        m.box("petrol", (x, s*.543, 2.32), (.11, .104, 4.64))
        m.box("navy", (x, s*.543, .043), (.194, .209, .086))
        m.box("gold", (x, s*.548, .354), (.151, .145, .563))
        if not m.lod:
            m.box("navy", (x, s*.551, .254), (.159, .152, .087))
            m.box("lagoon", (x+side*.053, s*.545, 2.655), (.024, .053, 3.888))
    for j in range(4):
        m.box("steel", (x, 0, .708+j*1.093), (.049, 1.568, .073), turn=(45*(-1)**j, 0, 0))


def hochregal(m):
    """Leave every bay empty. Each loaded pallet remains independently placeable."""
    m.images["last"] = capacity()
    for s in (-1, 1):
        upright(m, s*1.46, s)
    for i, z in enumerate((.18, 1.68, 3.18)):
        m.solid(f"boden_{i}", (0, 0, z-.07), (2.792, 1.178, .14))
        m.box("honey", (0, 0, z-.071), (2.868, 1.15, .137))
        if m.lod < 2:
            m.box("sand", (0, 0, z-.021), (2.821, .948, .042))
            for s in (-1, 1):
                m.box("gold", (0, s*.573, z-.032), (2.748, .022, .031))
            m.panel("last", (.867, -.593, z-.081), .504, .096)
        if not m.lod:
            for s in (-1, 1):
                m.box("honey", (s*1.356, -.589, z-.069), (.134, .068, .238))
                for dz in (-.127, -.027):
                    m.disc("silver", (s*1.36, -.627, z+dz), .017, .024, "-y", 8)
    if m.lod == 0:
        for i in range(-2, 3):
            m.box("slate", (.495*i, .548, 2.193), (.042, .045, 4.181))

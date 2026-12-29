"""Cantilevered canopy and banks of four moulded bleacher seats."""

from PIL import Image, ImageDraw

from examples.glow import lamp

from fixtures import slab
from paint import BONE, INK, MINT, ORANGE, SEA, STEEL, TEAL, ZINC, concrete, distressed, typeface


def logo():
    image = Image.new("RGB", (880, 116), TEAL)
    d = ImageDraw.Draw(image)
    for x in (8, 739):
        for i in range(4):
            u = x+i*32
            d.polygon([(u, 94), (u+39, 20), (u+62, 20), (u+24, 94)], (MINT, SEA, ORANGE, BONE)[i])
    typeface(image, "BETONBUCHT", (440, 57), (498, 72), BONE, slant=27, stroke=5)
    return distressed(image, 682)


def stand(m):
    for i in range(3):
        h, y = (i+1)*.32, 2*i
        m.box(STEEL, (0, y+.18, (h-.16)/2), (16, .36, h-.16))
        m.box(TEAL, (0, y+1.18, h/2-.002), (16, 1.64, h-.004))
        slab(m, concrete, -8, 8, y+.36, y+2, 4, h)
        if m.near:
            m.box(ORANGE, (0, y+.028, h-.161), (16.01, .068, .025))
            m.box(MINT, (0, y+.392, h-.001), (16.01, .068, .025))
    for side in (-1, 1):
        m.solid(f"edge_{side}", (side*7.95, 3.04, .988), (.115, 5.96, 1.976))
        m.box(ORANGE, (side*7.95, 3, 1.586), (.093, 6.05, .086), turn=(8, 0, 0))
        for i in range(4):
            h = 1.17+i*.279
            m.box(TEAL, (side*7.95, .09+1.924*i, h/2), (.09, .106, h))
    m.solid("end", (0, 5.91, 1.03), (16, .142, 2.06))
    m.box(TEAL, (0, 5.91, 1.42), (15.98, .122, 1.08))
    m.box(ORANGE, (0, 5.91, 1.979), (16.12, .148, .097))
    for i in range(-2, 3):
        x = i*3.922
        m.solid(f"post_{i}", (x, 6.094, 2.071), (.202, .228, 4.142))
        m.box(TEAL, (x, 6.094, 2.114), (.202, .228, 4.228))
        m.box(TEAL, (x, 2.875, 4.539), (.142, 7.222, .185), turn=(-9, 0, 0))
        if m.near:
            m.rail(SEA, [(x, 6.094, 2.695), (x, 3.126, 4.45)], .09, sides=5)
            m.box(ORANGE, (x, 6.094, 2.43), (.218, .24, .182))
    m.box(SEA, (0, 2.926, 4.721), (17.079, 7.566, .193), turn=(-9, 0, 0))
    m.box(ORANGE, (0, -.794, 5.263), (17.124, .148, .262))
    m.framed(INK, (0, -.897, 4.893), (7.724, .12, 1.075), logo, (7.657, 1.006))
    if m.near:
        for x in (-5.901, -1.958, 1.958, 5.901):
            m.box(INK, (x, 1.164, 4.761), (3.98, .29, .12))
            m.box(lamp("#D6FFF3"), (x, 1.163, 4.687), (2.11, .234, .068))
    if m.fine:
        for i in range(-12, 13):
            m.box(TEAL, (i*.686, 2.917, 4.824), (.045, 7.504, .058), turn=(-9, 0, 0))
        for x in (-1.52, 1.52):
            m.box(ZINC, (x, -.918, 5.433), (.106, .164, .273))


def seats(m):
    m.solid("row", (0, 0, .371), (3.43, .589, .742))
    m.box(TEAL, (0, 0, .32), (3.39, .186, .117))
    for x in (-1.325, 1.325):
        m.box(TEAL, (x, 0, .196), (.11, .151, .392))
        if m.near:
            m.box(STEEL, (x, 0, .037), (.241, .537, .074))
    for i in range(4):
        x = (i-1.5)*.88
        shade = ORANGE if i < 2 else SEA
        m.box(shade, (x, 0, .419), (.768, .562, .098), .041)
        m.box(shade, (x, .264, .595), (.742, .084, .39), .039, (-8, 0, 0))
        if m.near:
            m.box(TEAL, (x, .218, .716), (.211, .038, .034), .012)
        if m.fine:
            for side in (-1, 1):
                m.disc(ZINC, (x+side*.264, .193, .539), .013, .011, "+y", 8)

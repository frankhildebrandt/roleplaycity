"""The house collection. Three original cut silhouettes for the lounge and side walls."""

from functools import lru_cache

from PIL import Image, ImageDraw

from material import BRASS, BRONZE, CORAL, DEEP, GOLD, INK, LINEN, MINT, ROSE, RUST, TEAL, TIDE, WALNUT
from schrift import text
from wellen import curve


def profile(d, skin):
    """Leave a narrow wedge of light between the lip and the chin."""
    face = curve((113, 179), (103, 44), (263, 57), (259, 172))
    face += [(255, 187), (275, 219), (256, 224), (259, 232), (252, 237),
             (257, 241), (252, 247), (252, 258), (246, 268), (211, 265)]
    face += curve((211, 265), (183, 270), (207, 295), (252, 319))
    face += [(161, 362), (87, 332)]
    face += curve((87, 332), (173, 286), (159, 250), (113, 179))
    d.polygon(face, skin)
    d.line(curve((217, 180), (228, 176), (238, 176), (247, 181)), INK, 5)
    d.line([(226, 190), (236, 193), (243, 189)], INK, 3)


def bob():
    image = Image.new("RGB", (384, 480), LINEN)
    d = ImageDraw.Draw(image)
    d.ellipse((45, 54, 337, 346), GOLD)
    profile(d, CORAL)
    crown = curve((58, 254), (28, 13), (266, 10), (272, 162))
    d.polygon(crown + [(214, 162), (202, 136), (201, 168), (176, 175), (181, 269)], INK)
    for i, colour in enumerate((TEAL, TIDE, MINT)):
        d.line(curve((78+i*17, 244), (57+i*16, 124), (135+i*10, 61), (218, 91)), colour, 5)
    d.polygon([(139, 253), (157, 212), (175, 253)], GOLD)
    d.polygon([(55, 367), (94, 319), (211, 295), (310, 367)], DEEP)
    return image


def colour():
    image = Image.new("RGB", (384, 480), MINT)
    d = ImageDraw.Draw(image)
    d.ellipse((60, 53, 342, 335), LINEN)
    d.polygon([(105, 163), (250, 138), (252, 186), (292, 291), (225, 344), (108, 254)], RUST)
    profile(d, ROSE)
    for i, fill in enumerate((DEEP, CORAL, GOLD, RUST, CORAL, TEAL)):
        line = curve((260, 145-i*3), (159, 58-i*15), (201-i*25, 253), (167-i*21, 278))
        line += curve(line[-1], (151-i*23, 303), (194-i*19, 356), (229-i*16, 368))
        crest = curve((31, 338), (108, 178), (59, 39), (168, 52))
        crest += curve((168, 52), (221, 47), (263, 97), (260, 145-i*3))
        d.polygon(line + [(31, 368)] + crest, fill)
    d.ellipse((172, 214, 193, 237), outline=LINEN, width=5)
    return image.transpose(Image.Transpose.FLIP_LEFT_RIGHT)


def beard():
    image = Image.new("RGB", (384, 480), ROSE)
    d = ImageDraw.Draw(image)
    d.ellipse((45, 58, 336, 349), LINEN)
    profile(d, BRONZE)
    quiff = curve((114, 226), (36, 140), (115, 59), (201, 61))
    quiff += curve((201, 61), (231, 66), (280, 54), (287, 36))
    quiff += curve((287, 36), (322, 138), (244, 141), (205, 135))
    d.polygon(quiff + [(171, 168), (164, 212), (148, 193), (137, 200), (132, 229)], INK)
    for i in range(3):
        d.line(curve((88+i*9, 167), (108, 69+i*11), (242, 120+i*13), (281, 62+i*7)), TEAL, 4)
    d.polygon([(163, 183), (174, 193), (190, 219), (221, 233), (247, 226), (263, 232),
               (251, 237), (235, 239), (241, 245), (255, 244), (252, 298), (201, 283),
               (164, 236)], INK)
    d.polygon([(43, 367), (134, 293), (195, 314), (224, 301), (303, 367)], TEAL)
    return image


@lru_cache
def print_image(portrait, name):
    def image():
        paper = portrait()
        d = ImageDraw.Draw(paper)
        d.rectangle((0, 369, 384, 480), DEEP)
        d.line((0, 373, 384, 373), GOLD, 4)
        text(d, 192, 423, name, 56, LINEN, True, 320)
        return paper
    return image


def poster(m, portrait, name):
    """A shallow walnut frame with a gold slip, inside the wall's 55 mm margin."""
    m.box(WALNUT, (0, -.013, .626), (1.016, .026, 1.252), .009)
    if m.near:
        m.trim(BRASS, (0, -.026, .626), .986, 1.222, .016, .011)
    if m.fine:
        for x in (-.48, .48):
            for z in (.028, 1.224):
                m.disc(GOLD, (x, -.032, z), .011, .006, "+y", 10)
    m.panel(print_image(portrait, name), (0, -.028, .626), .948, 1.185)


def schnitt(m):
    poster(m, bob, "SCHNITT")


def farbe(m):
    poster(m, colour, "FARBE")


def bart(m):
    poster(m, beard, "BART")

"""Salvaged switchgear, small cage pendants and the crew's call sheet."""

from PIL import Image, ImageDraw

from examples.glow import lamp

from paint import BLACK, BONE, GOLD, INK, IRON, MINT, ORANGE, PINK, RED, STEEL, ZINC, distressed, typeface
from printshop import bolt


def plate():
    image = Image.new("RGB", (256, 364), "#D6CFB2")
    d = ImageDraw.Draw(image)
    d.rectangle((5, 5, 250, 358), outline=BLACK, width=5)
    d.polygon([(128, 24), (236, 214), (20, 214)], BLACK)
    d.polygon([(128, 49), (214, 201), (41, 201)], GOLD)
    bolt(d, 128, 144, 104, BLACK)
    typeface(image, "TRAFO 06", (128, 254), (203, 47), BLACK, stroke=5)
    typeface(image, "AUSSER BETRIEB", (128, 314), (202, 32), RED, stroke=5)
    return distressed(image, 736)


def switchgear(m):
    m.solid("box", (0, -.17, 1.56), (1.216, .34, 1.52))
    m.box(IRON, (0, -.17, 1.56), (1.216, .34, 1.52), .022)
    m.framed(STEEL, (0, -.359, 1.56), (1.154, .065, 1.445), plate, (.654, .922), .017)
    m.box(IRON, (0, -.23, 2.339), (1.309, .47, .061))
    for sign in (-1, 1):
        m.box(BLACK, (.297*sign, -.128, .428), (.097, .127, .856))
        if m.near:
            m.box(ZINC, (.297*sign, -.128, .713), (.156, .173, .111))
    if m.near:
        m.box(IRON, (.474, -.414, 1.57), (.083, .097, .314))
        for z in (1.011, 2.09):
            m.disc(BLACK, (-.56, -.379, z), .051, .19, sides=8)
    if m.fine:
        for i in range(-4, 5):
            m.box(INK, (i*.082, -.403, .97), (.049, .045, .141))
        m.box(ORANGE, (.476, -.479, 1.591), (.059, .037, .182))


def pendant(m):
    """Attach to the bottom flange of a beam, using the cable end as the pivot."""
    m.box(BLACK, (0, 0, -.283), (.031, .031, .566))
    m.lathe(IRON, (0, 0, -.643), [(.314, 0), (.207, .083), (.083, .169)], 12)
    m.disc(lamp("#FFD5A0"), (0, 0, -.721), .131, .176, sides=10)
    if m.near:
        m.disc(ORANGE, (0, 0, -.634), .318, .031, sides=12)
        m.disc(IRON, (0, 0, -.83), .153, .037, sides=10)
    if m.fine:
        for side in (-1, 1):
            m.box(BLACK, (side*.138, 0, -.732), (.021, .021, .204))
            m.box(BLACK, (0, side*.138, -.732), (.021, .021, .204))
        m.disc(IRON, (0, 0, -.036), .078, .072, sides=10)


def run_sheet():
    image = Image.new("RGB", (600, 400), INK)
    draw = ImageDraw.Draw(image)
    typeface(image, "HEUTE", (133, 59), (216, 67), PINK, slant=21, stroke=5)
    typeface(image, "TRAFO 06", (470, 61), (189, 40), BONE, slant=13)
    for i, (hour, title) in enumerate((("17.00", "AUFBAU"), ("19.00", "EINLASS"), ("20.00", "RISS"),
                                      ("21.00", "FUNKEN"), ("22.00", "KNIRSCH"))):
        y = 133+56*i
        draw.line((26, y-27, 574, y-27), STEEL, 2)
        typeface(image, hour, (96, y), (116, 35), MINT, slant=6)
        typeface(image, title, (201+len(title)*18, y), (len(title)*36, 36), BONE, slant=9)
    bolt(draw, 535, 302, 110, GOLD)
    return distressed(image, 811)


def board(m):
    m.framed(IRON, (0, -.038, 0), (1.882, .076, 1.273), run_sheet, (1.787, 1.192), .012)
    if m.near:
        m.box(ZINC, (0, -.089, -.601), (1.757, .121, .048))
    if m.fine:
        m.disc(BONE, (-.116, -.109, -.56), .014, .181, "+x", 8)
        m.box(PINK, (.288, -.117, -.553), (.152, .06, .048))

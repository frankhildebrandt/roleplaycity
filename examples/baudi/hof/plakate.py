"""Two original two-sided campaigns, without directions tied to any one road."""

from math import cos, radians, sin, tau

from PIL import Image, ImageDraw

from examples.baudi.hof.druck import (
    ALU, AMBER, CLAY, CREAM, DARK, GOLD, INK, LEAF, LIME, MINT, PETROL,
    STEEL, TEAL, brand, text,
)


def drill(d):
    """A cordless drill with a stepped chuck, vent ribs and a release catch."""
    a = radians(16)

    def point(u, v):
        return (1210 + u*cos(a) - v*sin(a), 302 + u*sin(a) + v*cos(a))

    def shape(colour, *pts):
        d.polygon([point(*p) for p in pts], fill=colour)

    def block(colour, x, y, w, h):
        shape(colour, (x, y), (x+w, y), (x+w, y+h), (x, y+h))

    shape(STEEL, (-360, -53), (-348, -64), (-209, -64), (-209, -42), (-348, -42))
    block(CREAM, -348, -64, 139, 7)
    for x in range(-347, -260, 18):
        shape(INK, (x, -64), (x+7, -64), (x+18, -42), (x+11, -42))
    shape(INK, (-243, -88), (-178, -113), (-95, -113), (-95, 4), (-178, 4), (-243, -20))
    block(STEEL, -240, -81, 57, 14)
    block(DARK, -192, -119, 69, 128)
    for x in range(-183, -127, 13):
        block(STEEL, x, -108, 6, 73)
    block(ALU, -127, -132, 46, 151)
    block(CREAM, -120, -126, 16, 104)
    shape(INK, (4, 20), (129, 32), (111, 75), (143, 217), (35, 217), (55, 134))
    shape(TEAL, (85, 32), (126, 32), (111, 75), (143, 217), (108, 217))
    block(AMBER, 2, 35, 48, 47)
    shape(PETROL, (-87, -156), (159, -156), (218, -128), (228, -23), (167, 47), (-87, 47))
    shape(TEAL, (-87, -156), (159, -156), (218, -128), (-87, -111))
    block(DARK, -87, 18, 245, 29)
    for x in range(65, 157, 26):
        shape(INK, (x, -102), (x+12, -102), (x+28, -42), (x+16, -42))
    block(GOLD, -60, -74, 81, 21)
    shape(DARK, (18, 181), (138, 181), (199, 205), (199, 270), (-17, 270), (-17, 207))
    block(INK, -27, 249, 235, 29)
    block(AMBER, 4, 205, 59, 24)
    block(MINT, 119, 220, 48, 9)


def werkzeug():
    image = Image.new("RGB", (1536, 704), PETROL)
    d = ImageDraw.Draw(image)
    d.polygon([(0, 623), (970, 303), (967, 704), (0, 704)], fill=DARK)
    d.polygon([(990, 0), (1536, 0), (1536, 704), (736, 704)], fill=GOLD)
    d.ellipse((927, 40, 1534, 647), fill="#FFCD63")
    for n in range(19):
        x = 814 + n*40
        d.line((x, 704, x, 660 if n % 5 == 0 else 680), fill=AMBER, width=7)
    brand(image, 73, 76, 764)
    text(d, (72, 388), "Pack’s an!", 161, CREAM, 733, left=True)
    text(d, (78, 598), "D E I N   B A U M A R K T", 49, GOLD, 625, left=True)
    drill(d)
    return image


def daisy(draw, x, y, r, colour):
    for i in range(12):
        t = i*tau/12
        points = [(x+r*(u*cos(t)-v*sin(t)), y+r*(u*sin(t)+v*cos(t)))
                  for u, v in ((.1, 0), (.7, -.21), (1, -.12), (1.07, .025), (.92, .16), (.68, .2))]
        draw.polygon(points, fill=colour)
    for scale, paint in ((.44, AMBER), (.34, "#794432")):
        size = scale*r
        draw.ellipse((x-size, y-size, x+size, y+size), fill=paint)
    for i in range(12):
        u, v = x+r*.23*cos(i*tau/12), y+r*.23*sin(i*tau/12)
        a = .018*r
        draw.ellipse((u-a, v-a, u+a, v+a), fill=GOLD)


def bluete():
    image = Image.new("RGB", (768, 1280), MINT)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 768, 247), fill=DARK)
    brand(image, 69, 58, 630)
    d.ellipse((39, 288, 743, 992), fill="#D6F8CF")
    d.rectangle((0, 931, 768, 1280), fill=GOLD)
    d.ellipse((164, 917, 636, 985), fill=AMBER)
    d.line([(400, 791), (369, 569), (324, 463)], fill=PETROL, width=24)
    d.line([(395, 792), (461, 605), (574, 507)], fill=LEAF, width=17)
    for x, y, w, h in ((397, 768, -234, -85), (373, 674, 135, -137), (440, 715, 239, -109),
                       (488, 598, -22, -176), (370, 682, -246, -130)):
        d.polygon([(x, y), (x+.27*w, y+.8*h), (x+w, y+h), (x+.7*w, y+.15*h)], fill=LEAF)
        d.polygon([(x, y), (x+.27*w, y+.8*h), (x+w, y+h)], fill=LIME)
    daisy(d, 325, 472, 186, GOLD)
    daisy(d, 568, 531, 115, CREAM)
    d.polygon([(234, 749), (550, 749), (505, 951), (279, 951)], fill=CLAY)
    d.polygon([(234, 749), (420, 749), (389, 951), (279, 951)], fill="#F58248")
    d.rounded_rectangle((205, 727, 581, 800), radius=12, fill="#A4442F")
    d.rounded_rectangle((205, 727, 581, 782), radius=12, fill="#FF9457")
    text(d, (384, 1054), "ALLES FÜR", 79, DARK, 620)
    text(d, (384, 1172), "DEIN GRÜN", 143, DARK, 665, compact=True)
    return image

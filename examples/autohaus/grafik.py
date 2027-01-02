"""Print originals for the enamel signs, cards and brochures. Fonts stay on the build host."""

from functools import lru_cache

from PIL import Image, ImageDraw, ImageFont

from formen import PAINT

INK, CREAM, GOLD, SEA, RED = (PAINT[k] for k in ("navy", "white", "gold", "lagoon", "coral"))


@lru_cache(maxsize=64)
def font(size, italic):
    for filename, index in (
        ("/System/Library/Fonts/Avenir Next.ttc", 1 if italic else 0),
        ("C:/Windows/Fonts/arialbd.ttf", 0),
        ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 0),
    ):
        try:
            return ImageFont.truetype(filename, size, index=index)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def text(d, x, y, words, size, colour=CREAM, width=None, italic=False):
    """Centre on the ink, including the dots over German capitals."""
    face = font(size, italic)
    if width and face.getlength(words) > width:
        face = font(int(size*width/face.getlength(words)), italic)
    a, b, c, e = face.getbbox(words)
    d.text((round(x-(a+c)/2), round(y-(b+e)/2)), words, font=face, fill=colour)


def wings(d, x, y, length, side):
    for i, colour in enumerate((GOLD, CREAM, "#61d3cd")):
        w = length*(1-i*.207)
        v = y + (i-1)*length*.107
        d.polygon([(x, v), (x+w*side, v), (x+(w-.057*length)*side, v+.066*length),
                   (x, v+.066*length)], colour)


@lru_cache
def fascia():
    image = Image.new("RGB", (1536, 192), INK)
    d = ImageDraw.Draw(image)
    text(d, 768, 67, "A U T O H A U S", 143, width=1060)
    text(d, 768, 155, "L I N D E N H O L M", 49, GOLD)
    for s in (-1, 1):
        wings(d, 768+s*563, 77, 177, s)
        d.line((768+s*309, 155, 768+s*524, 155), fill="#51c5ba", width=4)
    return image


@lru_cache
def header(words):
    image = Image.new("RGB", (768, 128), INK)
    d = ImageDraw.Draw(image)
    text(d, 384, 66, words, 88, CREAM, width=550)
    for s in (-1, 1):
        wings(d, 384+s*306, 65, 69, s)
    return image


def labels(words):
    """Pack every plaque on the same display into a single material."""
    image = Image.new("RGB", (320, 80*len(words)), INK)
    draw = ImageDraw.Draw(image)
    for row, name in enumerate(words):
        text(draw, 160, 40 + row*80, name, 56, width=278)
    return image


def car(d, x, y, scale):
    def point(a, b):
        return x+a*scale, y+b*scale

    def shape(colour, points):
        d.polygon([point(*p) for p in points], colour)
    shape(CREAM, [(-108, -57), (-50, -113), (68, -113), (129, -59)])
    shape(INK, [(-99, -61), (-47, -106), (21, -106), (21, -61)])
    shape(INK, [(29, -106), (64, -106), (115, -61), (29, -61)])
    shape(RED, [(-161, -7), (-173, -26), (-158, -48), (-99, -60), (126, -60),
                (157, -52), (168, -28), (158, -7)])
    shape(GOLD, [(-167, -38), (-145, -38), (-151, -27), (-173, -27)])
    for a in (-105, 105):
        for r, c in ((30, INK), (19, "#a9c5c8"), (11, INK), (5, GOLD)):
            d.ellipse((point(a-r, -6-r), point(a+r, -6+r)), fill=c)


@lru_cache
def offer(model="KÜSTENWAGEN", price="24.800 €", finish="KORALLE   /   ELFENBEIN",
          facts=("2 Türen", "4 Sitze", "82 kW"), footer="A U S S T E L L U N G"):
    image = Image.new("RGB", (448, 576), CREAM)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 448, 95), fill=INK)
    text(d, 224, 50, model, 43, width=395)
    d.rectangle((0, 96, 448, 297), fill="#a3d8d1")
    d.ellipse((231, 112, 374, 255), fill=GOLD)
    car(d, 224, 247, 1.08)
    text(d, 224, 346, price, 74, INK, 395)
    text(d, 224, 413, finish, 24, SEA)
    d.line((38, 447, 410, 447), fill=GOLD, width=4)
    for i, words in enumerate(facts):
        text(d, 87+137*i, 485, words, 25, INK)
    d.rectangle((0, 528, 448, 576), fill=SEA)
    text(d, 224, 552, footer, 18)
    return image

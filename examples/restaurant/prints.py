"""Original prints for the Küstenküche. Fonts are rasterised locally."""

from functools import lru_cache
from math import cos, sin, tau

from PIL import Image, ImageDraw, ImageFont

from colour import CHILLI, CORAL, CREAM, GOLD, HONEY, INK, JADE, MINT, NAVY, PEACH, SALT, SEA


@lru_cache(maxsize=32)
def font(style, size):
    mac, win, linux = {
        "serif": ("Georgia Bold", "georgiab", "DejaVuSerif-Bold"),
        "italic": ("Georgia Italic", "georgiai", "DejaVuSerif-Italic"),
        "sans": ("Arial Bold", "arialbd", "DejaVuSans-Bold"),
    }[style]
    for path in (f"/System/Library/Fonts/Supplemental/{mac}.ttf", f"C:/Windows/Fonts/{win}.ttf",
                 f"/usr/share/fonts/truetype/dejavu/{linux}.ttf"):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def text(d, at, words, size, colour, style="serif", anchor="mm", width=None):
    face = font(style, size)
    if width and face.getlength(words) > width:
        face = font(style, int(size * width / face.getlength(words)))
    d.text(at, words, font=face, fill=colour, anchor=anchor)


def clover(d, x, y, r, colour):
    for i in range(3):
        a = i * tau / 3
        u, v = x + sin(a) * r / 2, y - cos(a) * r / 2
        s = r * 0.47
        d.ellipse((u - s, v - s, u + s, v + s), fill=colour)
    d.line((x, y, x + 0.21 * r, y + 1.12 * r), fill=colour, width=round(r * 0.17))


def cutter(d, x, y, r, colour, accent):
    def points(*pts):
        return [(x + u * r, y + v * r) for u, v in pts]

    d.polygon(points((-0.94, 0.18), (0.86, 0.18), (0.65, 0.46), (-0.62, 0.46)), fill=colour)
    d.polygon(points((-0.81, 0.10), (-0.12, -0.87), (-0.12, 0.10)), fill=accent)
    d.polygon(points((-0.02, -0.68), (0.62, 0.10), (-0.02, 0.10)), fill=colour)
    d.polygon(points((0, -0.77), (0.48, -0.82), (0, -0.99)), fill=accent)
    for i in (0, 1):
        wave = [(j * 0.025, 0.59 + 0.13 * i + 0.039 * cos(j * 0.31)) for j in range(-28 + i * 7, 29 - i * 7)]
        d.line(points(*wave), fill=colour, width=round(0.052 * r))


def badge():
    image = Image.new("RGB", (512, 512), INK)
    d = ImageDraw.Draw(image)
    for margin, colour, width in ((9, HONEY, 8), (25, GOLD, 2)):
        d.ellipse((margin, margin, 511 - margin, 511 - margin), outline=colour, width=width)
    cutter(d, 246, 281, 184, CREAM, CORAL)
    clover(d, 370, 175, 32, MINT)
    return image


def fascia():
    image = Image.new("RGB", (1536, 288), INK)
    d = ImageDraw.Draw(image)
    text(d, (768, 108), "Kutter & Klee", 177, CREAM, width=1250)
    text(d, (768, 237), "K Ü S T E N K Ü C H E    ·    L I N D E N H O L M", 41, HONEY, "sans")
    for x in (93, 1443):
        clover(d, x, 111, 44, HONEY)
        d.line((x - 37, 235, x + 37, 235), fill=GOLD, width=5)
    return image


def menu():
    image = Image.new("RGB", (512, 768), CREAM)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((13, 13, 498, 754), radius=16, outline=CHILLI, width=5)
    cutter(d, 256, 111, 77, INK, CHILLI)
    text(d, (256, 217), "Kutter & Klee", 57, INK, width=427)
    text(d, (256, 278), "A U S   D E R   K Ü C H E", 24, CHILLI, "sans")
    for i, (dish, price) in enumerate((("Krabbensuppe", "8"), ("Küstengemüse", "14"),
                                        ("Dorschfilet", "19"), ("Rote Grütze", "6"))):
        y = 357 + i * 74
        text(d, (51, y), dish, 41, INK, "italic", "lm", 311)
        text(d, (462, y), price + " €", 32, SEA, "sans", "rm")
    d.line((90, 634, 420, 634), fill=CHILLI, width=3)
    text(d, (256, 687), "Guten Appetit!", 43, CHILLI, "italic")
    return image


def special():
    image = Image.new("RGB", (512, 704), INK)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((11, 11, 500, 692), radius=31, outline=HONEY, width=4)
    text(d, (256, 97), "Tagesfang", 82, CREAM, "italic", width=428)
    d.polygon([(90, 233), (80, 175), (169, 236), (81, 302)], CORAL)
    d.ellipse((136, 176, 426, 302), CREAM)
    d.ellipse((355, 210, 377, 233), INK)
    d.arc((299, 174, 383, 305), 99, 254, fill=SEA, width=6)
    for i in range(4):
        d.arc((153 + 32 * i, 194, 191 + 32 * i, 286), 270, 90, fill=CORAL, width=6)
    text(d, (256, 377), "Dorschfilet", 64, CREAM, width=440)
    text(d, (256, 466), "mit Dillkartoffeln", 48, MINT, "italic", width=450)
    text(d, (256, 587), "19 €", 91, HONEY)
    return image


def greeting():
    image = Image.new("RGB", (768, 208), INK)
    d = ImageDraw.Draw(image)
    text(d, (384, 75), "Willkommen", 88, CREAM, "italic")
    text(d, (384, 164), "W I R   Z E I G E N   I H N E N   I H R E N   P L A T Z", 22, HONEY, "sans")
    return image


def seascape():
    image = Image.new("RGB", (576, 736), CREAM)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 575, 609), PEACH)
    d.ellipse((84, 61, 366, 343), HONEY)
    d.polygon([(0, 307), (156, 258), (281, 362), (419, 278), (576, 289), (576, 551), (0, 552)], JADE)
    for i, tint in enumerate((MINT, SEA, NAVY)):
        d.polygon([(x, 367 + 87 * i + 25 * cos(0.016 * x + 3 * i)) for x in range(577)] +
                  [(575, 609), (0, 609)], fill=tint)
    for x, y in ((366, 126), (426, 83), (485, 168)):
        d.line([(x - 28, y), (x, y + 14), (x + 29, y - 10)], fill=INK, width=6)
    cutter(d, 259, 378, 238, SALT, CHILLI)
    text(d, (288, 663), "Lindenholm", 78, INK, "italic", width=506)
    return image

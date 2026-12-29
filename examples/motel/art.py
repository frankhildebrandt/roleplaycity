"""Original plover emblem, coastal travel prints and enamel lettering."""

from functools import lru_cache
from math import sin, tau

from PIL import Image, ImageDraw, ImageFilter, ImageFont

from palette import (BRASS, BULB, CEDAR, CORAL, FOAM, GOLD, INK, MINT, NAVY, PEACH,
                     PETROL, RUST, SAND, SEA, SHELL, SUN, WHITE)


@lru_cache(maxsize=32)
def font(size, style):
    mac, win, linux = {
        "sign": ("Arial Black", "ariblk", "DejaVuSans-Bold"),
        "label": ("DIN Alternate Bold", "arialbd", "DejaVuSans-Bold"),
        "name": ("Georgia Italic", "georgiai", "DejaVuSerif-Italic"),
    }[style]
    for path in (f"/System/Library/Fonts/Supplemental/{mac}.ttf", f"C:/Windows/Fonts/{win}.ttf",
                 f"/usr/share/fonts/truetype/dejavu/{linux}.ttf"):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def lettering(draw, xy, words, size, color, style="label", width=None, **options):
    """Keep text inside the enamel border with wider fallback fonts."""
    if width and (length := font(size, style).getlength(words)) > width:
        size = int(size * width / length)
    draw.text(xy, words, font=font(size, style), anchor="mm", fill=color, **options)


def plover(draw, x, y, scale):
    def point(dx, dy):
        return x + dx * scale, y + dy * scale

    def oval(cx, cy, w, h, color):
        draw.ellipse([point(cx - w, cy - h), point(cx + w, cy + h)], color)

    def shape(color, *path):
        draw.polygon([point(*p) for p in path], color)

    for s in (-1, 1):
        draw.line([point(-4 + 11*s, 12), point(-9 + 14*s, 39),
                   point(1 + 27*s, 62), point(13 + 28*s, 62)],
                  fill=INK, width=max(1, round(5*scale)), joint="curve")
    shape(INK, (-34, -16), (-91, -15), (-39, 6))
    oval(-7, -1, 63, 34, WHITE)
    oval(32, -25, 30, 40, WHITE)
    shape(INK, (50, -49), (103, -38), (49, -34))
    shape(CORAL, (52, -47), (78, -42), (50, -37))
    oval(31, -49, 31, 24, INK)
    oval(24, -45, 28, 22, WHITE)
    shape(INK, (6, -55), (57, -55), (58, -37), (38, -35), (7, -40))
    oval(40, -48, 6, 6, SUN)
    oval(40, -48, 3.8, 3.8, INK)
    oval(42, -50, 1.4, 1.4, WHITE)
    draw.arc([point(-15, -67), point(72, -3)], 8, 163, fill=INK, width=max(1, round(12*scale)))
    shape(CEDAR, (-78, -17), (-22, -32), (14, -24), (25, -5), (-15, 11), (-55, -3))
    shape(SAND, (-74, -18), (-25, -31), (11, -22), (17, -11), (-25, -9))
    shape(INK, (-66, -12), (-13, -2), (-32, 4), (-61, -2))


def surf(draw, y, width, color, depth, offset=0):
    path = [(x, y + depth * sin(x * tau / (width / 3) + offset)) for x in range(width + 1)]
    draw.polygon(path + [(width, y + 500), (0, y + 500)], color)


def emblem():
    image = Image.new("RGB", (384, 384), GOLD)
    d = ImageDraw.Draw(image)
    d.ellipse((9, 9, 375, 375), CORAL)
    d.ellipse((50, 42, 334, 326), SUN)
    surf(d, 185, 384, FOAM, 6)
    surf(d, 207, 384, SEA, 7, 1.2)
    surf(d, 232, 384, PETROL, 8, 2.4)
    surf(d, 261, 384, SHELL, 8)
    plover(d, 184, 176, 1.53)
    for i in range(3):
        d.line((140+i*19, 291+i*7, 234-i*19, 291+i*7), fill=SAND, width=3)
    d.ellipse((2, 2, 381, 381), outline=GOLD, width=12)
    return image


def neon():
    image = Image.new("RGB", (1024, 288), INK)
    d = ImageDraw.Draw(image)
    label = "MOTEL"
    for r, color in ((12, CORAL), (5, PEACH)):
        lettering(d, (510, 129), label, 242, color, "sign", stroke_width=5, stroke_fill=color)
        image = image.filter(ImageFilter.GaussianBlur(r))
        d = ImageDraw.Draw(image)
    lettering(d, (510, 129), label, 242, CORAL, "sign", stroke_width=4, stroke_fill=PEACH)
    lettering(d, (510, 129), label, 242, BULB, "sign")
    return image


def wordmark():
    image = Image.new("RGB", (960, 184), PETROL)
    d = ImageDraw.Draw(image)
    lettering(d, (478, 87), "Strandläufer", 137, WHITE, "name", width=798,
              stroke_width=1, stroke_fill=WHITE)
    for x in (45, 915):
        d.polygon([(x-15, 95), (x, 59), (x+15, 95), (x, 131)], GOLD)
    return image


def vacancy(reverse=False):
    image = Image.new("RGB", (850, 250), GOLD)
    d = ImageDraw.Draw(image)
    d.polygon([(9, 60), (658, 60), (658, 16), (832, 125), (658, 234), (658, 190),
               (9, 190)], fill=CORAL)
    if reverse:
        image = image.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    lettering(ImageDraw.Draw(image), (514 if reverse else 336, 121), "Z I M M E R   F R E I",
              69, WHITE, width=590)
    return image


def reception():
    image = Image.new("RGB", (768, 126), NAVY)
    d = ImageDraw.Draw(image)
    lettering(d, (384, 60), "R E Z E P T I O N", 83, WHITE, width=622)
    for x in (46, 722):
        d.ellipse((x-8, 55, x+8, 71), GOLD)
    return image


def number(index):
    image = Image.new("RGB", (256, 150), NAVY)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((4, 4, 251, 145), radius=20, outline=BRASS, width=4)
    lettering(d, (128, 69), f"{index:02}", 132, WHITE)
    return image


def labels():
    image = Image.new("RGB", (900, 600), PETROL)
    d = ImageDraw.Draw(image)
    for n in range(20):
        x, y = 90 + (n % 5) * 180, 25 + (n // 5) * 150
        d.rounded_rectangle((x-32, y-19, x+32, y+19), radius=6, fill=GOLD)
        lettering(d, (x, y-2), f"{n+1:02}", 34, INK)
    return image


def poster():
    """A two-colour lighthouse and a cutter under a low evening sun."""
    image = Image.new("RGB", (448, 576), PEACH)
    d = ImageDraw.Draw(image)
    d.ellipse((134, 83, 397, 346), GOLD)
    for i in range(3):
        x, y = 46 + 142*i, 123 + 23*i
        d.rounded_rectangle((x, y, x + 101, y + 9), radius=4, fill=SHELL)
    surf(d, 287, 448, MINT, 3)
    surf(d, 319, 448, SEA, 4, 1)
    surf(d, 362, 448, PETROL, 5)
    for i in range(4):
        x = (30, 71, 218, 350)[i]
        d.line((x, 346+14*i, x+58, 346+14*i), fill=FOAM, width=4)
    d.polygon([(0, 271), (116, 288), (228, 338), (0, 319)], NAVY)
    d.polygon([(0, 260), (94, 268), (185, 316), (0, 307)], PETROL)
    for i in range(5):
        y, w = 137 + 28*i, 19 + 3*i
        d.polygon([(98-w, y), (98+w, y), (101+w, y+29), (95-w, y+29)], WHITE if i%2 else CORAL)
    d.rectangle((67, 133, 129, 141), INK)
    d.rectangle((81, 103, 115, 132), NAVY)
    d.rectangle((88, 106, 107, 129), BULB)
    d.polygon([(69, 103), (98, 79), (127, 103)], RUST)
    d.polygon([(218, 361), (365, 361), (338, 382), (245, 382)], INK)
    d.polygon([(289, 193), (289, 350), (225, 350)], WHITE)
    d.polygon([(295, 230), (356, 350), (295, 350)], CORAL)
    for x, y in ((182, 191), (216, 162), (356, 106)):
        for end in (-1, 1):
            d.arc((x+end*11-13, y, x+end*11+13, y+24), 210, 330, fill=NAVY, width=4)
    surf(d, 397, 448, NAVY, 8, 2.6)
    lettering(d, (224, 463), "LINDENHOLM", 62, WHITE, width=414)
    lettering(d, (224, 521), "An der Küste", 43, GOLD, "name")
    return image

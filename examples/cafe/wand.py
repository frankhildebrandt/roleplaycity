"""Original prints for the café walls, and a stand-alone wall clock."""

from math import cos, sin, tau

from PIL import Image, ImageDraw
from schrift import GOLD, IVORY, PINE, text

WATER = "#31666F"
CLAY = "#BA4F32"
MIST = "#94BFAB"


def frame(k, canvas):
    k.texture("druck", canvas)
    k.block("nuss", (0, 0, 0.824), (1.228, 0.083, 1.648), 0.012)
    k.block("messing", (0, -0.045, 0.824), (1.162, 0.019, 1.582), group="near")
    k.block("milch", (0, -0.055, 0.824), (1.14, 0.022, 1.56))
    k.print("druck", (0, -0.068, 0.824), 1.004, 1.419)
    for x in (-0.591, 0.591):
        for z in (0.023, 1.625):
            k.disc("messing", (x, -0.043, z), 0.01, 0.012, "fine", axis="+y", sides=6)


def bild_silbersee(k):
    image = Image.new("RGB", (512, 724), IVORY)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 511, 583), MIST)
    d.ellipse((262, 66, 469, 273), "#FAE3AC")
    d.polygon([(0, 133), (231, 331), (413, 226), (512, 185), (512, 403), (0, 403)], WATER)
    d.polygon([(0, 288), (135, 196), (336, 358), (496, 254), (512, 250), (512, 401), (0, 401)], PINE)
    d.rectangle((0, 391, 511, 584), WATER)
    for y in range(411, 578, 31):
        x = (y * 65) % 220
        d.line((x, y, x + 211, y), fill=MIST, width=3)
    d.polygon([(221, 295), (225, 482), (105, 482)], IVORY)
    d.polygon([(240, 205), (240, 481), (387, 481)], CLAY)
    d.polygon([(92, 495), (403, 495), (353, 535), (128, 535)], IVORY)
    for x in (86, 143, 166):
        y = 82 + x // 3
        d.line([(x - 17, y), (x, y + 11), (x + 18, y - 2)], fill=PINE, width=4)
    text(d, (256, 653), "Silbersee", 91, PINE, "italic")
    frame(k, image)


def bild_lindenkai(k):
    image = Image.new("RGB", (512, 724), IVORY)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 511, 577), "#F6CB92")
    d.ellipse((58, 72, 322, 336), "#E87D4F")
    for x, z, w, body in (
        (-32, 250, 134, CLAY),
        (99, 288, 128, IVORY),
        (224, 188, 153, WATER),
        (377, 257, 142, CLAY),
    ):
        d.rectangle((x, z, x + w, 486), body)
        d.polygon([(x - 8, z), (x + w / 2, z - w * 0.63), (x + w + 8, z)], PINE)
        d.rectangle((x + 14, z - 60, x + 30, z), PINE)
        for j in range(3):
            for h in range(3):
                px, py = x + 17 + j * (w - 20) / 3, z + 21 + 57 * h
                d.rectangle((px, py, px + 17, py + 34), PINE if j != h else GOLD)
    d.rectangle((0, 456, 511, 577), PINE)
    for i in range(-1, 4):
        x = i * 157 + 47
        d.pieslice((x - 84, 518, x + 84, 670), 180, 360, fill=MIST)
    d.line((0, 457, 511, 457), fill=GOLD, width=10)
    text(d, (256, 648), "Lindenkai", 85, CLAY, "italic")
    frame(k, image)


def wanduhr(k):
    image = Image.new("RGB", (384, 384), IVORY)
    d = ImageDraw.Draw(image)
    for i in range(60):
        a = i * tau / 60
        r = 151 if i % 5 == 0 else 167
        d.line(
            (192 + cos(a) * r, 192 + sin(a) * r, 192 + cos(a) * 177, 192 + sin(a) * 177),
            fill=PINE,
            width=9 if i % 5 == 0 else 3,
        )
    text(d, (192, 258), "L I N D E", 21, CLAY, "sans")
    d.line((192, 192, 107, 132), fill=PINE, width=16)
    d.line((192, 192, 309, 99), fill=PINE, width=10)
    k.texture("zeit", image)
    k.disc("tanne", (0, 0, 0.399), 0.399, 0.131, axis="+y", sides=48)
    k.disc("messing", (0, -0.063, 0.399), 0.378, 0.04, "near", axis="+y", sides=48)
    k.print("zeit", (0, -0.086, 0.399), 0.707, 0.707, circle=True)
    k.disc("messing", (0, -0.093, 0.399), 0.031, 0.04, "fine", axis="+y")

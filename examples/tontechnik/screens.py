"""Draw the arrangement window and the analyser from graphic primitives only."""

from functools import lru_cache
from math import exp, sin
from random import Random

from PIL import Image, ImageDraw

from .finishes import BLACK, CORAL, CYAN, GOLD, IVORY, MINT, RUBBER, SILVER, SLATE, STEEL, label, meter

TRACKS = (CORAL, "#EF9858", GOLD, MINT, CYAN, "#8DA4FF", "#D683F8", "#FA82A8")


def toolbar(draw, width, title):
    draw.rectangle((0, 0, width-1, 39), SLATE)
    draw.ellipse((14, 11, 31, 28), CORAL)
    draw.rectangle((47, 12, 61, 26), SILVER)
    draw.polygon(((79, 10), (94, 19), (79, 28)), MINT)
    label(draw, width*.38, 19, title, 17)
    draw.rounded_rectangle((width-222, 6, width-75, 33), 5, RUBBER)
    label(draw, width-148, 19, "00 : 02 : 18 . 40", 17, MINT)
    label(draw, width-38, 19, "48 kHz", 15)


@lru_cache
def arrangement():
    """Random short strokes suggest waveforms without encoding any musical material."""
    image = Image.new("RGB", (768, 432), BLACK)
    draw, rng = ImageDraw.Draw(image), Random(193)
    toolbar(draw, 768, "KAI   /   SESSION  07")
    for x in range(106, 716, 38):
        draw.line((x, 59, x, 424), SLATE, 1)
        if (x-106) % 76 == 0:
            label(draw, x+9, 50, str(1+(x-106)//19), 12, SILVER)
    for i, colour in enumerate(TRACKS):
        y = 81 + i*46
        draw.rectangle((7, y-18, 99, y+20), SLATE)
        draw.rectangle((7, y-18, 13, y+20), colour)
        label(draw, 35, y, f"{i+1:02d}", 17)
        draw.ellipse((58, y-6, 70, y+6), colour)
        draw.rectangle((78, y-6, 90, y+6), STEEL)
        x = 108 + (i*3 % 5)*38
        while x < 684:
            end = min(714, x + rng.choice((73, 111, 149, 187)))
            draw.rounded_rectangle((x, y-17, end, y+18), 4, colour)
            for u in range(x+3, end-2, 2):
                size = int(rng.uniform(.25, 1) * (8+6*sin(u*.09+i)))
                draw.line((u, y-size, u, y+size), BLACK, 2)
            x = end + rng.choice((3, 41, 79))
    draw.polygon(((402, 44), (423, 44), (413, 59)), IVORY)
    draw.line((413, 57, 413, 426), IVORY, 2)
    for i in range(2):
        meter(draw, 723+i*20, 418, 15, 50, 41-i*4, 7)
    return image


@lru_cache
def analyser():
    image = Image.new("RGB", (768, 432), RUBBER)
    draw = ImageDraw.Draw(image)
    toolbar(draw, 768, "KAI   /   SUMME")
    for y in range(64, 274, 42):
        draw.line((26, y, 735, y), SLATE, 2)
    for n in range(56):
        x = 36+n*12
        h = max(6, 104 + 24*sin(n*.45) + 32*sin(n*1.78) - 65*(n/55)**3)
        draw.rectangle((x, 264-h, x+8, 268), "#295E74")
        draw.line((x, 261-h, x+8, 261-h), CYAN, 3)
    curve = [(x, 187-93*exp(-((x-197)/84)**2)+42*exp(-((x-396)/71)**2)
              -67*exp(-((x-550)/113)**2)) for x in range(32, 716)]
    draw.line(curve, GOLD, 5)
    for i in (38, 164, 357, 530, 651):
        x, y = curve[i]
        draw.ellipse((x-8, y-8, x+8, y+8), GOLD, BLACK, width=2)
    for i, band in enumerate(("40", "100", "250", "630", "1.6k", "4k", "10k", "16k")):
        label(draw, 58+90*i, 282, band, 15, SILVER)
    for i in range(24):
        x = 13+31*i
        draw.rectangle((x, 300, x+25, 424), BLACK)
        draw.rectangle((x, 300, x+25, 307), TRACKS[i//3])
        meter(draw, x+5, 414, 15, 16, 5+((i*3+7)%11))
    return image

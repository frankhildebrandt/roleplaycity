"""Brushed nickel, turned brass and the three existing Kuttermond varieties."""

from math import tau
from random import Random

import numpy as np
from PIL import Image, ImageColor, ImageDraw

from brand import CREAM, GOLD, MINT, NAVY, cutter, star, text, waves

DRINKS = {"kai": (NAVY, "KAIGOLD"), "priel": ("#114C4A", "ROTER PRIEL"), "dorn": ("#802834", "SANDDORN")}


def medallion(key):
    """Reserve the cutter for the centre. Match the other valves to the label colours."""
    bg, name = DRINKS[key]
    image = Image.new("RGB", (288, 344), bg)
    d = ImageDraw.Draw(image)
    d.ellipse((6, 6, 281, 337), outline=GOLD, width=6)
    d.ellipse((16, 16, 271, 327), outline=CREAM, width=2)
    if key == "priel":
        cutter(d, 144, 136, 88, bg)
        text(d, 144, 247, name, 39, CREAM, "condensed", width=169)
    elif key == "kai":
        star(d, 144, 100, 38, GOLD)
        text(d, 144, 170, name, 58, CREAM, "condensed", width=220)
        for j, color in enumerate((GOLD, MINT)):
            waves(d, 70+j*14, 224+j*16, 148-j*28, 5, color, 5)
    else:
        d.ellipse((80, 52, 209, 181), fill=GOLD)
        d.ellipse((106, 41, 218, 153), fill=bg)
        for x, y, radius in ((154, 91, 23), (187, 120, 11), (188, 74, 7)):
            star(d, x, y, radius, CREAM)
        text(d, 144, 230, name, 54, CREAM, "condensed", width=199)
    image = image.resize((144, 172), Image.Resampling.LANCZOS)
    return image, Image.new("RGB", image.size, (255, 57, 0))


def ceramic(key):
    """Pool a little glaze at the neck of a porcelain handle."""
    color = ImageColor.getrgb(DRINKS[key][0])
    image = Image.new("RGB", (24, 96))
    finish = Image.new("RGB", image.size, (255, 55, 0))
    for y in range(96):
        gain = 1.14 + .14*np.sin(y*.08) + .03*np.cos(y*.25)
        image.paste(tuple(round(c*gain) for c in color), (0, y, 24, y+1))
    image.paste(GOLD, (0, 11, 24, 13))
    finish.paste((255, 70, 209), (0, 11, 24, 13))
    return image, finish


def alloy(key):
    """Break up the polish with fine circumferential brush marks and quieter tarnished areas."""
    tones = {"tapgold": ((217, 159, 83), 74), "nickel": ((164, 174, 175), 101), "spun": ((185, 196, 198), 83),
             "chrome": ((209, 218, 223), 48), "thread": ((183, 162, 119), 79)}
    base, rough = tones[key]
    y, x = np.indices((128, 64))
    a = tau*x/64
    wear = (.5+.5*np.cos(3*a + y*.19 + .56*np.sin(a*7)))**5
    lines = np.sin(y*2.4 + .25*np.cos(a*4)) + .5*np.sin(y*.81)
    if key == "thread":
        lines = 9*np.cos(2*tau*y/9 + a)
    if key == "spun":
        radius = np.hypot(2*x - 63, y - 63.5)
        lines = np.sin(2.4*radius) - 5*np.exp(-((radius-53)/1.7)**2)
        wear = .24 + .18*np.cos(radius*.38)
    gain = 1 + .026*lines - .076*wear
    rgb = (gain[..., None]*base).clip(0, 255).astype("uint8")
    orm = np.empty_like(rgb)
    orm[..., 0] = 255
    orm[..., 1] = rough - 3*lines + 32*wear
    orm[..., 2] = 248 - 39*wear
    return Image.fromarray(rgb), Image.fromarray(orm)


def tray(key):
    """Project one brushed surface across the slots, with a damp spot below each nozzle."""
    image = Image.new("RGB", (416, 80), "#a7b6ba")
    finish = Image.new("RGB", image.size, (255, 113, 235))
    d, f = ImageDraw.Draw(image), ImageDraw.Draw(finish)
    rng = Random(59)
    for x in range(416):
        shade = rng.randint(-10, 10)
        d.line((x, 0, x, 79), (166+shade, 179+shade, 182+shade))
        f.line((x, 0, x, 79), (255, 113-shade, 235))
    for u in (90, 208, 326):
        for _ in range(29):
            x, y = rng.gauss(u, 17), rng.gauss(42, 15)
            w = rng.choice((1, 1, 2, 3, 5))
            box = (x, y, x+w, y+w)
            d.ellipse(box, "#84979c", "#697d85")
            d.point((x+1, y+1), "#dbebec")
            f.ellipse(box, (255, 35, 23))
    if key == "perforated":
        for i in range(34):
            x = 7+12*i
            d.rounded_rectangle((x, 3, x+5, 76), 2, "#1a282f")
            f.rectangle((x, 3, x+5, 76), (255, 184, 9))
    return image, finish

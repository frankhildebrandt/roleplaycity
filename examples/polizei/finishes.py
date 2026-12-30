"""Shared paints and tileable base-colour prints. All artwork is generated locally."""

from functools import lru_cache
from random import Random

from PIL import Image, ImageDraw

PAINT = {
    "ink": "#142b42", "navy": "#163f64", "blue": "#1c6098", "sea": "#247d96",
    "teal": "#259eaa", "mint": "#94d6ce", "white": "#fff9ec",
    "gold": "#f8b744", "brass": "#c48940", "sun": "#fff1bd",
    "salmon": "#f47e58", "red": "#c64e3c", "wine": "#8f4338", "brick": "#b76044",
    "spruce": "#28575d", "sage": "#81ad9b", "grass": "#68a05b", "leaf": "#abc963",
    "coal": "#233042", "carbon": "#354654", "slate": "#476073", "zinc": "#638499",
    "chrome": "#dde1e6", "steel": "#92a9b5", "silver": "#c4d2d7", "paper": "#fffefa",
    "oak": "#d99958", "maple": "#efbd7c", "nut": "#9b5b39", "bark": "#66412f",
    "putty": "#bfac8f", "sand": "#ddc6a5", "ivory": "#f4e3bf", "lime": "#fff2d6",
    "glass": "#3e7189", "sky": "#88c9dd", "frost": "#c6e8ed",
    "clay": "#d7764e", "rust": "#ab4e38", "dune": "#f4c368", "cloud": "#e9e9d8",
    "pine": "#265441", "jade": "#398876", "lavender": "#8f91d4",
}


@lru_cache
def clinker():
    rng = Random(31)
    image = Image.new("RGB", (384, 192), "#d69d7f")
    draw = ImageDraw.Draw(image)
    for row in range(8):
        for col in range(6):
            x, y = 64*col - 32*(row % 2), 24*row
            tint = rng.choice(("#b95f45", "#c86b4a", "#b7573d", "#ac5642", "#c16347", "#c76d50"))
            for left in (x, x+384):
                draw.rounded_rectangle((left+1, y+1, left+62, y+22), 2, tint)
                draw.line((left+3, y+21, left+60, y+21), "#a6503d")
                draw.line((left+3, y+2, left+60, y+2), "#dc8160")
    return image


@lru_cache
def planks():
    rng = Random(2)
    image = Image.new("RGB", (512, 256), "#ac7246")
    draw = ImageDraw.Draw(image)
    for row in range(8):
        y = 32*row
        for column in range(2):
            x = 256*column - (row*89 % 256)
            colour = rng.choice(("#deaa70", "#e7b778", "#ebbd83", "#edbc7e", "#dfa873"))
            for left in (x, x+512):
                draw.rectangle((left+1, y+1, left+255, y+31), colour)
                draw.line((left+1, y+2, left+255, y+2), "#f6d29a")
            for _ in range(15):
                px, py = x+rng.randrange(150), y+rng.randint(4, 29)
                width = rng.randrange(32, 99)
                for left in (px, px+512):
                    draw.line((left, py, left+width//2, py+1, left+width, py),
                              rng.choice(("#dcab72", "#ebbc83")))
    return image


@lru_cache
def paving():
    image = Image.new("RGB", (256, 256), "#a6b0a9")
    draw = ImageDraw.Draw(image)
    rng = Random(19)
    for y in range(0, 256, 64):
        for x in range(0, 256, 64):
            draw.rectangle((x+1, y+1, x+63, y+63), rng.choice(("#e4dcca", "#ece3d1", "#e4e0cf")))
            for _ in range(40):
                draw.point((x+rng.randint(2, 62), y+rng.randint(2, 62)), "#bbad99")
    for x in range(0, 257, 128):
        for y in range(0, 257, 128):
            draw.polygon(((x-11, y), (x, y-11), (x+11, y), (x, y+11)), PAINT["slate"])
    return image


@lru_cache
def boards():
    image = Image.new("RGB", (192, 192), "#e8ead5")
    draw = ImageDraw.Draw(image)
    for y in range(0, 192, 32):
        draw.line((0, y, 191, y), "#8faaa0", 3)
        draw.line((0, y+3, 191, y+3), "#ffffe9", 2)
        draw.ellipse((17, y+20, 19, y+22), "#c7c7b7")
    return image


@lru_cache
def reflection():
    image = Image.new("RGB", (128, 192))
    draw = ImageDraw.Draw(image)
    for y in range(192):
        draw.line((0, y, 128, y), (41+y//3, 77+y//3, 103+y//3))
    for x, w in ((58, 23), (94, 7)):
        draw.polygon(((x, 0), (x+w, 0), (x+w-115, 192), (x-115, 192)), "#7ca7b6")
    for x, y in ((-9, 139), (49, 114), (101, 153)):
        draw.polygon(((x-36, y+24), (x, y), (x+36, y+24), (x+36, 192), (x-36, 192)), "#385873")
    return image


@lru_cache
def pantiles():
    image = Image.new("RGB", (256, 256), "#914335")
    draw = ImageDraw.Draw(image)
    rng = Random(82)
    for y in range(0, 256, 64):
        for x in range(0, 256, 32):
            draw.rectangle((x+1, y+1, x+30, y+60), rng.choice(("#cd6847", "#d3734f", "#c65c3e")))
            draw.rectangle((x+2, y+1, x+10, y+61), "#ad4e37")
            draw.rectangle((x+20, y+1, x+23, y+60), "#e58d61")
            draw.line((x+2, y+58, x+29, y+58), "#e8895b")
    return image

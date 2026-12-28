"""Small, seamless colour maps. One brick bond wraps all four walls across the window cuts."""

from functools import cache
from random import Random

import numpy as np
from PIL import Image, ImageDraw
from examples.glow import lamp

CHALK, LINEN, SAND, CLAY = "#FFFAEC", "#F2E9D7", "#E0CEAF", "#A1553C"
WOOD, OAK, HONEY, WALNUT = "#AD6C42", "#CB935C", "#E5BC7F", "#66412D"
BRASS, GOLD, ONYX, ZINC = "#BB844B", "#F2C67E", "#20272C", "#58616B"
GREEN, SAGE, MOSS, FOG = "#1D534B", "#A1C3AE", "#657F68", "#DFE7E1"
INK, TIDE, BLUE, SKY = "#233A4B", "#22747B", "#5189A3", "#ADCDCF"
BERRY, EMBER, MELON = "#9A413B", "#DA6E46", "#F2AD6F"
LAMP = lamp("#FFF1C7")


@cache
def brick():
    """Eight 25 cm headers per row with varied firing and a recessed mortar line."""
    y, x = np.indices((256, 512))
    row = y // 16
    u = (x + (row % 2)*32) % 512
    rng = np.random.default_rng(16)
    fire = rng.integers(-23, 21, (16, 8))[row, u // 64]
    shade = fire + 3*np.sin(.25*x + .75*y) + rng.integers(-8, 9, x.shape)
    shade[(u % 64 == 2) | (y % 16 == 2)] -= 24
    shade[(u % 64 == 63) | (y % 16 == 15)] += 15
    face = [162, 76, 52] + shade[..., None]*[1, .83, .67]
    face[(u % 64 < 2) | (y % 16 < 2)] = [201, 168, 138]
    return Image.fromarray(face.clip(0, 255).astype("uint8"))


@cache
def pantiles():
    """Rolled slate-grey pantiles, with one shadow under each lap."""
    y, x = np.indices((256, 256))
    t = x * np.pi/16
    v = (y + 3*np.sin(t)) % 64
    light = 14*np.cos(t - .3) + 7*np.sin(t*2) + .12*v
    light += np.random.default_rng(4).integers(-4, 5, x.shape)
    light[v < 3] -= 29
    light[(v >= 3) & (v < 5)] += 16
    return Image.fromarray(([66, 75, 85] + light[..., None]).clip(0, 255).astype("uint8"))


@cache
def oak():
    y, x = np.indices((256, 512))
    rng = np.random.default_rng(36)
    t = x * np.pi/256
    row = y // 32
    u = (x + (row*197)) % 512
    grain = y + 1.15*np.sin(5*t+y/11) + .45*np.sin(14*t+y/6)
    shade = rng.integers(-15, 13, 8)[row] + 4*np.sin(grain*1.35) + 2.8*np.sin(grain*.54)
    shade[(y % 32 == 0) | (u == 0)] -= 54
    shade[(y % 32 == 1) | (u == 1)] += 14
    return Image.fromarray(([204, 158, 109] + shade[..., None]*[1, .82, .68]).astype("uint8"))


@cache
def stone():
    rng = Random(213)
    picture = Image.new("RGB", (256, 256), "#DFD7C6")
    draw = ImageDraw.Draw(picture)
    for _ in range(2600):
        x, y = rng.randrange(256), rng.randrange(256)
        draw.line((x, y, x+rng.randrange(1, 5), y), rng.choice(("#CCC2AF", "#F5EDE2", "#EBE3D0")))
    for edge in (0, 128):
        draw.line((edge, 0, edge, 255), "#AFA79D")
        draw.line((0, edge, 255, edge), "#AFA79D")
    return picture


@cache
def quilt(colour, trim):
    """Double woven hems, a check and stepped rhombi on a dyed linen ground."""
    image = Image.new("RGB", (256, 128), colour)
    draw = ImageDraw.Draw(image)
    for x in range(8, 256, 16):
        for y in range(16, 126, 16):
            if (x+y) % 32 == 8:
                draw.polygon(((x-5, y), (x, y-4), (x+5, y), (x, y+4)), trim)
    for y in (4, 9, 119, 124):
        draw.line((0, y, 255, y), trim, 2)
    cloth = np.array(image).astype(int)
    cloth[::2] = cloth[::2] * 89 // 100
    cloth[:, ::3] = cloth[:, ::3] * 93 // 100
    return Image.fromarray(cloth.astype("uint8"))

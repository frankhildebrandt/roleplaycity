"""Small repeatable colour maps for the old warehouse and its new interior."""

from functools import lru_cache
from random import Random

import numpy as np
from PIL import Image, ImageDraw

INK, STEEL, IRON, GLASS = "#14242B", "#64767A", "#253941", "#769EA0"
TIDE, JADE, MIST = "#11535D", "#268083", "#9FC7BB"
WAX, PAPER, IVORY = "#D3BA96", "#F8E8C6", "#FFF5D9"
GOLD, BRASS = "#FFC768", "#BF823B"
RED, WINE, SLATE, FELT = "#D94B31", "#863634", "#344457", "#24303B"
OAK, ASH, NUT, COCOA = "#B46E43", "#D99C65", "#80472C", "#57372E"
LIGHT, DARK = "#C96F48", "#6F352B"


@lru_cache
def brick():
    """Stagger half-bricks across the seam and offset the darker, recessed lower beds."""
    rng = Random(765)
    image = Image.new("RGB", (256, 256), "#B59A7E")
    draw = ImageDraw.Draw(image)
    for row in range(16):
        for i in range(5):
            a = round(51.2*(i - .5*(row % 2)))
            w = round(51.2*(i + 1 - .5*(row % 2))) - a
            b = row*16
            tone = rng.choice(("#A5543A", "#93412E", "#A1492F", "#99462F", "#B75936", "#913F2D", "#B65F42"))
            for x in (a, a+256) if a < 0 else (a,):
                draw.rounded_rectangle((x+1, b+1, x+w-1, b+15), 1, tone)
                draw.line((x+2, b+1, x+w-2, b+1), LIGHT)
                draw.line((x+2, b+15, x+w-2, b+15), DARK)
                draw.line((x+w-1, b+2, x+w-1, b+14), "#803E2F")
    noise = np.random.default_rng(16).integers(-3, 4, (256, 256, 1))
    return Image.fromarray((np.asarray(image) + noise).astype("uint8"))


@lru_cache
def oak():
    """Old oak tongue-and-groove boards with filled nail holes and knots."""
    y, x = np.indices((192, 384))
    random = np.random.default_rng(71)
    u = (x + (y//24 % 4)*63) % 384
    v = y % 24
    grain = y + 1.2*np.sin(x*np.pi/48) + .8*np.sin(x*np.pi/24 + y*.13)
    tone = 4*np.sin(grain*1.3) + 2.6*np.cos(grain*.68) + random.integers(-2, 3, x.shape)
    tone += random.integers(-12, 14, (8, 2))[y//24, u//192]
    tone[(v == 0) | (u % 192 == 0)] -= 51
    tone[(v == 1) | (u % 192 == 1)] += 16
    tone[(abs(u % 192 - 5) <= 1) & ((v == 4) | (v == 20))] -= 53
    return Image.fromarray(([162, 101, 63] + tone[..., None]*[1, .78, .54]).astype("uint8"))


@lru_cache
def tiles():
    """Glazed porcelain in a two-tone harbour pattern."""
    image = Image.new("RGB", (128, 128), "#BCAF98")
    draw = ImageDraw.Draw(image)
    for x in range(0, 128, 32):
        for y in range(0, 128, 32):
            draw.rectangle((x+1, y+1, x+31, y+31), "#DFD8C0")
            for dx, dy in ((1, 1), (31, 31)):
                sign = 1 if dx == 1 else -1
                draw.polygon([(x+dx, y+dy), (x+dx+sign*10, y+dy), (x+dx, y+dy+sign*10)], TIDE)
    return image

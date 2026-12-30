"""Lime plaster, pale ash and wool, with colours taken from the shore at sunset."""

from functools import lru_cache
from random import Random

import numpy as np
from PIL import Image, ImageDraw
from examples.glow import lamp

SHELL, WHITE, LIME, SAND = "#E8E2D6", "#FFFDF4", "#FAF2DF", "#DFD1B4"
ASH, OAK, HONEY, WALNUT = "#D2A069", "#B87C4D", "#E6B77D", "#754832"
PETROL, INK, SLATE, SEA = "#204D4E", "#172E35", "#36545A", "#448E89"
FOAM, SUN, CORAL = "#CADFCF", "#FFC96C", "#E86F47"
BLACK, METAL = "#1D2225", "#9EABA9"
LIGHT = lamp("#FFEDBD")


@lru_cache
def ash():
    """Tile a four-course stagger without a visible joint at the texture boundary."""
    y, x = np.indices((256, 384))
    plank = y // 32
    u = (x + (plank % 4) * 96) % 384
    fibre = y + np.sin(x * np.pi/48 + y/8) + .62*np.sin(x * np.pi/16)
    shade = 3.6*np.sin(fibre * 1.84) + 2.5*np.sin(fibre * .46)
    shade += np.random.default_rng(16).integers(-9, 10, 8)[plank]
    shade[(y % 32 == 0) | (u == 0)] -= 58
    shade[(y % 32 == 1) | (u == 1)] += 8
    return Image.fromarray(([202, 158, 111] + shade[..., None]*[1, .84, .71]).astype("uint8"))


@lru_cache
def terrazzo():
    image = Image.new("RGB", (256, 256), "#DED8C9")
    draw, rng = ImageDraw.Draw(image), Random(39)
    for _ in range(1950):
        x, y = rng.randrange(256), rng.randrange(256)
        size = rng.choice((1, 1, 1, 2, 2, 3, 5))
        colour = rng.choice(("#CBBFAC", "#F8EEDD", "#CEC9BC", "#BAC4B8", "#DDBFA2", "#E9E0CF"))
        draw.polygon([(x, y), (x + size, y - 1), (x + size//2, y + size)], colour)
    for p in (0, 128):
        draw.line((0, p, 255, p), "#BCB4A3")
        draw.line((p, 0, p, 255), "#BCB4A3")
    return image


@lru_cache
def felt():
    """Bake the alternating rows of dyed wool into a small repeatable swatch."""
    y, x = np.indices((96, 96))
    variation = np.random.default_rng(127).integers(-6, 7, x.shape)
    variation += 4 * ((x // 2 + y // 3) % 2)
    return Image.fromarray(([47, 80, 83] + variation[..., None]).astype("uint8"))


@lru_cache
def carpet():
    """Woven sun and receding wave bands on a midnight ground."""
    image = Image.new("RGB", (384, 288), INK)
    draw = ImageDraw.Draw(image)
    draw.ellipse((111, 63, 273, 225), SUN)
    for i in range(6):
        x = i * 64
        draw.pieslice((x, 110, x+64, 174), 180, 360, SEA)
    draw.rectangle((0, 142, 384, 288), SEA)
    for y in range(152, 300, 21):
        for x in range(-32, 384, 64):
            draw.arc((x, y, x+64, y+28), 0, 180, PETROL, 7)
    for margin, colour, w in ((4, ASH, 4), (13, LIME, 2), (19, CORAL, 4)):
        draw.rounded_rectangle((margin, margin, 383-margin, 287-margin), 9, outline=colour, width=w)
    for x in range(28, 362, 12):
        for y in (9, 278):
            draw.polygon([(x-4, y), (x, y-3), (x+4, y), (x, y+3)], SAND)
    for x in range(92, 293, 20):
        y = 146-round((110**2-(x-192)**2)**.5)
        draw.line((x, y, x+(192-x)*.15, y+(146-y)*.15), SUN, 3)
    data = np.array(image).astype(int)
    data[::2] = data[::2] * 89 // 100
    data[1::2, ::3] = data[1::2, ::3] * 94 // 100
    data[::2, 1::3] = data[::2, 1::3] * 95 // 100
    return Image.fromarray(data.astype("uint8"))

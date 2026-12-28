"""Small repeating swatches. Dimensions in wall and floor UVs are in metres."""

from functools import cache
from random import Random

import numpy as np
from PIL import Image, ImageDraw
from examples.glow import lamp

MILK, SAND, LINEN, WHITE = "#F5E9CE", "#E1CDAB", "#EADCC4", "#FFFDF1"
BLUE, GREEN, RUST, TEAL = "#304E69", "#557568", "#B8593C", "#22555A"
SKY, APRICOT, SAGE, MIST = "#C7D9DE", "#F8D8BA", "#D2DEC4", "#CBDEDA"
INK, IRON, ZINC, BRASS = "#142D39", "#283E46", "#849695", "#D29A55"
OAK, ASH, CHESTNUT, DARK = "#BB804B", "#DDA971", "#875137", "#543528"
LENS, SUN, ROSE, REED = "#FFE1A8", "#E8AC45", "#C56756", "#7B9166"
GLOW = lamp(LENS)


@cache
def brick():
    """Stagger half bricks across the left and right edge of a 2.0 × 1.0 m tile."""
    rng = Random(31)
    image = Image.new("RGB", (512, 256), "#B7987A")
    draw = ImageDraw.Draw(image)
    for row in range(10):
        y = round(row * 25.6)
        for column in range(8):
            x = column * 64 - (row % 2) * 32
            r = rng.choice((131, 146, 155, 164, 170, 179, 185))
            colour = r, round(r * rng.uniform(.405, .51)), round(r * rng.uniform(.28, .385))
            for u in (x, x + 512):
                draw.rounded_rectangle((u + 1, y + 1, u + 62, round((row + 1)*25.6) - 2), 2, colour)
                draw.line((u + 2, y + 1, u + 60, y + 1), "#794438")
                draw.line((u + 1, y + 3, u + 1, y + 21), "#87443A")
    noise = np.random.default_rng(42).integers(-6, 7, (256, 512, 1))
    return Image.fromarray((np.array(image) + noise).astype("uint8"))


@cache
def boards():
    """Oiled oak with alternating grain and a staggered butt joint every 2.56 m."""
    y, x = np.indices((192, 384))
    strip, v = y // 24, y % 24
    u = (x + (strip * 5 % 8) * 48) % 384
    fibre = v + 1.65*np.sin(u*np.pi/96 + strip) + .4*np.cos(u*np.pi/32 + v*.5)
    shade = 3.2*np.sin(fibre * 2.9) + 2.3*np.sin(fibre * 1.1)
    shade += np.array([5, -12, 3, -4, 9, -5, 5, -3])[strip]
    shade[(v == 0) | (u == 0)] -= 48
    shade[(v == 1) & (u > 1)] += 8
    return Image.fromarray(([202, 158, 109] + shade[..., None] * [1, .84, .70]).astype("uint8"))


@cache
def tiles():
    """Four hand-painted cement tiles with compass stars and dark corner inlays."""
    image = Image.new("RGB", (256, 256), LINEN)
    draw = ImageDraw.Draw(image)
    for x in (64, 192):
        for y in (64, 192):
            draw.rectangle((x-64, y-64, x+63, y+63), MILK, outline="#C3B69E", width=2)
            for u in (-1, 1):
                for v in (-1, 1):
                    draw.polygon([(x+62*u, y+62*v), (x+28*u, y+62*v), (x+62*u, y+28*v)], TEAL)
                    draw.polygon([(x+14*u, y+14*v), (x+40*u, y+40*v), (x+14*u, y+25*v)], GREEN)
                    draw.polygon([(x+14*u, y+14*v), (x+40*u, y+40*v), (x+25*u, y+14*v)], GREEN)
            draw.polygon([(x-48, y), (x-10, y-10), (x, y-48), (x+10, y-10),
                          (x+48, y), (x+10, y+10), (x, y+48), (x-10, y+10)], BLUE)
            draw.ellipse((x-6, y-6, x+6, y+6), SUN)
    return image

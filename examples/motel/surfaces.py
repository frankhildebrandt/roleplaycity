"""Small, deterministic albedo panels. All joinery and fabric patterns use local UVs."""

from math import sin, tau

import numpy as np
from PIL import Image, ImageColor, ImageDraw

from art import lettering
from palette import BRASS, CORAL, FOAM, GOLD, INK, MINT, NAVY, OAK, PETROL, SAND, SHELL, WHITE


def boards(color, rows, width=384):
    y, x = np.indices((rows * 16, width))
    plank = y // 16
    grain = y + .69*np.sin(.052*x + plank) + .68*np.sin(.013*x + plank*3)
    shade = .979 + .064*np.sin(plank*19.31) + .026*np.sin(grain*3.41)
    shade += .013*np.sin(grain*5.22 + x*.115)
    shade[y % 16 == 0] *= .68
    shade[y % 16 == 1] *= 1.07
    data = np.array(ImageColor.getrgb(color)) * shade[..., None]
    return Image.fromarray(data.clip(0, 255).astype("uint8"))


def parquet():
    image = boards("#E1AA70", 28)
    d = ImageDraw.Draw(image)
    for i in range(28):
        x = i * 139 % 273
        for joint in (x, x + 273):
            d.line((joint, 16*i, joint, 16*i+15), fill=OAK)
    return image


def deck():
    return boards("#C99565", 13, 384)


def siding():
    return boards("#399997", 18, 320)


def glazing():
    """Keep the window grid readable in the far LOD with a single quad."""
    image = Image.new("RGB", (192, 128), MINT)
    draw = ImageDraw.Draw(image)
    draw.rectangle((0, 0, 191, 127), outline=SHELL, width=6)
    for x in (53, 139):
        draw.line((x, 0, x, 127), fill=WHITE, width=4)
    draw.line((0, 31, 191, 31), fill=WHITE, width=5)
    return image


def paneling():
    return boards("#91C5B9", 29, 128).transpose(Image.Transpose.ROTATE_90)


def ceramic():
    image = Image.new("RGB", (384, 384), "#F3EBD4")
    d = ImageDraw.Draw(image)
    for i in range(12):
        for j in range(12):
            x, y = 32*i, 32*j
            if j == 4:
                d.rectangle((x+1, y+1, x+30, y+30), fill=NAVY)
                d.polygon([(x+2, y+16), (x+16, y+2), (x+30, y+16), (x+16, y+30)], GOLD)
                d.ellipse((x+11, y+11, x+21, y+21), fill=CORAL)
            else:
                d.rectangle((x+1, y+1, x+30, y+30), fill=(FOAM, "#AED8CC", "#B6DECE")[(i*i+2*j)%3])
                d.line((x+3, y+3, x+28, y+3), fill=WHITE)
    return image


def tiles():
    image = Image.new("RGB", (384, 384), SHELL)
    d = ImageDraw.Draw(image)
    for x in range(0, 385, 48):
        for y in range(0, 385, 48):
            d.rectangle((x-24, y-24, x+23, y+23), outline=SAND)
            for s in (-1, 1):
                d.polygon([(x, y+1*s), (x-7, y+9*s), (x, y+22*s), (x+7, y+9*s)], PETROL)
                d.polygon([(x+1*s, y), (x+9*s, y-7), (x+22*s, y), (x+9*s, y+7)], MINT)
            d.ellipse((x-4, y-4, x+4, y+4), fill=CORAL)
    return image


def woven(base, stripe):
    image = Image.new("RGB", (320, 256), base)
    d = ImageDraw.Draw(image)
    for y in (4, 17, 211, 224):
        d.rectangle((0, y, 319, y+7), fill=stripe)
    for y in (27, 204):
        d.rectangle((0, y, 319, y+3), fill=BRASS)
    for y in (61, 116, 171):
        for x in range(20, 320, 40):
            d.polygon([(x-16, y), (x, y-19), (x+16, y), (x, y+19)], stripe)
            d.polygon([(x-10, y), (x, y-12), (x+10, y), (x, y+12)], base)
            d.rectangle((x-3, y-3, x+3, y+3), fill=BRASS)
    y, x = np.indices((256, 320))
    thread = np.where((y//2 + x//2) % 2, x, y)
    tone = np.where(thread % 2, .92, 1.035)
    return Image.fromarray((np.asarray(image)*tone[..., None]).clip(0, 255).astype("uint8"))


def curtain():
    image = Image.new("RGB", (64, 256), WHITE)
    d = ImageDraw.Draw(image)
    for x in range(0, 64, 16):
        d.rectangle((x, 0, x+7, 255), fill=MINT)
    for y in (4, 246, 250):
        d.line((0, y, 63, y), fill=PETROL, width=2)
    return image


def welcome(greeting="Moin!"):
    image = boards("#CB945B", 10, 352)
    d = ImageDraw.Draw(image)
    d.rectangle((6, 6, 345, 153), outline=INK, width=5)
    lettering(d, (176, 76), greeting, 91, INK, "name", stroke_width=2, stroke_fill=INK)
    d.line([(x, 126 + 4*sin(x*tau/56)) for x in range(61, 292)], fill=INK, width=4)
    return image

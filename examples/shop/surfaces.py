"""Small repeatable patterns drawn directly at the facade and floor proportions."""

from random import Random

from PIL import Image, ImageDraw

from model import BEECH, BLUE, CREAM, FOAM, GOLD, NAVY, SEA


def floor():
    rng = Random(21)
    image = Image.new("RGB", (1024, 896), "#A29681")
    d = ImageDraw.Draw(image)
    for row in range(28):
        for col in range(32):
            x, y = col * 32, row * 32
            tile = rng.choice(("#EFE3C8", "#E6DAC0", "#F8EDD5", "#F3E8D0"))
            if col in (1, 30) or row in (1, 26):
                tile = BLUE if (col + row) % 2 else SEA
            d.rectangle((x, y, x + 30, y + 30), fill=tile)
            d.line((x, y, x + 30, y), fill="#FFECCB" if tile not in (SEA, BLUE) else FOAM)
    for row in range(1, 28):
        for col in range(1, 32):
            x, y = col * 32, row * 32
            if (col + row) % 2 == 0:
                d.polygon([(x - 6, y), (x, y - 6), (x + 6, y), (x, y + 6)], fill="#99886D")
                d.polygon([(x - 5, y), (x, y - 5), (x + 5, y), (x, y + 5)], fill=NAVY)
    d.rectangle((66, 66, 956, 828), outline=GOLD, width=3)
    return image


def brick():
    image = Image.new("RGB", (1024, 384), "#E4C196")
    d = ImageDraw.Draw(image)
    rng = Random(83)
    for row in range(32):
        for col in range(-1, 32):
            x, y = col * 32 + row % 2 * 16, row * 12
            colour = rng.choice(("#C16146", "#AE4A34", "#B8553A", "#CF6D47", "#A74B37", "#BA553A"))
            d.rounded_rectangle((x, y, x + 30, y + 10), 1, fill=colour)
            d.line((x + 1, y + 10, x + 29, y + 10), fill="#863F2A")
    return image


def shingles():
    image = Image.new("RGB", (1152, 704), "#8D392F")
    d = ImageDraw.Draw(image)
    rng = Random(52)
    for j in range(16):
        for i in range(-1, 36):
            x, y = i * 32 + (j % 2) * 16, j * 44
            colour = rng.choice(("#D75837", "#C34D31", "#E06B41", "#D35C38"))
            d.rounded_rectangle((x, y - 3, x + 30, y + 40), radius=5, fill=colour)
            d.rounded_rectangle((x + 1, y - 2, x + 8, y + 40), radius=2, fill="#F38553")
            d.line((x + 20, y, x + 20, y + 40), "#BA4A34", 4)
    return image


def boards():
    image = Image.new("RGB", (512, 96), CREAM)
    d = ImageDraw.Draw(image)
    for x in range(0, 512, 11):
        d.line((x, 0, x, 96), BEECH)
        d.line((x + 1, 0, x + 1, 96), "#FFF9DC")
    return image


def panels():
    image = Image.new("RGB", (960, 112), "#3C8180")
    d = ImageDraw.Draw(image)
    for x in range(0, 960, 80):
        d.rectangle((x + 4, 7, x + 75, 101), outline="#245E68", width=5)
        d.rectangle((x + 8, 11, x + 71, 97), outline="#69B4A8", width=2)
    return image

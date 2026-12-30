"""Inlaid terrazzo and brass dividers for the long airport benches."""

from random import Random

from PIL import Image, ImageDraw


def terrazzo():
    image = Image.new("RGB", (768, 384), "#354E51")
    d = ImageDraw.Draw(image)
    rng = Random(21)
    chips = ("#72837C", "#867963", "#25393C", "#233F44", "#4A6566", "#9B9781")
    for _ in range(17000):
        x, y = rng.randrange(768), rng.randrange(384)
        w, h = rng.choice((1, 1, 2, 3, 5)), rng.choice((1, 2, 3))
        d.polygon([(x-w, y), (x+rng.randint(-w, w), y-h), (x+w, y+1),
                   (x+rng.randint(-w, w), y+h)], rng.choice(chips))
    for x in range(0, 768, 96):
        d.line((x, 0, x, 384), "#242F2D", 1)
    for y in range(0, 384, 96):
        d.line((0, y, 768, y), "#242F2D", 1)
    for x in range(96, 768, 96):
        for y in range(96, 384, 96):
            d.ellipse((x-5, y-5, x+5, y+5), "#233F44", "#D4AB67")
            d.ellipse((x-2, y-2, x+2, y+2), "#E8CE91")
    for border in (3, 18, 24):
        d.rectangle((border, border, 767-border, 383-border), outline="#D4AB67", width=2)
    for i in range(12):
        x = i * 64 + 32
        for y in (11, 372):
            d.polygon([(x-11, y), (x, y-5), (x+11, y), (x, y+5)], "#E8CE91")
    return image


def inset(m):
    tile = m.box("#32403C", (0, 0, 0.006), (6, 3, 0.012))
    m.top(tile, terrazzo)

"""Small repeatable finishes for the shop's timber, metal and produce."""

from math import pi, sin, tau
from random import Random

from PIL import Image, ImageColor, ImageDraw


def tint(colour, amount):
    return tuple(max(0, min(255, v + amount)) for v in ImageColor.getrgb(colour))


def grain(colour, vertical=False, width=64):
    """Draw split grain along the long axis of a board."""
    image = Image.new("RGB", (192, width), colour)
    d = ImageDraw.Draw(image)
    rng = Random(53)
    for y in range(1, width, 2):
        x = rng.randrange(-24, 178)
        end = x + rng.randrange(28, 132)
        points = [(u, y + sin(u * .06 + y * .21) * 1.4) for u in range(x, end, 3)]
        d.line(points, tint(colour, rng.choice((-22, -13, -7, 12, 17))))
    for x, y in ((37, round(width * .28)), (133, round(width * .76))):
        for r in (5, 3, 1):
            d.ellipse((x - r * 3, y - r, x + r * 3, y + r), outline=tint(colour, -14))
    return image.transpose(Image.Transpose.ROTATE_90) if vertical else image


def perforations(colour, cols, rows):
    """Stamped holes in the back plate, with a bright lower lip."""
    image = Image.new("RGB", (cols * 10, rows * 10), colour)
    d = ImageDraw.Draw(image)
    for x in range(4, image.width, 10):
        for y in range(4, image.height, 10):
            d.ellipse((x - 1, y - 1, x + 1, y + 2), tint(colour, 26))
            d.ellipse((x - 1, y - 1, x + 1, y + 1), tint(colour, -42))
    return image


def peel(colour, blush, flecks):
    """Blend a sunlit cheek into the peel and place scattered pores along the latitude bands."""
    image = Image.new("RGB", (160, 80))
    d = ImageDraw.Draw(image)
    rng = Random(16)
    colours = list(zip(ImageColor.getrgb(colour), ImageColor.getrgb(blush)))
    for x in range(160):
        cheek = (1 + sin(tau * x / 160 + 2.4)) / 2
        for y in range(80):
            v = y / 79
            mix = round(6 * cheek ** 2 * sin(v * pi)) / 6
            shade = round(5 * (v - .5)) * 6
            image.putpixel((x, y), tuple(min(255, max(0, round(a + (b - a) * mix + shade)))
                                        for a, b in colours))
    for _ in range(flecks):
        x, y = rng.randrange(160), rng.randrange(7, 74)
        d.point((x, y), rng.choice((tint(colour, -40), tint(blush, 44))))
    return image

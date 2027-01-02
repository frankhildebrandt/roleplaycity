"""Fabric, leather and paper together with the marks of the companies that sell them."""

from functools import cache, partial
from math import cos, pi, sin

import numpy as np
from PIL import Image, ImageColor, ImageDraw

from examples.finish import Finish

PETROL, AMBER = "#114b50", "#f5ad2c"
WINE, OLD_GOLD = "#4f1b2d", "#b18a20"
OCHRE, CREAM = "#5f4a1e", "#f1e2b8"
BLUE, PALE = "#173274", "#fff1d6"
GREEN, LAMP = "#16433e", "#ffc15e"
RED, YELLOW = "#b92d28", "#f6b73c"
MAROON, MUSTARD = "#5b1f2a", "#d8a032"
KRAFT, FOLD, SHADE = "#cf9f63", "#b98950", "#8d683b"
CORD, WOOD = "#c8b189", "#8a5a34"
BLACK, GRAPHITE, STEEL = "#1f2425", "#39413f", "#b4b7b2"


def tinted(color, tone):
    rgb = np.array(ImageColor.getrgb(color))
    return Image.fromarray((tone[..., None] * rgb).round().clip(0, 255).astype("uint8"))


def canvas(color, size=256):
    """Plain weave of a coated pack cloth."""
    y, x = np.indices((size, size))
    thread = np.where((x // 2 + y // 2) % 2, x % 2, y % 2)
    return tinted(color, .95 + .08 * thread + .025 * np.sin(x * pi / 32) * np.sin(y * pi / 64))


def hide(color, size=256, seed=7):
    """Fine leather grain with a slightly lighter, worn middle."""
    noise = np.random.default_rng(seed).normal(size=(size, size))
    for axis in (0, 1):
        noise = (np.roll(noise, 1, axis) + 2 * noise + np.roll(noise, -1, axis)) / 4
    return tinted(color, 1 + .07 * noise / noise.std() * .6)


def creased(color, size=256, seed=3):
    """Kraft paper after the first use: a few straight folds in both directions."""
    random = np.random.default_rng(seed)
    y, x = np.indices((size, size)) / size
    tone = np.ones((size, size))
    for _ in range(9):
        a, offset, depth = random.uniform(-.7, .7), random.uniform(0, 1), random.uniform(.03, .07)
        distance = (x * sin(a) + y * cos(a) - offset) * size
        tone -= depth * np.exp(-(distance / 2.2) ** 2) - depth * .6 * np.exp(-((distance - 4) / 3) ** 2)
    return tinted(color, tone + .012 * random.normal(size=tone.shape))


PACK, PACK_DARK = partial(canvas, PETROL), partial(canvas, GRAPHITE)
SPORT, SPORT_DARK = partial(canvas, BLUE), partial(canvas, BLACK)
LEATHER, SADDLE = partial(hide, WINE), partial(hide, "#7b5427", seed=11)
PAPER, BAG = partial(creased, KRAFT), partial(creased, GREEN, seed=8)

FINISHES = {
    PACK: Finish(.82, depth=.7), PACK_DARK: Finish(.85, depth=.7),
    SPORT: Finish(.78, depth=.7), SPORT_DARK: Finish(.85, depth=.7),
    LEATHER: Finish(.46, depth=.35), SADDLE: Finish(.5, depth=.35),
    PAPER: Finish(.9, depth=1.2), BAG: Finish(.8, depth=1),
    OLD_GOLD: Finish(.34, 1), STEEL: Finish(.36, 1), AMBER: Finish(.6),
}


def plate(color, width=128, height=128):
    image = Image.new("RGB", (4 * width, 4 * height), color)
    return image, ImageDraw.Draw(image)


def done(image):
    return image.resize((image.width // 4, image.height // 4), Image.Resampling.LANCZOS)


@cache
def wave():
    """The sun over three waves of Wind und Wetter."""
    image, d = plate("#0d3b3f", 96, 96)
    d.ellipse((130, 62, 254, 186), AMBER)
    for row in range(3):
        line = [(56 + i * 8, 222 + row * 46 + 17 * sin(i * pi / 9)) for i in range(35)]
        d.line(line, AMBER if row == 0 else "#f3eedf", 20, joint="curve")
    return done(image)


@cache
def winged():
    """The winged F of Fleetleder, stamped in gold on its own leather."""
    image, d = plate(WINE, 128, 64)
    d.rectangle((232, 52, 266, 208), OLD_GOLD)
    d.rectangle((232, 52, 330, 84), OLD_GOLD)
    d.rectangle((232, 112, 306, 140), OLD_GOLD)
    for side, edge in ((-1, 222), (1, 340)):
        for i in range(3):
            y = 66 + i * 32
            reach = 130 - i * 34
            d.polygon([(edge, y), (edge + side * reach, y - 18), (edge + side * (reach - 24), y + 10), (edge, y + 18)],
                      OLD_GOLD)
    return done(image)


@cache
def track():
    """The running track of Ironhook Athletic."""
    image, d = plate(BLUE, 192, 96)
    for i in range(3):
        d.rounded_rectangle((90 + i * 44, 44 + i * 44, 678 - i * 44, 340 - i * 44), 150 - i * 44, None, PALE, 20)
    return done(image)


@cache
def tower():
    """The chess tower of Rook Market."""
    image, d = plate(GREEN, 128, 160)
    d.rectangle((136, 470, 376, 530), LAMP)
    d.polygon([(186, 260), (326, 260), (350, 450), (162, 450)], LAMP)
    d.rectangle((150, 180, 362, 240), LAMP)
    for x in (150, 231, 312):
        d.rectangle((x, 116, x + 50, 190), LAMP)
    return done(image)


@cache
def hare():
    """The burger with hare ears of Hopper's, printed in red and gold on kraft paper."""
    image = creased(KRAFT, 176).crop((0, 0, 160, 176)).resize((640, 704))
    d = ImageDraw.Draw(image)
    for x in (236, 404):
        d.ellipse((x - 52, 30, x + 52, 330), RED)
        d.ellipse((x - 22, 80, x + 22, 300), "#e8a24c")
    d.pieslice((90, 210, 550, 590), 180, 360, RED)
    d.rounded_rectangle((74, 420, 566, 466), 22, "#5f8a31")
    d.rounded_rectangle((94, 482, 546, 540), 24, "#5b2415")
    d.rounded_rectangle((94, 556, 546, 640), 40, RED)
    for x, y in ((200, 330), (270, 280), (350, 275), (430, 325), (320, 345)):
        d.ellipse((x - 18, y - 9, x + 18, y + 9), "#ffe2a4")
    return done(image)


@cache
def crossed():
    """The two bands of Thornvane, pressed into the holster."""
    image, d = plate("#7b5427", 64, 32)
    d.rectangle((0, 34, 256, 74), OCHRE)
    d.rectangle((0, 84, 256, 96), CREAM)
    return done(image)


@cache
def bulkhead():
    """The two bulkheads of Bulkhead Freight with the arrow that leads through."""
    image, d = plate(MAROON, 64, 102)
    for x in (22, 206):
        d.rectangle((x, 110, x + 28, 298), MUSTARD)
    d.rectangle((66, 186, 136, 222), MUSTARD)
    d.polygon([(130, 150), (192, 204), (130, 258)], MUSTARD)
    return done(image)

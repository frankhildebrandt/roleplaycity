"""The salon palette and its repeatable opaque surface maps."""

from functools import lru_cache
from math import tau
from random import Random

import numpy as np
from PIL import Image, ImageDraw
from examples.finish import Finish
from examples.glow import lamp

INK, DEEP, TEAL, TIDE, MINT = "#10272B", "#073D41", "#075956", "#1C7972", "#98C3AF"
BRONZE, BRASS, GOLD = "#886036", "#C29B59", "#E6C57C"
WALNUT, OAK = "#50312A", "#B87549"
CREAM, LINEN, PEARL = "#F2E2C2", "#FFF2D4", "#FAF8EF"
OPAL = lamp("#FFEDBA")
STEEL, CHROME, GLASS = "#72878B", "#CBD8D5", "#9CBDC2"
RUST, CORAL, ROSE = "#A3462D", "#DD7350", "#F2B592"
BLACK, CHARCOAL, RED, BLUE = "#182123", "#354345", "#C82F38", "#224B82"


@lru_cache
def walnut():
    """Quarter-sawn walnut, with continuous grain across neighbouring veneers."""
    y, x = np.indices((192, 384))
    knots = .85*np.sin(tau*x/384) + .43*np.sin(tau*(3*x/384 + y/192))
    lines = y + 3.2*knots + .7*np.sin(tau*(x/384 + 2*y/192))
    tone = 9*np.sin(tau*lines/32) + 4*np.sin(tau*lines/6) + 3*np.sin(tau*lines/3)
    tone += np.random.default_rng(42).normal(0, 1.8, x.shape)
    pixels = [131, 77, 52] + tone[..., None]*[1, .84, .64]
    return Image.fromarray(pixels.astype("uint8"))


@lru_cache
def veneer():
    """Filter the same walnut for small furniture before baking its relief maps."""
    return walnut().resize((192, 96), Image.Resampling.LANCZOS)


@lru_cache
def terrazzo():
    """Ivory aggregate with small chips of slate, oyster shell and terracotta."""
    image = Image.new("RGB", (512, 512), "#DDD1B9")
    d, rng = ImageDraw.Draw(image), Random(326)
    for _ in range(2500):
        x, y = rng.randrange(512), rng.randrange(512)
        r = rng.choice((1, 1, 1, 2, 2, 3, 5))
        c = rng.choice(("#CBBDA7", "#F9ECD5", "#EBDEC9", "#BFB5A4", "#F2E3CD", "#AD9784"))
        if r >= 3 and rng.random() < .28:
            c = rng.choice(("#8C847B", "#A76E52", "#688787"))
        d.polygon([(x-r, y), (x, y-r), (x+r, y-r//2), (x+r//2, y+r)], c)
    for i in (0, 256):
        d.line((i, 0, i, 512), "#B6A791", 2)
        d.line((0, i, 512, i), "#B6A791", 2)
    return image


@lru_cache
def zellige():
    """Bottle-green glazed finger tiles, staggered reflections along their lips."""
    image = Image.new("RGB", (256, 256), "#18413C")
    d, rng = ImageDraw.Draw(image), Random(65)
    for x in range(0, 256, 32):
        for y in range(0, 256, 128):
            c = rng.choice(("#166762", "#246B63", "#176360", "#246F69", "#206964"))
            d.rectangle((x+1, y+1, x+30, y+126), c)
            d.line((x+2, y+118, x+2, y+2, x+29, y+2), "#39847B", 2)
            d.line((x+29, y+5, x+29, y+125, x+4, y+125), "#10544F", 2)
            d.line((x+5, y+5, x+5, y+rng.randrange(26, 110)), "#348277", 2)
    return image


@lru_cache
def reeded():
    """Vertical flutes diffuse the light across the privacy windows."""
    y, x = np.indices((160, 128))
    ribs = 10*np.sin(tau*x/16) + 5*np.sin(tau*x/8)
    sky = 12*np.cos(2.8*y/160) + 18*np.exp(-((y-52 + 6*np.cos(tau*x/128))/16)**2)
    return Image.fromarray(([142, 175, 179] + (ribs+sky)[..., None]).astype("uint8"))


@lru_cache
def silver():
    """Broad reflected window lights in a cool, silvered mirror."""
    y, x = np.indices((512, 384))
    u, v = x / 384, y / 512
    pane = u + .66*v
    light = 15*np.cos(5*u) + 24*np.sin(5*v) + 38*np.exp(-((pane-.85)/.1)**2)
    for start, width, gain in ((.49, .19, 18), (.70, .04, 25), (1.22, .09, 14), (1.33, .02, 14)):
        light += gain*((pane > start) & (pane < start+width))
    pixels = [153, 182, 183] + light[..., None]*[1, .90, .77]
    return Image.fromarray(np.clip(pixels, 0, 250).astype("uint8"))


# Smooth where customers look closely. Plaster, fabric and prints stay matte.
FINISHES = {
    BRONZE: Finish(.42, 1), BRASS: Finish(.30, 1), GOLD: Finish(.26, 1),
    STEEL: Finish(.38, 1), CHROME: Finish(.16, 1), GLASS: Finish(.12),
    TEAL: Finish(.52), DEEP: Finish(.52), TIDE: Finish(.52), CREAM: Finish(.40), PEARL: Finish(.30),
    INK: Finish(.45), BLACK: Finish(.38), CHARCOAL: Finish(.45), WALNUT: Finish(.48), OAK: Finish(.52),
    walnut: Finish(.44, depth=1.6), terrazzo: Finish(.24, depth=.5), zellige: Finish(.16, depth=2.4),
    silver: Finish(.10), veneer: Finish(.44, depth=.8),
}

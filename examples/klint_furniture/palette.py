"""Refinish the existing UV islands without shifting the upholstery seams or lamp diffusers."""

import numpy as np
from PIL import Image, ImageColor

from examples.eigenheim.upholstery import PAD_HEIGHT, PILLOW_HEIGHT, WOOD_HEIGHT
from examples.finish import Finish

WALNUT = ("#654638", Finish(.49))
OILED = ("#795640", Finish(.42))
ESPRESSO = ("#45332b", Finish(.53))
IRON = ("#383733", Finish(.53, .68))
BRONZE = ("#987856", Finish(.41, .81))
WELT = ("#76442e", Finish(.65))
COGNAC = ("#a0603d", Finish(.59))
CLAY = ("#8a5033", Finish(.61))
LINEN = ("#d5c9b8", Finish(.91))
OAT = ("#b1a18c", Finish(.88))
MOSS = ("#666b50", Finish(.88))
STONE = ("#676854", Finish(.32))
REED = ("#b59670", Finish(.67))
SHADE = ("#f2e5cf", Finish(.85))

# Each recipe starts with 16 px solid swatches, followed by full-width texture strips.
# Dimensions include the original padding. The coffee table has a separate veneer print.
LAYOUT = {
    "sessel": ((ESPRESSO, WELT, BRONZE, WALNUT, WALNUT),
               ((144, COGNAC), (144, CLAY), (112, OILED), (176, WALNUT))),
    "tischlampe": ((IRON, BRONZE, BRONZE, LINEN), ((112, STONE), (144, SHADE))),
    "beistelltisch": ((BRONZE, BRONZE, WALNUT, ESPRESSO), ((112, WALNUT), (208, OILED))),
    "korbleuchte": ((ESPRESSO, IRON, SHADE, OILED, REED), ()),
    "couchtisch": ((IRON, BRONZE, BRONZE, WALNUT), ()),
}


def leather(height, width):
    """Break up the old woven checker with small pores and broad variations in the hide."""
    rng = np.random.default_rng(814)
    y, x = np.indices((height, width))
    grain = rng.normal(0, .027, x.shape)
    clouds = .018*np.cos(x*.13 + np.sin(y*.08)) + .012*np.sin(y*.18 + np.sin(x*.31))
    return np.round((1 + grain + clouds)*48)/48


def veneer(height, width):
    """Keep the book-matched grain finer than the planks used on the original salon furniture."""
    y, x = np.indices((height, width))
    line = y + 1.8*np.sin(x*.031 + y*.13) + 1.2*np.sin(x*.06 - y*.17)
    tone = .04*np.sin(line*.59) + .022*np.sin(line*2.7) + .025*np.sin(line*.22)
    return 1 + np.round(tone*64)/64


def linen_sofa(image):
    """Re-dye the existing weave, retaining the normal and roughness maps of the linen sofa."""
    top = 0
    strips = (WOOD_HEIGHT, WOOD_HEIGHT, PAD_HEIGHT, PAD_HEIGHT, PILLOW_HEIGHT, PILLOW_HEIGHT)
    for height, (colour, _) in zip(strips, (OILED, ESPRESSO, OAT, LINEN, MOSS, CLAY), strict=True):
        box = (0, top, image.width, top+height)
        tone = np.asarray(image.crop(box).convert("L"), float)
        rgb = ImageColor.getrgb(colour) + np.rint(tone-tone.mean())[..., None]
        image.paste(Image.fromarray(rgb.clip(0, 255).astype("uint8")), box)
        top += height
    assert top == image.height, "Unexpected linen atlas"
    return image, None


def recolour(name, original):
    image = original.convert("RGB")
    if name == "leinensofa":
        return linen_sofa(image)
    finish = Image.new("RGB", image.size, (255, 255, 0))
    swatches, strips = LAYOUT[name]
    top = 16
    if name == "couchtisch" and image.size == (192, 96):
        swatches, strips, top = (), ((96, OILED),), 0
    for i, (colour, surface) in enumerate(swatches):
        box = (16*i, 0, 16*(i+1), 16)
        image.paste(colour, box)
        finish.paste(surface.packed, box)
    for height, (colour, surface) in strips:
        box = (0, top, image.width, top+height)
        values = np.asarray(image.crop(box).convert("L"), float)
        if name == "couchtisch":
            tone = veneer(*values.shape)
        elif (colour, surface) in (COGNAC, CLAY):
            tone = leather(*values.shape)
        else:
            tone = values / np.median(values[values > 0])
        rgb = np.rint(tone[..., None]*ImageColor.getrgb(colour))
        image.paste(Image.fromarray(rgb.clip(0, 255).astype("uint8")), box)
        finish.paste(surface.packed, box)
        top += height
    assert not strips or top == image.height, "Unexpected source atlas"
    return image, finish

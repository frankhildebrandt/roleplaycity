"""Pigment, venation and satin highlights for the three tulip colours, leaves and stems."""

import numpy as np
from PIL import ImageColor

from formen import TINTS
from oberflaechen import cloud, relief

SIZE = (480, 144)
PETALS = {"rosa": "lachs", "rot": "koralle", "orange": "aprikose"}
CENTRES = {name: 48 + 96*i for i, name in enumerate(PETALS)}


def flower_maps():
    """Let light streaks climb from the yellow throat into the petal, feathering at the edge."""
    rng = np.random.default_rng(763)
    y, x = np.indices(SIZE[::-1], dtype=float)
    u = (x % 96 - 48) / 40
    t = ((136 - y) / 128).clip(0, 1)
    edge = (abs(u)**3).clip(0, 1)
    veins = cloud(rng, (4, 174), SIZE)
    grain = cloud(rng, (9, 362), SIZE)
    detail = 4*veins + 3*grain + 1.4*cloud(rng, (95, 220), SIZE)
    image = np.zeros((*x.shape, 3))
    for i, (base, top) in enumerate(PETALS.items()):
        strip = x // 96 == i
        root = np.array(ImageColor.getrgb(TINTS[base])) * (0.82, 0.6, 0.68)
        tip = np.array(ImageColor.getrgb(TINTS[top]))
        mix = (t + 0.083*veins + 0.14*edge).clip(0, 1)[strip, None]
        image[strip] = root + (tip - root) * mix
    throat = (1 - 4.2*t + 0.13*veins).clip(0, 1)
    flame = (11*(t - 0.93) + 0.23*grain).clip(0, 1)
    image += detail[..., None] + throat[..., None] * (-12, 72, -28) + flame[..., None] * (4, 47, 42)
    rib = np.exp(-(u/0.078)**2)
    blade = x // 96 == 3
    green = (11*t + 20*edge + 40*rib + detail)[blade, None]
    image[blade] = (65, 113, 62) + green * (1.1, 1, 0.58)
    stalk = x >= 384
    image[stalk] = (85, 130, 54) + (detail + 35*t)[stalk, None]
    image[stalk & (y < 41)] = (215, 164, 44)
    image[stalk & (y < 25)] = (117, 69, 34)
    image[stalk & (y < 15)] = (244, 202, 81)
    orm = np.full_like(image, (255, 0, 0), dtype="uint8")
    orm[:, :, 1] = 149 - 27*t + 6*veins + 21*blade
    normal = relief(0.048*veins + 0.025*grain + 0.3*blade*rib)
    return image.clip(0, 255).astype("uint8"), orm, normal

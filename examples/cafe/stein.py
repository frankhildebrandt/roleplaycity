"""A single cut of ivory marble with a rubbed brass binding on the same atlas."""

import numpy as np
from PIL import Image, ImageDraw

from oberflaechen import cloud, relief


def veins(rng):
    """Split seams along the local grain, from broad grey inclusions down to ochre threads."""
    def noise(n):
        return cloud(rng, (n, n), (1024, 1024))

    y, x = np.indices((1024, 1024), dtype=np.float32)
    drift = 32 * noise(6) + 10 * noise(15) + 4 * noise(42) + 1.6 * noise(130) + 0.6 * noise(325)
    split = 45 * noise(5) + 8 * noise(23) + 2 * noise(89)
    mineral = 0.8 * noise(8) + 0.42 * noise(21) + 0.22 * noise(85) + 0.12 * noise(310)
    seams = [x - 0.43*y - 176 + drift, x - 0.78*y - 508 + 0.7*drift + split,
             x + 0.64*y - 731 - 0.64*drift + split, x - 0.19*y + 28 + drift]
    grey, gold = np.zeros_like(x), np.zeros_like(x)
    for i, d in enumerate(seams):
        branch = np.maximum(0, split + (y - 548) * (0.25 if i % 2 else -0.37))
        strength = (0.58 + 0.29 * noise(8) + 0.15 * mineral).clip(0, 1)
        vein = 14 * np.exp(-abs(d) / 31) + 23 * np.exp(-abs(d) / 5)
        vein += 29 * np.exp(-abs(d) / 1.5) + 25 * np.exp(-abs(d - branch) / 1.7)
        grey += vein * strength * (1, 0.74, 0.52, 0.77)[i]
        gold += 39 * np.exp(-abs(d + 4 + split * 0.31) / 1.15) * (1 - strength)
    pores = (noise(670) - 1.86).clip(0, 1)
    tone = 4.3 * mineral + 1.7 * noise(4) - 18 * pores
    colour = (244, 233, 212) + tone[..., None] - grey[..., None] * (1.0, 0.91, 0.73)
    return colour - gold[..., None] * (0.41, 0.83, 1.2), pores, mineral, grey


def polish(rng, pores, mineral, grey):
    """Wiping leaves short arcs in the gloss. Only pores and crystal grain disturb the surface."""
    wipe = Image.new("L", (512, 512), 0)
    draw = ImageDraw.Draw(wipe)
    for x, y, start in ((172, 238, 37), (312, 194, 104), (228, 249, -57)):
        for _ in range(55):
            r = rng.integers(108, 157)
            a = start + rng.integers(-21, 21)
            draw.arc((x-r, y-r, x+r, y+r), a, a + rng.integers(9, 43), int(rng.integers(2, 15)))
    grad = cloud(rng, (5, 6), (512, 512))
    pits = pores.reshape(512, 2, 512, 2).max(axis=(1, 3))
    rough = 76 + 4*grad + (4*mineral + 0.23*grey)[::2, ::2] + 52*pits + np.asarray(wipe)
    height = 0.021 * mineral[::2, ::2] - 0.155 * pits
    return rough, height


def brass(rng):
    """Run the brush marks around the binding and break them at the worn handholds."""
    size = (1024, 64)
    y, x = np.indices(size[::-1])
    grain = cloud(rng, (48, 21), size, wrap=True)
    patina = cloud(rng, (7, 37), size, wrap=True)
    end = np.minimum(abs(x - 992), x + 32)
    rub = np.exp(-((x - 487) / 60)**2) + np.exp(-(end / 37)**2)
    cuts = (cloud(rng, (26, 890), size, wrap=True) - 1.6).clip(0, 1) * rub
    line = np.exp(-((y - 16) / 1.8)**2) + np.exp(-((y - 49) / 1.6)**2)
    tone = 4*grain + 5*patina + 19*rub - 36*line - 69*cuts
    colour = (205, 156, 88) + tone[..., None] * (1.0, 0.95, 0.73)
    rough = 87 + 9*patina - 29*rub + 35*line + 119*cuts
    return colour, rough, 0.025*grain - 0.14*line - 0.33*cuts


def slab():
    """Reserve the bottom two strips for the metalwork and the backing below the stone."""
    rng = np.random.default_rng(4113)
    colour, pores, mineral, grey = veins(rng)
    rough, height = polish(rng, pores, mineral, grey)
    rim, brushed, grain = brass(rng)
    image = np.empty((1152, 1024, 3), dtype="uint8")
    orm = np.full((576, 512, 3), (255, 116, 22), dtype="uint8")
    normal = np.full_like(orm, (128, 128, 255))
    image[:1024] = colour.clip(0, 255)
    orm[:512, :, 1], orm[:512, :, 2] = rough, 0
    normal[:512] = relief(height)
    image[1024:1088] = rim.clip(0, 255)
    orm[512:544, :, 1], orm[512:544, :, 2] = brushed[::2, ::2].clip(0, 255), 213
    normal[512:544] = relief(grain[::2, ::2])
    image[1088:1120] = (94, 51, 35)
    orm[544:560] = (255, 135, 0)
    image[1120:] = (34, 47, 48)
    return image, orm, normal

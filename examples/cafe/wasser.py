"""A pressed tumbler and a separate, damp coaster for the opaque object shader."""

from math import tau
from random import Random

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

import schrift
from spuren import tide


def crystal():
    """Paint twelve bands of reflected light. Reserve the lower tile for the water."""
    y, x = np.indices((160, 240))
    a = tau * x / 240
    facets = np.cos(12 * a + y * 0.003)
    glow = 0.91 + 0.08 * np.sin(3 * a) + 0.07 * facets + 0.13 * np.maximum(0, facets)**8
    glow += 0.07 * np.cos(2 * a - y * 0.014)
    bands = np.interp(y, (0, 7, 10, 15, 21, 100, 105, 107, 111, 124, 129, 133, 138, 146),
                      (1.3, 1.28, 0.7, 0.89, 1.01, 0.96, 0.7, 1.18, 0.84, 0.95, 0.65, 1.19, 0.77, 0.49))
    glass = (glow * bands)[..., None] * (181, 220, 216)
    image = Image.new("RGB", (240, 256), "#7AAEAF")
    image.paste(Image.fromarray(glass.clip(0, 255).astype("uint8")))
    d = ImageDraw.Draw(image)
    for x, end, w in ((9, 55, 3), (35, 101, 6), (64, 77, 2), (102, 91, 4), (133, 43, 2),
                      (175, 118, 7), (185, 87, 2), (213, 71, 3)):
        d.polygon([(x, 14), (x + w, 16), (x + w - 1, end - 8), (x + 1, end)], "#EFFCF2")
    for x, y, r in ((42, 87, 3), (49, 80, 2), (115, 97, 3), (120, 71, 2), (168, 93, 2), (204, 76, 3)):
        d.ellipse((x - r, y - r, x + r, y + r + 1), "#8EBABB")
        d.arc((x - r, y - r, x + r, y + r), 10, 145, "#F9FFF0", width=2)
    d.ellipse((76, 164, 164, 252), "#53868A")
    d.ellipse((79, 167, 161, 249), "#86BEBC")
    d.ellipse((83, 169, 155, 238), "#A4D3CD")
    d.arc((80, 168, 160, 248), -20, 114, "#F4FFF1", 3)
    d.arc((90, 177, 152, 238), 205, 264, "#E4FBEA", 2)
    return image


def linde_wasserglas(k):
    k.texture("schliff", crystal(), roughness=0.16)
    for group, sides in (("fine", 24), ("middle", 12), ("distant", 7)):
        profile = [(0.032, 0), (0.036, 0.012), (0.043, 0.115), (0.039, 0.115), (0.033, 0.031)]
        if group == "fine":
            profile = [(0.032, 0), (0.036, 0.004), (0.036, 0.012), (0.035, 0.018),
                       (0.043, 0.103), (0.043, 0.113), (0.042, 0.115), (0.039, 0.115),
                       (0.038, 0.113), (0.034, 0.034), (0.033, 0.031)]
        part = gw.draw(gw.revolve(profile, sides=sides, crease_deg=12))
        z = part.positions[:, 2]
        uv = np.column_stack((part.uv0[:, 0], (145 - 1200 * z) / 256))
        water = (part.normals[:, 2] > 0.95) & (z < 0.04)
        uv[water] = (part.positions[water, :2] * (1300, -1300) + (120, 208)) / (240, 256)
        shape = gw.mesh(part.positions, part.indices, normals=part.normals, uv0=uv)
        k.put("schliff", shape, (0, 0, 0), group)


def wet_card():
    """A second footprint just beside the current one, with a few absorbed droplets."""
    image = Image.new("RGB", (192, 192), "#F5E8C9")
    d = ImageDraw.Draw(image)
    finish = Image.new("RGB", image.size, (255, 255, 0))
    orm = ImageDraw.Draw(finish)
    for inset, colour, width in ((4, schrift.PINE, 12), (11, schrift.GOLD, 2), (20, schrift.PINE, 2)):
        d.ellipse((inset, inset, 192 - inset, 192 - inset), outline=colour, width=width)
    schrift.leaf(d, 147, 132, 13, schrift.PINE, schrift.IVORY)
    d.ellipse((37, 68, 125, 156), "#D7CEA9")
    d.ellipse((43, 73, 123, 151), "#E8DCB8")
    orm.ellipse((37, 68, 125, 156), (248, 128, 0))
    orm.ellipse((43, 73, 123, 151), (255, 172, 0))
    tide(d, 81, 112, 46, "#A19C7D", start=20, stop=283, width=4)
    tide(d, 81, 112, 43, "#C6B791", start=85, stop=224)
    for x, y, radius in ((49, 151, 5), (41, 143, 2), (74, 164, 3), (30, 101, 4)):
        spot = (x - radius, y - radius, x + radius, y + radius)
        d.ellipse(spot, "#D1C49E", outline="#AEA47F")
        orm.ellipse(spot, (248, 92, 0))
    rng = Random(21)
    paper = ImageDraw.Draw(image, "RGBA")
    for _ in range(800):
        x, y = rng.randrange(192), rng.randrange(192)
        paper.line((x, y, x + rng.randrange(-2, 3), y + 1), rng.choice(((151, 110, 75, 38), (255, 252, 221, 80))))
    return image, finish


def linde_untersetzer(k):
    image, finish = wet_card()
    k.texture("pappe", image, finish=finish)
    for group, sides in (("fine", 28), ("middle", 14), ("distant", 8)):
        profile = [(0.066, 0), (0.068, 0.001), (0.068, 0.003), (0.066, 0.004)]
        if group != "fine":
            profile = [(0.068, 0), (0.068, 0.004)]
        part = gw.draw(gw.revolve(profile, sides=sides, crease_deg=35))
        uv = part.positions[:, :2] * (7.2, -7.2) + 0.5
        uv[part.normals[:, 2] < -0.9] = (0.5, 0.2)
        shape = gw.mesh(part.positions, part.indices, normals=part.normals, uv0=uv)
        k.put("pappe", shape, (0, 0, 0), group)

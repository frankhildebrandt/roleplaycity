"""Tileable base colours for the indoor and outdoor finishes."""

from math import cos, sin, tau
from random import Random

import numpy as np
from PIL import Image, ImageDraw

from colour import CREAM, DENIM, INK, NAVY, SURF, MINT, OAK, RUST, SAND, SEA


def oak(planks=False):
    """Tangential cut oak. The staggered board joints belong only on the floor."""
    n = 512 if planks else 192
    v, u = np.indices((n, n)) / n
    yarn = v * 31 + 0.41 * np.sin(tau * (u + v * 3)) + 0.12 * np.cos(tau * (u * 4 - v * 5))
    grain = 1 + 0.044 * np.cos(yarn * tau) - 0.081 * (np.sin(yarn * tau * 2) * 0.5 + 0.5) ** 6
    grain += 0.045 * np.cos(tau * (v * 5 + 0.067 * np.sin(u * tau)))
    base = (191, 122, 74) if planks else (224, 159, 94)
    if planks:
        grain *= np.take([1, 1.08, 0.93, 1.02, 0.97, 0.92, 1.06, 0.96], (v * 8).astype(int))
    image = Image.fromarray((grain[:, :, None] * base).astype("uint8"))
    if planks:
        draw = ImageDraw.Draw(image)
        for i in range(8):
            x, y = (i * 197 + 31) % n, i * 64
            draw.line((0, y, n, y), fill="#814E33", width=2)
            draw.line((0, y + 2, n, y + 2), fill="#DF9B61")
            draw.line((x, y, x, y + 64), fill="#875338", width=2)
            for dx in (-6, 6):
                for dy in (10, 54):
                    draw.ellipse((x + dx, y + dy, x + dx + 2, y + dy + 2), "#814E33")
    return image


def floorboards():
    return oak(True)


def masonry(w, h, mortar, colours):
    image = Image.new("RGB", (512, 512), mortar)
    draw = ImageDraw.Draw(image)
    rng = Random(31)
    for row in range(512 // h):
        for i in range(-1, 512 // w):
            x, y = w * i + (row % 2) * w // 2, row * h
            draw.rounded_rectangle((x + 2, y + 2, x + w - 2, y + h - 2), 3, rng.choice(colours))
            draw.line((x + 5, y + 4, x + w - 6, y + 4), fill=colours[0], width=2)
    return image


def brick():
    return masonry(128, 32, "#D79971", ["#CE7049", RUST, "#B95136", "#AE513E", "#BB5944"])


def backsplash():
    return masonry(128, 64, "#ECDFCB", ["#C4E1D2", "#98C5B7", MINT, "#ACD5C9", "#94BFB1"])


def galley_floor():
    image = Image.new("RGB", (256, 256), "#617779")
    draw = ImageDraw.Draw(image)
    for x in range(0, 256, 64):
        for y in range(0, 256, 64):
            base = SURF if (x + y) % 128 else "#B3C9C0"
            draw.rectangle((x + 1, y + 1, x + 63, y + 63), base)
    return image


def compass():
    image = Image.new("RGB", (256, 256), CREAM)
    draw = ImageDraw.Draw(image)
    for x, y in ((0, 0), (256, 0), (0, 256), (256, 256), (128, 128)):
        for i in range(8):
            a = tau * i / 8
            left = (x + 42 * cos(a - 0.39), y + 42 * sin(a - 0.39))
            tip = (x + 99 * cos(a), y + 99 * sin(a))
            right = (x + 42 * cos(a + 0.39), y + 42 * sin(a + 0.39))
            draw.polygon([(x, y), left, tip], INK if i % 2 else SEA)
            draw.polygon([(x, y), right, tip], DENIM if i % 2 else MINT)
        draw.ellipse((x - 16, y - 16, x + 16, y + 16), fill=SAND, outline=CREAM, width=4)
    for x, y in ((128, 0), (128, 256), (0, 128), (256, 128)):
        draw.polygon([(x, y - 23), (x + 23, y), (x, y + 23), (x - 23, y)], RUST)
    draw.rectangle((0, 0, 255, 255), outline="#BEAC92", width=2)
    return image


def cane():
    image = Image.new("RGB", (128, 128), "#513126")
    d = ImageDraw.Draw(image)
    for i in range(-128, 256, 32):
        d.line((i, 0, i - 128, 128), OAK, width=6)
        d.line((i, 0, i + 128, 128), OAK, width=6)
    for i in range(16, 128, 32):
        for offset in (-4, 4):
            d.line((0, i + offset, 128, i + offset), SAND, width=5)
            d.line((i + offset, 0, i + offset, 128), "#E6AB68", width=5)
    return image


def standing_seams():
    image = Image.new("RGB", (128, 128), NAVY)
    d = ImageDraw.Draw(image)
    for i in range(0, 128, 32):
        d.rectangle((i, 0, i + 3, 127), fill=INK)
        d.line((i + 4, 0, i + 4, 127), fill=DENIM, width=2)
    return image


def upholstery(base, thread, seam):
    """Two offset rows of stitching around a fine twill weave."""
    image = Image.new("RGB", (192, 192), base)
    d = ImageDraw.Draw(image)
    for i in range(-192, 192, 4):
        d.line((i, 0, i + 192, 192), thread)
    for offset in (5, 9):
        d.rounded_rectangle((offset, offset, 191 - offset, 191 - offset), 30, outline=seam)
    return image


def paprika():
    return upholstery("#CF492F", "#DA543A", "#F09664")


def teal():
    return upholstery(SEA, "#217E7E", MINT)

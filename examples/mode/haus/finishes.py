"""Coordinated joinery, exterior cladding and floors for the four shops."""

from dataclasses import dataclass
from math import tau
from random import Random

import numpy as np
from PIL import Image, ImageDraw
from examples.glow import lamp

MILK, BRASS, BRONZE = "#fff2d6", "#e9c78b", "#a07249"
LIGHT = lamp("#fffbe1")
IRON, INK, SLATE, GLASS = "#303e47", "#20343f", "#445665", "#7d9fa8"
OAK, PINE, RUST, WALNUT = "#d69553", "#efb974", "#975936", "#563b33"


@dataclass(frozen=True)
class Design:
    name: str
    dark: str
    body: str
    trim: str
    accent: str
    plaster: str


FUND = Design("fundstueck", "#284450", "#91c6c2", "#fc876d", "#ffcb54", "#eeeada")
WIND = Design("wind", "#103f44", "#156569", OAK, "#edac31", "#f0e2c6")
SEIDE = Design("seide", "#34534b", "#8ba994", "#ebd9b8", "#d5a255", "#fcf2dc")
HAVN = Design("havn", "#2c2829", "#604038", "#b08965", "#f2d5a3", "#e4d7bf")
DESIGNS = FUND, WIND, SEIDE, HAVN


def timber(base, joint=False):
    """Seamless grain with staggered butt joints on horizontal floorboards."""
    y, x = np.indices((256, 256)) / 256
    wave = y * 31 + np.sin(tau * (x + 2 * y)) * 0.44 + np.sin(tau * (4 * x + 7 * y)) * 0.1
    tone = 1.0 + 0.055 * np.sin(tau * wave) - 0.087 * (0.5 + 0.5 * np.sin(2 * tau * wave)) ** 5
    tone *= np.take([1, 0.91, 1.04, 0.98, 1.07, 0.93, 1, 1.08], (y * 8).astype(int))
    img = Image.fromarray((tone[..., None] * base).astype("uint8"))
    draw = ImageDraw.Draw(img)
    dark, bright = (tuple(int(c * s) for c in base) for s in (0.63, 1.15))
    for row in range(8):
        x, y = (row * 101 + 36) % 256, row * 32
        draw.line((0, y, 255, y), dark)
        draw.line((0, y + 1, 255, y + 1), bright)
        if joint:
            draw.line((x, y, x, y + 31), dark)
    return img


def oak():
    return timber((201, 145, 90), True)


def walnut():
    return timber((108, 72, 54)).transpose(Image.Transpose.ROTATE_90)


def siding():
    return timber((184, 122, 74)).transpose(Image.Transpose.ROTATE_90)


def metal():
    """Folded pastel sheet with a crimp and two rows of countersunk screws."""
    img = Image.new("RGB", (256, 256), FUND.body)
    draw = ImageDraw.Draw(img)
    for x in range(0, 256, 32):
        for start, width, colour in ((0, 4, "#77a9aa"), (4, 2, "#578f94"), (6, 9, "#a9d8d1"),
                                      (15, 2, "#c9e6d9"), (17, 3, "#9cd1c8")):
            draw.rectangle((x + start, 0, x + start + width - 1, 255), fill=colour)
        for y in (28, 228):
            draw.ellipse((x + 23, y, x + 26, y + 3), "#61898d")
            draw.point((x + 24, y + 1), MILK)
    return img


def stone(colours, grout, rows=4, bond=False, chips=0, inlay=False):
    rng = Random(87)
    img = Image.new("RGB", (384, 384), grout)
    draw = ImageDraw.Draw(img)
    step = 384 // rows
    for y in range(0, 384, step):
        shift = step * (y // step % 2) if bond else 0
        for x in range(-shift, 384, step * (2 if bond else 1)):
            end = x + step * (2 if bond else 1) - 1
            draw.rectangle((x + 1, y + 1, end, y + step - 1), rng.choice(colours))
            draw.line((x + 1, y + step - 1, x + 1, y + 1, end, y + 1), colours[0])
    for _ in range(chips):
        x, y = rng.randrange(384), rng.randrange(384)
        draw.line((x, y, x + rng.randrange(1, 4), y + 1), rng.choice(colours + (grout,)))
    if inlay:
        for x in range(0, 385, step):
            for y in range(0, 385, step):
                draw.polygon(((x, y - 9), (x + 9, y), (x, y + 9), (x - 9, y)), SEIDE.dark)
                draw.polygon(((x, y - 5), (x + 5, y), (x, y + 5), (x - 5, y)), BRASS)
    return img


def terrazzo():
    return stone(("#d2d3ca", "#c5c6bf", "#cccdc5", "#c6c8c0"), "#949c9a", 3, chips=4900)


def limestone():
    return stone(("#fff1da", "#eadcc3", "#eadfc8", "#efe4d2"), "#caba9e", 6, True, 1600)


def mosaic():
    return stone(("#f3edda", "#e7ddca", "#f0e3ce"), "#cbbb99", chips=830, inlay=True)


def travertine():
    return stone(("#b9afa1", "#aaa293", "#b2a898", "#b7afa0"), "#8e8578", 3, chips=2700)


def porcelain():
    return stone(("#fff9eb", "#e1e9e3", "#dbded5", "#e9e7dd"), "#a6afac", 8, True)


FLOORS = {FUND: terrazzo, WIND: oak, SEIDE: mosaic, HAVN: travertine}
CLADDING = {FUND: metal, WIND: siding, SEIDE: limestone, HAVN: walnut}

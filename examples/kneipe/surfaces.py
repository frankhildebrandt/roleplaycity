"""Opaque albedo tiles for the game shader. Keep the atlas local to each asset."""

from math import sqrt
from random import Random

import numpy as np
from PIL import Image, ImageColor, ImageDraw

from artwork import PRINTS
from patina import enamel, glass, receipt
from stationery import PAPERS

COLORS = {
    "ink": "#142631", "night": "#193749", "blue": "#22516A", "teal": "#167276",
    "glass": "#7DABB3", "milk": "#FFF4D5", "pearl": "#D5E4E0", "ice": "#A0D9DA",
    "ivory": "#F8DFAC", "honey": "#F6B654", "gold": "#D89342", "brass": "#AF6733",
    "copper": "#C45E36", "red": "#BC3C2D", "coral": "#F2714B", "wine": "#732836",
    "shadow": "#2A171D", "walnut": "#57302A", "cedar": "#A45937", "brown": "#5D2519",
    "iron": "#283641", "steel": "#65777C", "amber": "#E68118", "ale": "#AA4717",
    "bottle": "#164B40", "green": "#23785A", "light": "#FFF0A3",
    "olive": "#77904D", "reed": "#B5B553", "sage": "#4D7963", "rust": "#873E2D",
}


def grain(base, vertical=False):
    """Sawn timber with flame figure and a few thin dark growth rings."""
    y, x = np.indices((96, 256)) / np.array([96, 256])[:, None, None]
    bend = np.sin(x * 6 + y * 4) + .4 * np.sin(x * 17 - y * 6)
    w = y * 83 + bend * 1.8 + 4 * np.exp(-((x - .62)**2 * 46 + (y - .32)**2 * 22))
    gain = 1 + .057 * np.sin(w * .51) + .038 * np.sin(2.4 * w) - .16 * (.5 + .5 * np.cos(w))**5
    image = Image.fromarray((gain[..., None] * ImageColor.getrgb(base)).astype(np.uint8))
    return image.transpose(Image.Transpose.ROTATE_90) if vertical else image


def floor():
    out = Image.new("RGB", (1024, 1024), "#492F2B")
    d = ImageDraw.Draw(out)
    rng = Random(134)
    boards = [grain(c) for c in ("#A56240", "#AC6944", "#B8754C", "#BD7D51", "#9E5E41")]
    for j in range(40):
        y = int(j * 25.6)
        for i in range(-1, 5):
            x = i * 230 + (j * 83) % 230
            out.paste(rng.choice(boards).resize((229, int((j + 1) * 25.6) - y - 1)), (x, y))
            d.line((x, y, x + 228, y), fill="#D5935F")
            for end in (x + 4, x + 225):
                for v in (6, 18):
                    d.ellipse((end, y + v, end + 1, y + v + 1), fill="#583734")
    return out


def masonry(roof=False):
    rng = Random(22)
    image = Image.new("RGB", (512, 512), "#5C3131" if roof else "#D29A72")
    d = ImageDraw.Draw(image)
    for j in range(16):
        for i in range(-1, 9):
            x, y = 64 * i + 32 * (j % 2), 32 * j
            if roof:
                c = rng.choice(("#A54634", "#B9563B", "#BC543B", "#A84131"))
                d.rounded_rectangle((x + 1, y - 7, x + 63, y + 29), 8, fill=c)
                d.line((x + 4, y + 12, x + 60, y + 12), fill="#D87450", width=2)
                d.line((x + 4, y + 15, x + 60, y + 15), fill="#873F33", width=2)
            else:
                c = rng.choice(("#A14B3B", "#BC5941", "#AB4C36", "#C06646", "#933F35"))
                d.rounded_rectangle((x + 1, y + 1, x + 62, y + 30), 3, fill=c)
                d.line((x + 4, y + 28, x + 59, y + 28), fill="#863F33", width=2)
    return image


def hide(round_seat=False):
    """Dyed leather with an inset running stitch on round cushions."""
    y, x = np.indices((128, 128)) - 63.5
    grain = np.sin(x * 2.4 + np.cos(y * 3)) * np.sin(y * 2.6 + np.cos(x * 4))
    gain = 1 + .044 * grain
    if round_seat:
        r = np.hypot(x, y)
        gain -= .19 * np.exp(-((r - 57) / 2)**2)
        gain += .42 * ((abs(r - 57) < .75) & (np.sin(60 * np.arctan2(y, x)) > -.3))
    return Image.fromarray((gain[..., None] * (181, 57, 42)).clip(0, 255).astype("uint8"))


def celadon():
    image = Image.new("RGB", (4, 64), "#16696A")
    d = ImageDraw.Draw(image)
    for y in range(64):
        v = round(15 * np.sin(y * .27) + 10 * np.cos(y * .09))
        d.line((0, y, 3, y), (32 + v, 110 + v, 111 + v))
    return image


def staves():
    image = Image.new("RGB", (384, 128), "#3C2524")
    board = grain("#985138", True).resize((15, 128))
    for i in range(24):
        image.paste(board.transpose(Image.Transpose.FLIP_TOP_BOTTOM) if i % 2 else board, (16 * i, 0))
    return image


TILES = {
    "enamel": enamel, "receipt": receipt, "brine": glass, "inside": lambda: glass(inside=True),
    "leather": hide, "stitched": lambda: hide(True), "staves": staves, "celadon": celadon,
    **PRINTS, **PAPERS, "planks": floor, "brick": masonry, "tiles": lambda: masonry(True),
    "oak": lambda: grain("#D4894E"), "beam": lambda: grain("#824431"),
    "upright": lambda: grain("#9B5034", True), "paint": lambda: grain("#206265", True),
}


class Atlas:
    """Pack only finishes used by this model. Padded swatches protect seams under mipmapping."""

    def __init__(self, models):
        keys = sorted({key for m in models for key, _ in m.paint if key != "clear"})
        tiles = {key: TILES[key]() if key in TILES else Image.new("RGB", (16, 16), COLORS[key])
                 for key in keys}
        area = sum((t.width + 8) * (t.height + 8) for t in tiles.values())
        width = max(sqrt(area) * 1.3, max(t.width + 8 for t in tiles.values()))
        x = y = row = 0
        self.rects = {}
        for key in sorted(keys, key=lambda k: -tiles[k].height):
            w, h = tiles[key].size
            if x + w + 8 > width:
                x, y, row = 0, y + row, 0
            self.rects[key] = x + 4, y + 4, w, h
            x += w + 8
            row = max(row, h + 8)
        width = max(x + w + 4 for x, y, w, h in self.rects.values())
        self.image = Image.new("RGB", (width, y + row), COLORS["night"])
        for key, (x, y, w, h) in self.rects.items():
            padded = np.pad(np.asarray(tiles[key]), ((4, 4), (4, 4), (0, 0)), "edge")
            self.image.paste(Image.fromarray(padded), (x - 4, y - 4))

    def uv(self, name, u, v):
        if name == "clear":
            return 0, 0
        x, y, w, h = self.rects[name]
        if name in COLORS:
            u = v = .5
        return (x + .5 + u * (w - 1)) / self.image.width, 1 - (y + .5 + v * (h - 1)) / self.image.height

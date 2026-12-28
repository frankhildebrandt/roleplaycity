"""One atlas for all frame colours, fittings and curved lenses."""

import numpy as np
from PIL import Image

# Top, bottom, lower opacity and a narrow band of light on the mirrored finishes.
TINTS = (
    ("122e2b", "608775", 183, None), ("162439", "597891", 194, None),
    ("432219", "b66534", 165, None), ("28263c", "a7ccd5", 188, "bfdedc"),
    ("2c1e19", "77553a", 195, None), ("181621", "4f4353", 195, None),
    ("472029", "ea9a52", 162, None), ("352947", "9c6389", 165, None),
    ("203666", "18e4e0", 221, "48d4ef"), ("381949", "ff9940", 222, "ff506a"),
    ("13313c", "44928c", 185, "85ede0"), ("230e44", "7794ff", 221, "ac60f5"),
    ("280e2c", "d04f79", 175, None), ("290e23", "79324a", 185, None),
    ("211727", "956985", 168, None), ("560d35", "fe5976", 160, "f87394"),
)

# The clear lens occupies the shader's reading-glass quadrant. All trim stays to its left.
FINISHES = {
    "polish": "ffffff", "shell": "ffffff", "rubber": "ebebeb", "gold": "ffcb7c",
    "steel": "ccdeed", "copper": "f59c69", "enamel": "35e2ce", "rose": "ff8da5",
    "pad": "b9abb1", "edge": "a8c9d4", "grip": "292635", "pearl": "fff1da",
}


def rgb(value):
    return np.array(tuple(bytes.fromhex(value)))


def material(name, across, along):
    """Unroll each section into a padded strip in the lower left of the sheet."""
    row = list(FINISHES).index(name)
    return np.stack((.035 + .43 * along, .5 + (row + .5 + .28 * across) / (2 * len(FINISHES))), axis=-1)


def glass(number, s, t):
    """Each eye samples its own half of a continuous reflected sky."""
    u, v = .08 + .84 * s, .10 + .80 * t
    if number < 18:
        return np.stack((.5 + .5 * u, .5 + .5 * v), axis=-1)
    row, col = divmod(number - 18, 4)
    return np.stack(((col + u) / 4, (row + v) / 8), axis=-1)


def opposite(uv):
    """Reflect the sky within its lens tile, keeping the inlays on their own strips."""
    other = uv.copy()
    sun = uv[:, 1] < .5
    clear = ~sun & (uv[:, 0] > .5)
    other[sun, 0] = .25 + .5 * np.floor(4 * uv[sun, 0]) - uv[sun, 0]
    other[clear, 0] = 1.5 - uv[clear, 0]
    return other


def pane(size, top, bottom, opacity, mirror=None):
    """Keep the brightest gradient and the softbox glints away from the pupils."""
    y, x = np.mgrid[0:size[0], 0:size[1]] / np.array(size)[:, None, None]
    h = y - .12 * (2 * x - 1) ** 2
    t = np.clip((h - .14) / .86, 0, 1)[..., None]
    color = rgb(top) * (1 - t) + rgb(bottom) * t
    if mirror:
        band = .82 * np.exp(-((h - .51 + .14 * x) / .18) ** 2)
        color += (rgb(mirror) - color) * band[..., None]
    arc = np.exp(-((h - .20 + x * .1) / .027) ** 2)
    softbox = np.exp(-((x + .23 * y - .39) / .046) ** 2) * np.clip(1.7 - 3.8 * y, 0, 1)
    color += (250 - color) * (.13 * arc + .29 * softbox)[..., None]
    alpha = 242 * (1 - t) + opacity * t
    return np.concatenate((color, alpha), axis=-1).astype("u1")


def finish(name, base, size):
    """Vary the moulded acetate with translucent flakes. Leave the metal edges bright."""
    y, x = np.mgrid[0:size[0], 0:size[1]] / np.array(size)[:, None, None]
    shine = np.exp(-((y - .64) / .14) ** 2)
    value = .83 + .17 * shine
    if name == "shell":
        grain = np.sin(52*x + 1.7*np.sin(59*x + 8*y)) + .7*np.cos(111*x - 12*y)
        flakes = np.sin(166*x + 17*y) + np.cos(245*x - 19*y)
        value *= .56 + .44*np.clip(.61 + grain*.54 + flakes*.21, 0, 1)
    if name == "rubber":
        value = .86 + .07 * np.cos(x * 176)
    alpha = {"pad": 94, "edge": 111}.get(name, 255)
    return np.dstack((value[..., None] * rgb(base), np.full(size, alpha))).astype("u1")


def bake(path):
    atlas = np.zeros((768, 768, 4), dtype="u1")
    for i, recipe in enumerate(TINTS):
        row, col = divmod(i, 4)
        atlas[96*row:96*row+96, 192*col:192*col+192] = pane((96, 192), *recipe)
    for i, (name, base) in enumerate(FINISHES.items()):
        atlas[384+32*i:416+32*i, :384] = finish(name, base, (32, 384))
    atlas[384:, 384:] = pane((384, 384), "a3cad7", "c4dedf", 145)
    Image.fromarray(atlas).save(path, optimize=True)

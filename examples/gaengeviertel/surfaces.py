"""Tileable clinker, limewash, pantiles and cobbles. All recipes are local and seeded."""

from functools import lru_cache

import numpy as np
from PIL import Image
from examples.glow import lamp

IRON, TAR, ZINC, STEEL = "#263739", "#202626", "#77928C", "#495F62"
OAK, BEAM, DECK, HEMP = "#795038", "#49342B", "#AB7645", "#D5B175"
CREAM, LIME, SAND, SOAP = "#EFE1BF", "#E1D2B9", "#C6B597", "#C3CEC2"
OXIDE, WINE, COPPER, BRASS = "#A45235", "#733734", "#BC6537", "#E1A553"
PETROL, MOSS, SEA, BLUE = "#194845", "#466355", "#347873", "#304F69"
SMOKE, GLASS, LENS = "#34454D", "#628087", "#FFE6A5"
GLOW = lamp(LENS)


def tile(data):
    """Keep cost bounded when a facade texture is embedded in several independent models."""
    pixels = np.clip(data, 0, 255).astype("uint8")
    return Image.fromarray(pixels).quantize(64, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)


def grain(rng, shape, step):
    """Sample a wrapped low-frequency field, keeping the outer texels continuous."""
    y, x = np.indices(shape) / step
    i, j = y.astype(int), x.astype(int)
    a, b = y-i, x-j
    height, width = shape
    field = rng.normal(size=(height//step, width//step))
    padded = np.pad(field, ((0, 1), (0, 1)), mode="wrap")
    lo = padded[i, j]*(1-b) + padded[i, j+1]*b
    hi = padded[i+1, j]*(1-b) + padded[i+1, j+1]*b
    return lo*(1-a) + hi*a


@lru_cache
def clinker():
    rng = np.random.default_rng(108)
    y, x = np.indices((384, 512))
    fleck = grain(rng, x.shape, 4)
    row = y//12
    offset = (row % 2)*16 + (row//4 % 2)*6
    course = (x+offset) % 512
    red = rng.normal(0, 16, (32, 16))[row, course//32]
    base = [147, 75, 53] + red[..., None]*[1, .74, .6]
    sand = grain(rng, x.shape, 32)
    salt = np.maximum(0, sand + .4*fleck - .93)
    base += salt[..., None]*[41, 54, 46]
    base[(y % 12 == 0) | (course % 32 == 0)] = [176, 152, 126]
    bevel = ((y % 12 == 1) | (course % 32 == 1)).astype(float)*-14
    bevel[y % 12 == 11] += 9
    shade = (bevel + fleck*7 + sand*9 + rng.normal(0, 5, x.shape))
    return tile(base + shade[..., None])


@lru_cache
def quay():
    """Weather the brickwork by capillary rise and by narrow, salt-laden rain streaks."""
    rng = np.random.default_rng(954)
    y, x = np.indices((384, 512))
    wall = np.array(clinker().convert("RGB"), dtype=float)
    scratch = grain(rng, x.shape, 4)
    patch = grain(rng, x.shape, 32)
    streak = grain(rng, (48, 512), 8)
    stain = np.clip(np.repeat(streak, 8, axis=0)*.62+.23*patch+.15, 0, 1)
    damp = (.5+.5*np.cos((y+27)*np.pi/192))**4
    wall -= stain[..., None]*[51, 35, 18]
    wall -= damp[..., None]*[34, 20, 12]
    lime = np.maximum(0, .66*scratch+.94*patch-.86)
    wall += np.minimum(1, lime[..., None])*[34, 50, 37]
    scale = np.clip(.4*scratch+.5*patch+damp-1.11, 0, 1)
    wall += scale[..., None]*[31, 72, 36]
    return tile(wall)


@lru_cache
def driftwood():
    """Old boards planed by the wind, with a little green paint left in the grain."""
    rng = np.random.default_rng(53)
    planks = np.asarray(boards().convert("RGB"), dtype=float)
    size = planks.shape[:2]
    wash = grain(rng, size, 32)
    chips = grain(rng, size, 4)
    peeled = np.clip(wash+.58*chips-.15, 0, 1)
    faded = planks*.78+[-35, 12, 32]
    return tile(faded+peeled[..., None]*[67, 33, 17])


@lru_cache
def limewash():
    rng = np.random.default_rng(47)
    size = (256, 256)
    shade = grain(rng, size, 32)*6 + grain(rng, size, 8)*3 + rng.normal(0, 3, size)
    return tile([218, 204, 169] + shade[..., None])


@lru_cache
def boards():
    rng = np.random.default_rng(133)
    y, x = np.indices((192, 384))
    plank = y//24
    u = (x + (plank % 4)*96) % 384
    knot = 4*np.sin(y*.32 + np.pi*x/96)*np.sin(x*np.pi/192)**6
    fibre = np.sin((y+knot)*2.1 + np.sin(x*np.pi/24))
    v = rng.normal(0, 9, 8)[plank] + 5*fibre + grain(rng, x.shape, 8)*4
    v[(y % 24 == 0) | (u == 0)] -= 52
    v[y % 24 == 1] += 13
    return tile([154, 108, 72] + v[..., None]*[1, .83, .67])


@lru_cache
def pantiles():
    rng = np.random.default_rng(264)
    y, x = np.indices((192, 192))
    shade = rng.normal(0, 8, (6, 8))[y//32, x//24] - .8*(y % 32)
    shade += 19*np.sin(x*np.pi/12) - 6*np.cos(x*np.pi/6)
    shade[y % 32 < 2] -= 40
    return tile([160, 81, 57] + shade[..., None]*[1, .8, .68])


@lru_cache
def setts():
    """Split granite in offset rows with chipped corners, dirt and moss in the joints."""
    rng = np.random.default_rng(713)
    y, x = np.indices((384, 480))
    row = y//24
    xx = (x+rng.integers(0, 40, 16)[row]) % 480
    u, v = xx % 40, y % 24
    edge = np.minimum.reduce([u, 39-u, v, 23-v, (20-abs(u-20)+12-abs(v-12)-3)*.65])
    joint = edge+grain(rng, x.shape, 2)*.7
    warm = rng.normal(0, 1, (16, 12))[row, xx//40]
    tone = rng.normal(0, 12, (16, 12))[row, xx//40]
    face = [127, 124, 114] + warm[..., None]*[8, 1, -6] + tone[..., None]
    face += np.where(joint < 2.5, (v < 12)*18-9, 0)[..., None]
    dirt = grain(rng, x.shape, 16)
    face[joint < 1] = [77, 74, 65]
    face[(joint < 2) & (dirt > .76)] = [83, 91, 56]
    return tile(face + (dirt*6 + grain(rng, x.shape, 4)*4 + rng.normal(0, 4, x.shape))[..., None])

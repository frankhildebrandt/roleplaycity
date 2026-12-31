"""Paint chips, bearing grease and turned metal on the Balkenbruch saw."""

from functools import cache
from math import cos, sin, tau

import numpy as np
from PIL import Image, ImageColor, ImageDraw, ImageFilter

from examples.gaengeviertel.surfaces import grain, tile
from examples.woodland.coating import coat

BUTTONS = ("#D59932", "#5AA359", "#C03222")


def lacquer(base, seed):
    """Expose the primer and small patches of steel along knocked edges."""
    rng = np.random.default_rng(seed)
    size = base.shape[:2]
    y, x = np.indices(size)
    edge = np.minimum.reduce((x, y, size[1]-1-x, size[0]-1-y))
    fleck = grain(rng, size, 4)+rng.normal(0, .56, size)
    paint = base + (4*grain(rng, size, 8)+2*fleck)[..., None]
    chip = np.clip(1.3*np.exp(-edge/5)+.57*fleck-.79, 0, 1)
    paint += chip[..., None]*([129, 117, 98]-paint)
    return paint


@cache
def casing(yellow=False):
    """Keep stripes and push-button wear off the short sides of both housings."""
    colour = [215, 149, 38] if yellow else [45, 50, 51]
    paint = lacquer(np.full((64, 96, 3), colour), 51)
    return coat(tile(paint).convert("RGB"), .48, metal=.05, depth=.27)


@cache
def enamel():
    """Shade the base weld and catch a little wood dust on the upright."""
    rng = np.random.default_rng(815)
    y, x = np.indices((384, 80))
    paint = lacquer(np.full((*x.shape, 3), [32, 86, 80]), 34)
    paint += (11*np.exp(-((y-6)/1.4)**2)-18*np.exp(-y/4))[..., None]
    grit = grain(rng, x.shape, 4)+rng.normal(0, .62, x.shape)
    dust = np.clip((.7+.35*grit)*np.exp(-y/9), 0, 1)
    paint += dust[..., None]*([152, 118, 79]-paint)
    return coat(tile(paint).convert("RGB"), .48, metal=.05, depth=.32)


@cache
def support():
    """Settle sawdust against the sole plate and wick bearing oil down from the rail."""
    rng = np.random.default_rng(744)
    y, x = np.indices((128, 32))
    grit = grain(rng, x.shape, 4)+rng.normal(0, .6, x.shape)
    edge = np.exp(-np.minimum(x, 31-x)/1.7)
    oil = np.exp(-((y-118)/15)**2)*np.clip(.7+.24*grit+.4*edge, 0, 1)
    dust = np.exp(-y/10)*np.clip(.65+.37*grit, 0, 1)
    wear = edge*np.clip(13+11*grit, 0, 34)
    iron = [40, 51, 54]+(wear+4*grit)[..., None]-oil[..., None]*[15, 19, 16]
    iron += dust[..., None]*[108, 68, 23]
    return coat(tile(iron).convert("RGB"), .54+.43*dust-.51*oil, metal=.62, depth=.25)


@cache
def mounting_plate(side=0):
    """Rust and compacted dust catch against the weld around each foot."""
    rng = np.random.default_rng(815)
    if side:
        x, y = np.meshgrid(np.linspace(-.239, .239, 64)*side, np.linspace(-.368, .368, 96))
        post = np.maximum(abs(x-.084)-.124, abs(y)-.305)
        leg = np.maximum(abs(x+.139)-.072, abs(y)-.085)
        edge = np.minimum(post, leg)
    else:
        x, y = np.meshgrid(np.linspace(-.1045, .1045, 32), np.linspace(-.124, .124, 40))
        edge = np.maximum(abs(x)-.072, abs(y)-.085)
    grit = grain(rng, x.shape, 4)+rng.normal(0, .56, x.shape)
    weld = 26*np.exp(-(edge/.006)**2)-36*np.exp(-((edge-.012)/.014)**2)
    plate = [86, 97, 98]+(weld+7*grit)[..., None]
    dust = np.clip(.52+.39*grit, 0, 1)*np.exp(-((edge-.02)/.031)**2)
    plate += dust[..., None]*([145, 105, 70]-plate)
    return coat(tile(plate).convert("RGB"), .62, metal=.54, depth=.48)


@cache
def rail_paint():
    """Place the oily wear directly below each 444 mm roller journal."""
    y, x = np.indices((32, 768))
    paint = lacquer(np.full((*x.shape, 3), [33, 87, 81]), 86)
    bearing = (7.4*(x/767-.5)+.222) % .444-.222
    oil = np.exp(-(bearing/.053)**2-((31-y)/9)**2)
    paint -= oil[..., None]*[12, 38, 35]
    paint[y == 4] += 12
    paint[y == 3] -= 18
    return coat(tile(paint).convert("RGB"), .48, metal=.05, depth=.32)


@cache
def warning():
    """Paint the diagonal bands inside the bolted yellow crosshead's rolled edges."""
    z, x = np.indices((112, 416))
    inside = (x > 31) & (x < 384) & (z > 13) & (z < 98)
    stripe = ((x+.38*z) % 35 < 17) & inside
    base = np.where(stripe[..., None], [42, 44, 40], [215, 149, 38])
    return coat(tile(lacquer(base, 77)).convert("RGB"), .46, metal=.04, depth=.21)


@cache
def controls():
    """Bake the button centres under the real caps so the colour layout survives on LOD1."""
    z, x = np.indices((128, 80))
    paint = lacquer(np.full((*x.shape, 3), [45, 50, 51]), 54)
    x, z = .334*(x/79-.5), .534*(.5-z/127)
    radius = np.hypot(x, np.minimum(abs(z), abs(abs(z)-.16)))
    paint -= 22*np.exp(-((radius-.069)/.012)**2)[..., None]
    paint[radius < .061] = [130, 138, 139]
    paint[radius < .052] = [31, 39, 39]
    for i, colour in enumerate(BUTTONS):
        paint[np.hypot(x, z-.16*(i-1)) < .04] = ImageColor.getrgb(colour)
    return coat(tile(paint).convert("RGB"), .54, metal=.12, depth=.34)


@cache
def button(colour):
    """Mould a darker rim around the worn centre of each cap."""
    z, x = np.indices((48, 48))-23.5
    r = np.hypot(x, z)/23.5
    shade = 14*np.exp(-(r/.57)**2)-22*np.exp(-((r-.92)/.07)**2)
    return coat(tile(ImageColor.getrgb(colour)+shade[..., None]).convert("RGB"), .32, depth=.18)


@cache
def roller():
    """Dark collars flank the burnished central track, with circumferential scoring."""
    rng = np.random.default_rng(458)
    y, x = np.indices((160, 96))
    distance = abs(y/159-.5)
    line = rng.normal(0, 6, (160, 1)) + grain(rng, x.shape, 8)*4
    line += 21*np.exp(-(distance/.23)**2)-42*np.exp(-((distance-.46)/.029)**2)
    return coat(tile([136, 146, 147]+line[..., None]).convert("RGB"), .3, metal=.88, depth=.18)


@cache
def blade():
    """Turned circular marks run out to the lighter ground tips of the teeth."""
    rng = np.random.default_rng(239)
    z, y = np.indices((256, 256)) - 127.5
    r = np.hypot(y, z)
    shade = 7*np.cos(1.8*r)+4*np.sin(.43*r)+rng.normal(0, 3, r.shape)
    shade += 11*np.cos(4*np.arctan2(z, y)+.7)+18*(r > 119)
    shade -= 37*np.exp(-((r-26)/7)**2) + 15*np.exp(-((r-110)/2)**2)
    return coat(tile([162, 172, 176]+shade[..., None]).convert("RGB"), .25, metal=.94, depth=.15)


def fresh_cut(edge):
    """Group latewood into broad bands that survive minification on the infeed log."""
    rng = np.random.default_rng(855)
    y, x = np.indices(edge.shape)
    radius = np.hypot((x-89)*.98, y-101)+2.02*grain(rng, x.shape, 24)+.62*grain(rng, x.shape, 8)
    phase = tau*(radius+1.34*np.sin(radius*.126))/11
    late = (.5+.5*np.cos(phase))**(2.7+.66*np.sin(.18*radius))
    late *= np.clip(1+.18*grain(rng, x.shape, 24), .56, 1.34)
    sap = np.clip((edge-60+.9*grain(rng, x.shape, 8))/17, 0, 1)
    shade = 8*grain(rng, x.shape, 6)+rng.normal(0, 6, x.shape)-34*np.exp(-radius/18)
    shade += 13*np.sin(phase)+12*np.sin(.29*radius)-113*late*(1-.54*sap)
    shade -= 14*(.5+.5*np.cos(2*phase-.73))**6
    cut = [255, 218, 149]+shade[..., None]*[1, 1, .86]+sap[..., None]*[6, 26, 34]
    image = tile(cut).convert("RGB")
    draw = ImageDraw.Draw(image)
    for angle, start, width in ((.63, 8, 4), (2.79, 45, 3), (4.38, 34, 3)):
        path = [(89+r*cos(angle)+rng.normal(), 101+r*sin(angle)+rng.normal()) for r in range(start, 102, 6)]
        draw.line(path, "#774221")
        draw.line(path[-7:], "#60321B", 2)
        draw.line(path[-4:], "#482815", width)
        a, b = path[-5]
        draw.line((a, b, a-16*cos(angle+.4), b-16*sin(angle+.4)), "#875432")
    return image


@cache
def chips(rim):
    """Fade into damp fines along each irregular footprint at a constant 128 texels per metre."""
    origin = np.min(rim, axis=0)-.1
    size = 8*np.ceil((np.ptp(rim, axis=0)+.2)*16).astype(int)
    silhouette = Image.new("L", tuple(size))
    outline = [tuple(p) for p in (np.asarray(rim)-origin)*128]
    ImageDraw.Draw(silhouette).polygon(outline, fill=255)
    coverage = np.asarray(silhouette.filter(ImageFilter.GaussianBlur(9)))/255
    rng = np.random.default_rng(351+size.sum())
    centre = np.clip((coverage-.43)/.57+.14*grain(rng, coverage.shape, 8), 0, 1)
    flecks = grain(rng, coverage.shape, 4)*9 + rng.normal(0, 13, coverage.shape)
    image = tile([102, 76, 52]+centre[..., None]*[116, 96, 67]+flecks[..., None]).convert("RGB")
    draw = ImageDraw.Draw(image, "RGBA")
    for i in range(coverage.size//25):
        x, y = rng.integers((0, 0), image.size)
        dx, dy = rng.integers(-8, 9, 2)
        width = 1+i%2
        colour = ("#FFE7ACEA", "#BA7A3CD8", "#FFE0A4BF", "#E6B975DF")[i%4]
        draw.line((x, y+1, x+dx, y+dy+1), "#593514B4", width)
        draw.line((x, y, x+dx, y+dy), colour, width)
    return coat(image, .87, depth=.47), origin, size/128

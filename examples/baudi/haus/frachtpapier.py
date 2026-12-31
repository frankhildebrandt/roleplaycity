"""Kraft paper sacks of dry mortar with sewn ends, creases and grey dust on a used pallet."""

from functools import lru_cache
from math import tau

import numpy as np
from PIL import Image

from etikett import label
from frachtatlas import SIZE, Atlas, Region, noise
from frachtholz import CRACK, blend, crosscut, joint, lengthwise

TOPS = Region(0, 0, 472, 154)
LONG = Region(0, 154, 472, 160)
SHORT = Region(0, 314, 308, 160)
BLOCK = Region(320, 320, 56, 40)
SEAL = Region(320, 372, 40, 24)
BOARD = Region(0, 474, SIZE, 16)
RUNNER = Region(0, 490, SIZE, 12)
BAND = Region(0, 504, SIZE, 8)
ROWS = 4

KRAFT, WORN, DUST = np.array((184, 146, 98)), np.array((214, 187, 146)), np.array((186, 180, 167))
INK = np.array((43, 78, 82))


def ridge(field, width):
    """The zero line of a smooth field turns into one sharp, wandering fold."""
    return np.clip(1 - np.abs(field)/width, 0, 1)


def kraft(rng, shape, soft, dust):
    """Return colour, height and roughness. Folds are bleached where the paper has rubbed."""
    hang = noise(rng, shape, (soft*.7, soft*2.3))
    fold = np.maximum(ridge(hang, .16), .7*ridge(noise(rng, shape, (soft*.5, soft)), .12))
    fold = fold*np.clip(noise(rng, shape, (soft, soft)) + .45, 0, 1)
    crush = ridge(noise(rng, shape, (soft*.3, soft*.45)), .2)*np.clip(hang + .3, 0, 1)
    fibre = noise(rng, shape, (1, 9))
    tone = noise(rng, shape, (soft*2, soft*3))
    colour = blend(KRAFT, WORN, .4*fold + .14*crush)*(1 + .035*tone + .014*fibre + .05*hang)[..., None]
    veil = np.clip(dust*(.6 + .5*noise(rng, shape, (soft, soft*2))), 0, .8)
    return blend(colour, DUST, veil), .55 + .13*hang + .17*fold + .05*crush + .012*fibre, .86 + .08*veil


def tuck(v):
    """Neighbouring layers press the sack flat and keep the light out of the groove."""
    return np.clip(1 - np.minimum(v, 1-v)/.2, 0, 1)**1.4


def flank(atlas, region, rng, artwork=None):
    """The long side bulges between its layers. Small puckers start at both sewn ends."""
    v, u = region.grid
    colour, height, rough = kraft(rng, v.shape, 18, .1 + .35*rng.random())
    pucker = np.sin(v*31 + 5*noise(rng, v.shape, (20, 20)))*np.clip(1 - np.minimum(u, 1-u)/.13, 0, 1)
    if artwork is not None:
        colour = stamp(rng, colour, artwork, region, (.12, .2, .24, .62))
    shade = tuck(v)
    atlas.paint(region, colour*(1 - .3*shade + .05*pucker)[..., None], height + .1*pucker - .28*shade,
                rough, open_=1 - .62*shade)


def sewn(atlas, region, rng):
    """A crepe tape closes the end. Its thread dips into the paper at every stitch."""
    v, u = region.grid
    colour, height, rough = kraft(rng, v.shape, 16, .15 + .4*rng.random())
    middle = .5 + .03*np.sin(u*5 + rng.random()*6)
    ends = np.clip(np.minimum(u, 1-u)*28 - .5, 0, 1)
    tape = np.clip((.17 - np.abs(v-middle))*20, 0, 1)*ends
    crepe = np.sin(u*region.w*1.3)
    thread = np.clip((.05 - np.abs(v-middle))*30, 0, 1)*(np.sin(u*region.w*1.05) > -.25)*ends
    colour = blend(colour, np.array((213, 197, 160))*(1 + .03*crepe)[..., None], .85*tape)
    colour = blend(colour, np.array((240, 232, 211)), .8*thread)
    gather = np.sin(u*46 + 3*noise(rng, v.shape, (20, 12)))*(1-tape)
    shade = tuck(v)
    atlas.paint(region, colour*(1 - .3*shade + .045*gather)[..., None],
                height + .13*tape + .02*crepe - .12*thread + .07*gather - .28*shade, rough,
                open_=1 - .62*shade)


def stamp(rng, colour, artwork, region, place):
    """Print the opaque parts of a label in one worn ink straight onto the paper."""
    x, y, w, h = (round(n*size) for n, size in zip(place, (region.w, region.h, region.w, region.h)))
    tone = np.asarray(artwork.convert("L").resize((w, h), Image.Resampling.LANCZOS))/255
    cover = np.zeros(colour.shape[:2])
    cover[y:y+h, x:x+w] = np.clip(1.25 - 1.5*tone, 0, 1)
    worn = np.clip(.86 + .16*noise(rng, cover.shape, (4, 5)), 0, 1)
    return blend(colour, INK, .82*cover*worn)


def broadside(atlas, region, rng, artwork=None):
    """The upper face carries either the print or the glued seam of the paper tube."""
    v, u = region.grid
    colour, height, rough = kraft(rng, v.shape, 34, .22)
    if artwork is not None:
        colour = stamp(rng, colour, artwork, region, (.07, .34, .38, .28))
    else:
        lap = np.clip((v-.44)*90, 0, 1)*np.clip((.6-v)*90, 0, 1)
        colour = colour*(1 + .045*lap - .16*ridge(v-.6, .012))[..., None]
        height = height + .07*lap
    rim = np.clip(1 - np.minimum(np.minimum(v, 1-v)*region.h, np.minimum(u, 1-u)*region.w)/9, 0, 1)
    atlas.paint(region, colour*(1 - .3*rim)[..., None], height - .2*rim, rough, open_=1 - .45*rim)


def used_wood(atlas, rng):
    """Grey pallet boards with split ends. No fresh timber colour below a mortar load."""
    lengthwise(atlas, BOARD, rng, .144, .03, 3)
    lengthwise(atlas, RUNNER, rng, .1, .02, 1)
    crosscut(atlas, BLOCK, rng, (.03, -.05), .143, .078)
    for region in (BOARD, RUNNER, BLOCK):
        old = atlas.colour[region.slices]
        stain = np.clip(.35 + .3*noise(rng, old.shape[:2], (7, 30)), 0, .8)
        old[:] = blend(old*(.76, .74, .73), CRACK*1.5, .4*stain)


def bands(atlas, rng):
    """Frayed, ribbed polypropylene and its crimped steel seal."""
    v, u = BAND.grid
    rib = np.sin(u*tau*96)*np.sin(v*tau*2)
    shade = 1 + .05*rib + .05*noise(rng, v.shape, (10, 20)) - .2*joint(v, .2)
    colour = np.array((168, 164, 147))*shade[..., None]
    atlas.paint(BAND, colour, .55 + .13*rib, .55)
    v, u = SEAL.grid
    crimp = np.clip(np.cos((v-.5)*tau*3)*2 - 1, 0, 1)*(np.abs(u-.5) < .36)
    wear = np.clip(noise(rng, v.shape, (4, 5)) - .6, 0, 1)
    colour = blend(np.array((139, 144, 143))*(1 - .3*crimp)[..., None], np.array((110, 72, 48)), .7*wear)
    atlas.paint(SEAL, colour, .6 - .3*crimp, .45 + .4*wear, .85*(1-wear), 1 - .4*crimp)


@lru_cache
def paper():
    artwork, atlas, rng = label("Mörtel"), Atlas(3), np.random.default_rng(584)
    broadside(atlas, TOPS.part(0, 0, 2, 1), rng, artwork)
    broadside(atlas, TOPS.part(1, 0, 2, 1), rng)
    for row in range(ROWS):
        for column in range(2):
            flank(atlas, LONG.part(column, row, 2, ROWS), rng, artwork if row == column == 0 else None)
            sewn(atlas, SHORT.part(column, row, 2, ROWS), rng)
    used_wood(atlas, rng)
    bands(atlas, rng)
    return atlas

"""Weathered timber, bedding and tidal deposits for Windhuf and Klinkensiel."""

from functools import lru_cache
from random import Random

import numpy as np
from PIL import Image, ImageDraw

from examples.finish import Finish
from surfaces import grain, quay as brick, tile

TIDE_SPAN = 4
POLISHED = "#ABB8AD"


def fold(part):
    """Continue the front print across chamfers. Reserve a short strip for horizontal caps."""
    x, y, z = part.positions.T
    nx, _, nz = part.normals.T
    depth = y-y.min()
    return x+depth*nx, z+.25*depth*nz


@lru_cache
def rubbed_oak():
    """Expose the grain by the latch and in uneven horizontal scuffs at hoof height."""
    rng = np.random.default_rng(374)
    y, x = np.indices((256, 448))
    u, v = (x+.5)/448, (y+.5)/256
    knot = np.hypot(x-114, (y-127)*.58)
    rings = x+1.6*grain(rng, x.shape, 32)+(x-114)*np.exp(-.075*knot)
    fibres = 4*np.sin(1.7*rings)+rng.normal(0, 4, 448)-58*np.exp(-.18*knot)
    tone = rng.normal(0, 9, 10)[(10*u).astype(int)]+fibres+5*grain(rng, x.shape, 4)
    wood = [119, 76, 46]+tone[..., None]*[1, .84, .64]
    latch = np.exp(-((u-.936)/.102)**2-((v-.196)/.164)**2)
    kicks = np.exp(-((u-.62)/.32)**2-((v-.71+.12*(u-.62))/.148)**2)
    scratches = grain(rng, (256, 56), 2)[(y+x//15) % 256, x//8]
    wear = np.clip(latch*1.21+kicks*(.61+.56*scratches)+.011*fibres, 0, 1)
    wood += wear[..., None]*[93, 82, 52]
    seam = 10*u % 1
    wood[seam < .042] *= .42
    wood[seam > .967] += [24, 21, 14]
    return tile(wood)


def scatter(d, rng, count):
    """Draw snapped stems before and after the last hoofprints."""
    for _ in range(count):
        x, y = rng.randrange(384), rng.randrange(480)
        dx, dy = rng.randrange(-18, 19), rng.randrange(-18, 19)
        shade = rng.choice(("#875D2E", "#CF9C4B", "#E0B661", "#966634", "#EBC579"))
        d.line((x, y, x+dx*.5, y+dy*.5+2, x+dx, y+dy), shade, rng.randint(1, 2))


@lru_cache
def straw():
    """Pressed, broken straw follows a short trail of hoofprints in from the open bay."""
    rng = Random(541)
    image = Image.new("RGB", (384, 480), "#B88A40")
    d = ImageDraw.Draw(image, "RGBA")
    scatter(d, rng, 8750)
    for u, v, angle in ((296, 451, -18), (316, 411, 13), (278, 374, -25), (299, 331, 9)):
        d.arc((u-8, v-10, u+8, v+10), 123+angle, 421+angle, (73, 44, 21, 181), 3)
    scatter(d, rng, 650)
    y, x = np.indices((480, 384))
    passage = np.exp(-((x-302+.25*(445-y))/62)**2-((y-450)/153)**2)
    dust = grain(np.random.default_rng(621), x.shape, 16)
    return tile(np.array(image, float)+(dust*6-65*passage)[..., None]*[1, .98, .51])


def watermark(base):
    """Keep the still water between the two middle texel rows. Only the algae climb higher."""
    rng = np.random.default_rng(216)
    size = base.shape[:2]
    height = (.5 - (np.arange(size[0])[:, None]+.5)/size[0])*TIDE_SPAN
    pools = grain(rng, size, 16)
    flecks = grain(rng, size, 2)
    rise = .26+.095*pools+.041*flecks
    wet = np.clip((rise+.19-height)*3, 0, 1)
    base *= 1-.27*wet[..., None]
    growth = np.clip((rise-height)*9, 0, .8)*np.clip(1.13+height, .29, 1)
    algae = [74, 91, 43]+(12*pools+9*flecks)[..., None]
    base += growth[..., None]*(algae-base)
    base += ((height > 0) & (height < .036))[..., None]*[38, 35, 18]
    base *= np.where(height < 0, .57, 1)[..., None]
    return base, wet


@lru_cache
def wet_brick():
    """Keep 16 stretchers and 48 courses per four metres, including the mortar beds."""
    masonry = np.array(brick().convert("RGB"), float)
    wall, _ = watermark(masonry[np.arange(48*12) % len(masonry)])
    return tile(wall)


@lru_cache
def piles():
    """Reserve the unused area below the pile foot for the sawn end and a radial split."""
    rng = np.random.default_rng(178)
    fibres = grain(rng, (48, 128), 2).repeat(8, axis=0)
    splits = np.maximum(0, -fibres-1.1)
    tone = 13*fibres-39*splits+grain(rng, fibres.shape, 4)*5
    timber, _ = watermark([121, 80, 56]+tone[..., None])
    y, x = np.indices((96, 96))
    y, x = y-44, x-37
    rough = grain(rng, x.shape, 4)
    rings = 13*np.sin(1.7*np.hypot(x, y)+.41*rough)
    rings[(x > 6) & (abs(y+.46*x+rough) < 1.3)] -= 64
    timber[272:368, 16:112] = [151, 110, 71]+(rings+6*rough)[..., None]
    return tile(timber)


def pile_head(m, part, index):
    """Mirror the end checks between adjacent piles without adding a separate print."""
    m.top(part, piles)
    uv = m.parts[-1][1].uv0
    if index % 2:
        uv[:, 0] = 1-uv[:, 0]
    if index >= 2:
        uv[:, 1] = 1-uv[:, 1]
    uv[:] = (uv*92+(18, 274))/(128, 384)


@lru_cache
def plate_maps():
    """Drive colour and metallic response from the same rust and water masks."""
    rng = np.random.default_rng(785)
    x = np.indices((384, 384))[1]
    joint = abs((x+64) % 128-64)
    runs = grain(rng, (48, 384), 4).repeat(8, axis=0)
    flecks = grain(rng, x.shape, 4)
    steel = [28, 79, 74]+(6*runs+5*flecks)[..., None]
    rust = np.clip(1.48-joint/13+.48*runs+.41*flecks, 0, 1)
    steel += rust[..., None]*[112, 6, -23]
    steel[joint < 7] = [40, 54, 57]+(5*runs+4*flecks)[joint < 7, None]
    steel, wet = watermark(steel)
    rust[joint < 7] = 0
    cover = np.maximum(rust, wet)
    return tile(steel), Finish(.43+.41*cover, .58*(1-cover), depth=.38)


def plates():
    return plate_maps()[0]

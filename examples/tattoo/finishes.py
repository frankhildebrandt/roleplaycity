"""Repeatable finishes for the converted net loft and the southern garden studio."""

from dataclasses import dataclass
from functools import lru_cache
from random import Random

import numpy as np
from PIL import Image, ImageDraw

INK, STEEL, GOLD, BRASS = "#142433", "#8298A0", "#F8CE76", "#B78547"
PAPER, WHITE, BONE, RED = "#FFEFD0", "#FFF7E9", "#E3CCAA", "#BA4133"
BLUE, TIDE = "#173B53", "#387381"
PINE, LEAF, SAGE, BLOOM = "#234E43", "#457662", "#97B5A0", "#DB594C"


@dataclass(frozen=True)
class Design:
    key: str
    half: float
    side: int
    trim: str
    accent: str
    plaster: str
    timber: str


HARBOUR = Design("stich", 5.4, 1, BLUE, TIDE, "#E4CDA9", "#895139")
GARDEN = Design("mohn", 5.1, -1, PINE, LEAF, "#FFE6CA", "#CC8E5C")


@lru_cache
def clinker():
    """Make a running bond with half-bricks wrapping to the opposite tile edge."""
    rng = Random(21)
    image = Image.new("RGB", (512, 512), "#BB957A")
    d = ImageDraw.Draw(image)
    for j in range(16):
        for i in range(5):
            x, y = round(102.4*(i - j%2*.5)), 32*j
            width = round(102.4*(i + 1 - j%2*.5)) - x
            tone = rng.choice(("#914632", "#A74F37", "#87422C", "#BC6344", "#954128", "#9E5840"))
            for left in (x, x+512) if x < 0 else (x,):
                d.rounded_rectangle((left+1, y+1, left+width-2, y+30), 2, tone)
                d.line((left+3, y+2, left+width-4, y+2), "#C8704E", 1)
                d.line((left+2, y+29, left+width-3, y+29), "#673324", 2)
    grain = np.random.default_rng(763).normal(0, 4, (512, 512, 1))
    return Image.fromarray((np.array(image)+grain).astype("uint8"))


@lru_cache
def boards():
    """Long oak boards with staggered end joints and a little variation along the grain."""
    y, x = np.indices((384, 512))
    wave = y + 1.8*np.sin(x*.021) + .75*np.sin(x*.055 + y*.078)
    p = np.random.default_rng(23)
    tone = 4*np.sin(wave*1.67) + 2.5*np.sin(wave*.51) + p.normal(0, 2, x.shape)
    tone += p.integers(-12, 14, (12, 2))[y//32, (x + (y//32 % 3)*86) % 512 // 256]
    tone[(y%32 == 0) | ((x + (y//32 % 3)*86) % 256 == 0)] -= 46
    tone[y%32 == 1] += 18
    return Image.fromarray(([167, 107, 69] + tone[..., None]*[1, .77, .59]).astype("uint8"))


@lru_cache
def stone():
    """Limestone octagons with forest-green cabochons and flecks of terracotta."""
    image = Image.new("RGB", (384, 384), "#B7A58B")
    d, rng = ImageDraw.Draw(image), Random(12)
    for x in range(0, 385, 96):
        for y in range(0, 385, 96):
            d.polygon([(x+14, y+1), (x+82, y+1), (x+94, y+13), (x+94, y+82),
                       (x+82, y+94), (x+14, y+94), (x+1, y+82), (x+1, y+13)],
                      rng.choice(("#EDDDC6", "#F3E2CB", "#E9D7BB")))
            d.polygon([(x-12, y), (x, y-12), (x+12, y), (x, y+12)], LEAF)
            d.ellipse((x-3, y-3, x+3, y+3), BONE)
    for _ in range(1350):
        x, y = rng.randrange(384), rng.randrange(384)
        d.line((x, y, x+1, y+1), rng.choice(("#C6A581", WHITE, "#DBBEA7")))
    return image

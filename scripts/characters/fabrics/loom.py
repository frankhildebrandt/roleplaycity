"""Crossings, ribs, looped yarns and seams for small woven repeats."""

from math import tau
from random import Random

import numpy as np

from drawing import arc
from dye import X, Y, cloth, noise
from tile import SIZE


def linen():
    """A slub follows its own yarn over and under successive crossings."""
    warp = (X//8+Y//8)%2 == 0
    slub = np.where(warp, noise(6, 24, 3), noise(8, 3, 24))
    twist = np.cos(tau*np.where(warp, X, Y)/8)
    return cloth(38+58*slub-18*twist, 31-57*slub+20*twist, 121-16*twist)


def twill():
    """Move a two-over-two crossing one warp thread with each pick."""
    warp = (X//6+Y//6)%4 < 2
    thread = np.cos(tau*np.where(warp, X, Y)/6)
    return cloth(np.where(warp, 65, 5), np.where(warp, 0, 52), 120-19*thread)


def oxford():
    """Paired fine warp threads cross a broad, lightly coloured weft."""
    warp = (X//12+Y//12)%2 == 0
    roundness = -np.cos(tau*np.where(warp, X/6, Y/12))
    return cloth(np.where(warp, 14, 113)+17*roundness,
                 np.where(warp, 52, 4)-14*roundness, 118+19*roundness)


def waffle():
    rim = np.maximum(np.cos(tau*X/32), np.cos(tau*Y/32))
    crossing = np.cos(tau*X/4)*np.cos(tau*Y/4)
    return cloth(26 + 74*rim, 43 - 56*rim, 119 + 16*rim + 17*crossing)


def corduroy():
    ridge = np.cos(tau*X/24)
    pile = noise(85, 172, 81)
    return cloth(12+61*np.cos(tau*(X+3)/24)+24*pile,
                 54-81*ridge, 119+17*ridge+18*pile)


def boucle():
    tile = cloth(28 + 29*noise(4, 17), 44 + 63*noise(1, 21))
    rng = Random(86)
    for _ in range(310):
        p = complex(rng.randrange(SIZE), rng.randrange(SIZE))
        loop = arc(p, rng.uniform(2, 8), rng.random(), rng.uniform(.56, 1))
        tile.stroke([z+1j for z in loop], (0, 118, 102), 4.8)
        tile.stroke(loop, (rng.randrange(28, 143), 0, 136), 3)
    return tile


def tweed():
    tile = cloth(32 + 33*noise(62, 16, 5), 27 + 32*noise(14, 7, 24))
    rng = Random(87)
    for _ in range(450):
        p = complex(rng.randrange(SIZE), rng.randrange(SIZE))
        arm = rng.uniform(3, 21)*rng.choice((1+.34j, -.34+1j))
        ink = rng.choice(((95, 0, 126), (6, 23, 114), (2, 96, 93), (45, 28, 132)))
        tile.stroke([p, p+arm], ink, rng.uniform(1, 5))
    for _ in range(47):
        p = complex(rng.randrange(SIZE), rng.randrange(SIZE))
        tile.stroke([p, p+6-4j], (175, 0, 131), 3.2)
    return tile


def quilt():
    """Lockstitches press a grid of intersecting seams into the padding."""
    seam = np.maximum(np.cos(tau*(X-Y)/96), np.cos(tau*(X+Y)/96))
    tile = cloth(52-45*seam, 190*np.maximum(0, seam)**7, 125-14*seam)
    for side in (-1, 1):
        for x in range(0, SIZE, 8):
            for y in (0, 96):
                p = complex(x, x*side+y)
                tile.stroke([p, p+5+5j*side], (182, 0, 120), 2)
    return tile


DESIGNS = (linen, twill, oxford, waffle, corduroy, boucle, tweed, quilt)

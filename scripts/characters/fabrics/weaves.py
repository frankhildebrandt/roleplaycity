"""Tailoring, sportswear and small haberdashery. R and G carry two inks, B the woven relief."""

from math import cos, sin, tau
from random import Random

from PIL import Image

from tile import SIZE, Tile


def plain():
    tile = Tile()
    rng = Random(23)
    for _ in range(580):
        start = complex(rng.randrange(SIZE), rng.randrange(SIZE))
        end = start + rng.uniform(2, 20) * rng.choice((1, 1j))
        tile.stroke([start, end], (0, 0, rng.randrange(112, 145)), .7)
    return tile


def pinstripe():
    tile = Tile()
    for x in range(8, SIZE, 16):
        tile.stroke([x, x+192j], (78, 0, 120), 1.5)
        for y in range(0, SIZE, 3):
            tile.stroke([x+y*1j, x+.5+(y+2)*1j], (170, 0, 134), 1)
    return tile


def herringbone():
    """Alternate the twill direction, keeping its contrast independent of the dye."""
    tile = Tile()
    for x in range(0, SIZE, 24):
        rise = 24j if x % 48 else -24j
        for y in range(0, SIZE, 24):
            for step, ink in enumerate((0, 10, 4, 38, 48, 77, 51, 25)):
                a = x + (y + 3*step)*1j
                tile.stroke([a, a+24+rise], (ink, 0, 128), 2.2)
        tile.stroke([x, x+192j], (0, 0, 112), .75)
    return tile


def chalk():
    tile = Tile()
    rng = Random(73)
    for x in range(24, SIZE, 48):
        for dx in (-6, 6):
            tile.stroke([x+dx, x+dx+192j], (64, 0, 140), 1.2)
        for y in range(SIZE):
            start = x-2+1j*y + rng.uniform(-.6, .6)
            tile.stroke([start, start+rng.uniform(3.2, 4.7)], (rng.randrange(85, 180), 0, 132), 1.4)
    return tile


def racing():
    tile = Tile()
    for y in range(0, SIZE, 6):
        for x in range(y % 12 // 2, SIZE, 6):
            tile.dot(x+1j*y, 1.25, (0, 0, 98))
    for y, width, color in [(11, 12, (0, 0, 86)), (34, 24, (218, 0, 128)),
                            (56, 6, (0, 248, 128)), (70, 4, (188, 0, 128)),
                            (112, 32, (0, 0, 96))]:
        a = y*1j
        tile.stroke([a, a+192-192j], color, width)
    return tile


def sailor():
    tile = Tile()
    for y in range(0, SIZE, 48):
        tile.stroke([y*1j, 192+y*1j], (228, 0, 128), 18)
    return tile


def dots():
    tile = Tile()
    for y in range(0, SIZE, 24):
        for x in range(0, SIZE, 48):
            tile.dot(x+y%48+1j*y, 7.5, (224, 0, 128))
    return tile


def gingham():
    tile = Tile()
    for x in range(0, SIZE, 48):
        tile.stroke([x, x+192j], (114, 0, 128), 24)
    for y in range(0, SIZE, 48):
        tile.stroke([y*1j, 192+y*1j], (114, 0, 128), 24)
        for x in range(0, SIZE, 48):
            tile.stroke([x-12+y*1j, x+12+y*1j], (226, 0, 128), 24)
    return tile


def tartan():
    """Interleave two sets of matching stripes with a two-over, two-under twill."""
    warp = Tile()
    for x, width, color in [(0, 54, (0, 0, 53)), (0, 25, (0, 0, 88)),
                            (0, 3, (196, 0, 134)), (39, 3, (0, 185, 128)),
                            (72, 12, (0, 0, 68)), (96, 3, (112, 0, 128))]:
        for side in (-1, 1):
            a = side*x
            warp.stroke([a, a+192j], color, width)
    mask = Tile((0, 0, 0))
    for x in range(0, SIZE, 4):
        mask.stroke([x, x+192+192j], (255, 0, 0), 1.5)
    weft = warp.image.transpose(Image.Transpose.TRANSPOSE)
    warp.image.paste(weft, mask=mask.image.getchannel("R"))
    return warp


def band():
    tile = Tile((152, 0, 128))
    for x in range(0, SIZE, 6):
        tile.stroke([x, x+192j], (125, 0, 112), 2)
        tile.stroke([x+2, x+2+192j], (175, 0, 138), 1)
    return tile


def stitches():
    tile = Tile((0, 0, 89))
    for x in range(0, SIZE, 12):
        tile.stroke([x, x+192j], (108, 0, 145), 9)
    return tile


def shell():
    tile = Tile((165, 18, 123))
    for y in range(SIZE):
        wave = [x+1j*(y+10*sin(tau*x/SIZE)+3*cos(4*tau*x/SIZE)) for x in range(SIZE+1)]
        phase = tau*y/SIZE
        tile.stroke(wave, (151, 22, round(128+19*sin(6*phase)+11*cos(2*phase))), 1.5)
    return tile

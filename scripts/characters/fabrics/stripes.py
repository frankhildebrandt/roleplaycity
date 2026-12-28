"""Dress shirtings, sailcloth, displaced bands and an interlaced braid."""

from math import sin, tau
from random import Random

from drawing import GOLD, HALF, THREAD, anchor, box, wave
from tailoring import stripes
from tile import PLAIN, SIZE, Tile


def awning():
    tile = Tile()
    for x in range(0, SIZE, 64):
        tile.fill(box(x, 0, 29, SIZE), THREAD)
    return tile


def banker():
    tile = Tile()
    for x in range(0, SIZE, 48):
        tile.fill(box(x+4, 0, 17, SIZE), HALF)
        for dx in (3, 21, 33):
            tile.stroke([x+dx, x+dx+192j], THREAD, 3.8 if dx == 33 else 2.2)
    return tile


def regatta():
    tile = Tile()
    for x in range(0, SIZE, 48):
        for offset, width, ink in ((0, 15, THREAD), (21, 5, THREAD), (31, 10, GOLD)):
            p = x+offset
            tile.fill([p, p+96-192j, p+width+96-192j, p+width], ink)
    return tile


def navy():
    tile = stripes(((8, 6, THREAD), (20, 6, THREAD), (32, 6, THREAD), (90, 43, THREAD),
                    (140, 5, GOLD), (152, 8, THREAD)))
    for x in (24, 120):
        anchor(tile, x+63j, 19, GOLD, PLAIN)
    return tile


def waves():
    tile = Tile()
    for y in range(0, SIZE, 96):
        for offset, width, ink in ((0, 25, THREAD), (30, 9, GOLD), (50, 5, HALF)):
            path = wave((y+offset)*1j, SIZE, 18, 2)
            tile.fill(path+[z+1j*width for z in reversed(path)], ink)
    return tile


def offset():
    tile = Tile()
    for row in range(4):
        for col in range(3):
            x = col*64+row*16
            tile.fill(box(x, row*48, 25, 48), THREAD)
            tile.fill(box(x+32, row*48, 8, 48), GOLD if row%2 else HALF)
    return tile


def ikat():
    """Let successive picks drift at the boundaries of a pre-dyed warp."""
    tile = Tile()
    rng = Random(111)
    for y in range(0, SIZE, 2):
        peak = 12*sin(tau*y/96)
        for x in (22, 118):
            center = x+peak+rng.uniform(-6, 6)
            span = 15+8*sin(tau*y/64)+rng.uniform(-5, 6)
            tile.stroke([center-span+1j*y, center+span+1j*y], THREAD, 2.3)
            tile.stroke([center+30+1j*y, center+46+1j*y], GOLD, 2.3)
            tile.stroke([center+1j*y, center+6+1j*y], HALF, 2.3)
    return tile


def braid():
    tile = stripes(tuple((y+dy, 4, THREAD) for y in (0, 96) for dy in (14, 78)))
    for y in (48, 144):
        for x in range(0, SIZE, 48):
            for sign in ((-1, 1) if x%96 else (1, -1)):
                path = [complex(k, y+sign*18*sin(tau*(k+24)/96)) for k in range(x, x+49)]
                tile.stroke(path, PLAIN, 20)
                tile.stroke(path, GOLD if sign == 1 else THREAD, 12)
    return tile


DESIGNS = (awning, banker, regatta, navy, waves, offset, ikat, braid)

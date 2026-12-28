"""Urban prints for overshirts, hoodies and sportswear on the island."""

from cmath import rect
from math import tau
from random import Random

import numpy as np

from drawing import GOLD, HALF, THREAD, arc, box, grid, star
from dye import X, Y, cloth, noise
from tile import PLAIN, Tile, curve


def camo():
    shade = noise(21, 5) + .55*noise(4, 10) + .19*noise(9, 23)
    patches = noise(71, 8)+.18*noise(2, 34)
    return cloth(np.where(shade > .47, 86, 0), np.where(shade < -.23, 138, (patches>.28)*78))


def pixels():
    base = noise(32, 6) + .55*noise(93, 13)
    blocks = base[(Y//8).astype(int)*8+4, (X//8).astype(int)*8+4]
    return cloth(np.where(blocks > .18, 97, 0), np.where(blocks < -.28, 146, (blocks<0)*62))


def paint():
    tile = Tile()
    rng = Random(123)
    for i, p in enumerate((16+34j, 93+95j, 124+164j, 186+94j, 121+18j, 34+151j)):
        ink = (THREAD, GOLD, HALF)[i%3]
        radius = rng.uniform(10, 23)
        edge = [p+z*rng.uniform(.52, 1.26) for z in arc(0, radius, steps=39)]
        tile.fill(edge, ink)
        for _ in range(16):
            arm = rect(radius*rng.uniform(1, 3.2), rng.uniform(0, tau))
            tile.dot(p+arm, rng.uniform(.9, 4), ink)
            if rng.random() < .47:
                tile.fill([p+arm*.14j, p+arm*.94, p-arm*.13j], ink)
    return tile


def tag():
    """The mirrored back panel reads the same hand-painted WOW as the front."""
    tile = Tile()
    rng = Random(124)
    for p in grid(2, 2):
        for _ in range(97):
            q = p+complex(rng.uniform(-43, 41), rng.uniform(-33, 39))
            tile.dot(q, rng.uniform(.44, 1.6), HALF)
        tile.stroke(arc(p, 32, .33, .85), HALF, 4)
        tile.fill([p+z for z in (-12-26j, -15-40j, -5-31j, 1-44j, 5-31j, 16-39j, 12-26j)], GOLD)
        for dx in (-28, 17):
            end = p+dx+34j
            tile.stroke([end, end-21j], GOLD, 2.4)
            tile.dot(end, 2.4, GOLD)
        for width, ink in ((11, PLAIN), (5.7, THREAD)):
            for dx in (-28, 28):
                tile.stroke([p+dx+z for z in (-10-19j, -7+13j, 2-1j, 5+16j, 14-21j)], ink, width)
            tile.stroke([p+complex(z.real-.18*z.imag, 1.65*z.imag) for z in arc(0, 9)], ink, width)
        tile.stroke(curve(p-39+29j, p-15+19j, p+32+21j), GOLD, 4.3)
        tile.fill([p+26+14j, p+44+20j, p+27+31j], GOLD)
    return tile


def stickers():
    tile = Tile()
    for p in (38+35j, 146+131j):
        tile.dot(p, 27, THREAD)
        tile.dot(p, 23, GOLD)
        for dx in (-7, 7):
            tile.stroke([p+dx-10j, p+dx-2j], PLAIN, 4)
        tile.stroke(arc(p, 14, .05, .40), PLAIN, 4)
    for p in (111+37j, 19+113j):
        tile.fill(star(p, 36, 8, .57), THREAD)
        tile.fill(star(p, 27, 8, .57), PLAIN)
        tile.fill([p+9-18j, p-10+4j, p-1+4j, p-7+18j, p+12-3j, p+3-3j], GOLD)
    for p in (170+55j, 79+149j):
        for ink, scale in ((THREAD, 1), (PLAIN, .8)):
            tile.fill([p+z*scale for z in (-23-24j, 26-11j, 16+25j, -28+16j)], ink)
        tile.stroke([p-9-9j, p+10+3j, p-14+8j], GOLD, 5)
    for p in (186+2j, 66+85j, 122+185j, 111+94j):
        tile.fill(star(p, 16, 4, .26), HALF)
    return tile


def contour():
    elevation = 2.9*noise(126, 4)+1.2*noise(16, 7)+.4*noise(37, 13)
    slope = np.hypot(*(np.roll(elevation, 1, axis)-elevation for axis in (0, 1)))
    line = abs(elevation-np.rint(elevation))
    tile = cloth(np.where(line < slope*1.1, 167, 3))
    route = [14+96j, 39+65j, 73+78j, 81+132j, 137+162j, 159+109j, 146+39j]
    tile.stroke(route, PLAIN, 8)
    tile.stroke(route, GOLD, 4)
    for p in route[::3]:
        tile.dot(p, 8, GOLD)
        tile.dot(p, 4, PLAIN)
    return tile


def speed():
    tile = Tile()
    for p in grid(2, 3, False):
        for dx, ink, width in ((-31, HALF, 9), (-12, THREAD, 14), (11, GOLD, 22)):
            start = p+dx
            tile.stroke([start-17-22j, start+19, start-7+22j], ink, width)
    return tile


def circuit():
    tile = Tile()
    for p in grid(2, 2, False):
        tile.fill(box(p.real-12, p.imag-12, 24, 24), THREAD)
        tile.fill(box(p.real-8, p.imag-8, 16, 16), PLAIN)
        tile.dot(p, 4, GOLD)
        for turn in (1, 1j, -1, -1j):
            for route, ink in [([12-6j, 28-6j, 45-23j, 59-23j], THREAD),
                               ([12, 38, 48+10j, 69+10j], HALF),
                               ([12+6j, 22+6j, 33+17j, 33+28j], GOLD)]:
                path = [p+turn*z for z in route]
                tile.stroke(path, ink, 2.6)
                tile.dot(path[-1], 4.6, ink)
                tile.dot(path[-1], 1.9, PLAIN)
    return tile


DESIGNS = (camo, pixels, paint, tag, stickers, contour, speed, circuit)

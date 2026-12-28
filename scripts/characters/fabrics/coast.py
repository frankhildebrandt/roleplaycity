"""Small repeats from the waterfront, from paper confetti to navigation marks."""

from cmath import rect
from math import sin, tau
from random import Random

from drawing import GOLD, HALF, THREAD, anchor, arc, compass, conch, grid, wave
from tile import PLAIN, SIZE, Tile, curve


def confetti():
    tile = Tile()
    rng = Random(53)
    for p in grid(6, 6):
        a = p+complex(rng.uniform(-7, 7), rng.uniform(-7, 7))
        v = rect(rng.uniform(6, 13), rng.random()*tau)
        tile.stroke([a-v, a+v], rng.choice((THREAD, GOLD, HALF)), rng.uniform(4, 9))
    return tile


def polka():
    tile = Tile()
    for p in grid(2, 2):
        tile.dot(p, 26, THREAD)
    return tile


def honeycomb():
    tile = Tile()
    for p in grid(3, 4):
        shell = arc(p, 32, .25, steps=6)
        tile.stroke([complex(p.real, z.imag)+(z.real-p.real)*1.15 for z in shell], THREAD, 6)
    tile.dot(32+24j, 15, GOLD)
    return tile


def op_art():
    tile = Tile()
    for x in range(0, SIZE, 16):
        for i in range(9):
            path = []
            for y in range(0, SIZE+1, 2):
                u = x+i
                path.append(complex(u+13*sin(tau*u/SIZE)*sin(tau*y/96), y))
            tile.stroke(path, THREAD, 1.7)
    return tile


def fans():
    tile = Tile()
    for row in range(4):
        for col in range(2):
            p = col*96+48*(row%2)+row*48j
            for radius, ink in ((48, GOLD), (39, THREAD), (30, THREAD), (20, THREAD)):
                tile.stroke(arc(p, radius, .5, .5), ink, 4)
    return tile


def anchors():
    tile = Tile()
    for p in grid(2, 2):
        anchor(tile, p, 33, THREAD, PLAIN)
        tile.dot(p+48, 5, GOLD)
    return tile


def waves():
    tile = Tile()
    for y in range(0, SIZE, 64):
        tile.stroke(wave(y*1j, SIZE, 14, 2), THREAD, 10)
        tile.stroke(wave((y+15)*1j, SIZE, 14, 2), HALF, 5)
    return tile


def boats():
    tile = Tile()
    for i, p in enumerate(grid(2, 2)):
        tile.fill([p-34+14j, p+36+14j, p+21+26j, p-19+26j], THREAD)
        tile.fill([p-4-36j, p-4+8j, p-29+8j], THREAD if i%2 else GOLD)
        tile.fill([p+3-29j, *curve(p+27-3j, p+27+4j, p+23+8j), p+3+8j], HALF)
        tile.stroke(wave(p-31+34j, 62, 2.9, 2), THREAD, 3.5)
    return tile


def shells():
    tile = Tile()
    for p in grid(2, 2):
        hinge, tips, outline = conch(p, 30)
        tile.fill(outline, THREAD)
        for tip in tips[1:-1]:
            tile.stroke([hinge, tip], PLAIN, 3.2)
        tile.dot(hinge, 6, GOLD)
    return tile


def compass_rose():
    tile = Tile()
    for p in grid(2, 2):
        compass(tile, p, 42, THREAD, GOLD, PLAIN)
    return tile


DESIGNS = (confetti, polka, honeycomb, op_art, fans, anchors, waves, boats, shells, compass_rose)

"""Bold geometric repeats and smaller motifs on dark cloth."""

from cmath import rect
from math import tau

from drawing import GOLD, HALF, THREAD, arc, box, grid, heart, leaf, star
from tile import PLAIN, SIZE, Tile, curve


def bauhaus():
    tile = Tile()
    for k in range(4):
        p = 96+96j
        v = rect(1, k*tau/4)
        tile.fill([p, *arc(p, 88, k*.25, .25)], THREAD if k%2 else GOLD)
        tile.fill([p, *arc(p, 49, k*.25, .25)], PLAIN)
        tile.dot(p+v*(65+65j), 24, HALF if k%2 else THREAD)
        tile.dot(p+v*(16+16j), 13, GOLD if k%2 else HALF)
    return tile


def chess():
    tile = Tile()
    for row in range(4):
        for col in range(4):
            if (row+col)%2:
                tile.fill(box(col*48, row*48, 48, 48), THREAD)
    return tile


def sparks():
    tile = Tile()
    bolt = [5-34j, 23-34j, 6-7j, 26-7j, -17+36j, -4+6j, -19+6j]
    for i, p in enumerate(grid(3, 2)):
        tile.fill([p+q for q in bolt], GOLD if i%3 else THREAD)
    return tile


def hearts():
    tile = Tile()
    for p in grid(3, 2):
        tile.fill(heart(p, 25), THREAD)
        tile.stroke(curve(p-14-6j, p-13-16j, p-6-12j), GOLD, 3.5)
    return tile


def paisley():
    tile = Tile()
    for p in grid(2, 2):
        path = (curve(p-22+9j, p-24-54j, p+31-31j)
                + curve(p+31-31j, p+1-29j, p+21+2j)
                + curve(p+21+2j, p+37+37j, p+6+36j)
                + curve(p+6+36j, p-20+35j, p-22+9j))
        tile.stroke(path, THREAD, 4.8)
        for q in path[::4]:
            tile.dot(p+(q-p)*1.25, 2.2, GOLD)
        tile.stroke(curve(p+2+14j, p-22-17j, p+4-27j), THREAD, 3.2)
        for k in range(6):
            tile.fill(leaf(p+15j, p+15j+rect(15, tau*k/6), .79), GOLD)
        tile.dot(p+15j, 5, THREAD)
    return tile


def constellation():
    tile = Tile()
    a = [10+19j, 31+47j, 78+50j, 84+85j, 112+49j, 78+50j, 86+17j]
    b = [115+151j, 81+133j, 63+147j, 36+111j, 12+137j, 36+111j, 35+85j]
    for path in (a, b, [145+16j, 168+63j, 141+99j, 175+122j, 115+151j]):
        tile.stroke(path, HALF, 3.5)
        for i, q in enumerate(path):
            tile.fill(star(q, 9 if i%2 else 14, 4, .36), THREAD)
    tile.dot(53+17j, 5, GOLD)
    tile.dot(39+171j, 6, GOLD)
    tile.dot(142+67j, 4, GOLD)
    return tile


def moths():
    tile = Tile()
    for p in grid(2, 2):
        for side in (-1, 1):
            wing = p+side*39-19j
            tile.fill(curve(p, p+side*16-27j, wing)+curve(wing, wing+39j, p+9j), THREAD)
            tile.fill(leaf(p+3j, p+side*20+31j, .86), HALF)
            tile.dot(wing-side*15+11j, 6, GOLD)
            tile.dot(wing-side*15+11j, 3, PLAIN)
            tile.stroke(curve(p-8j, p-side*2-24j, p+side*11-27j), THREAD, 3.3)
        tile.fill(leaf(p-12j, p+25j, .61), GOLD)
    return tile


def chains():
    tile = Tile()
    for x in range(24, SIZE, 48):
        for y in range(0, SIZE, 48):
            p = complex(x,y)
            tile.stroke([p+complex(z.real*13, z.imag*28) for z in arc(0, 1)], THREAD, 6)
            tile.stroke([p+12j, p+36j], GOLD, 6)
    return tile


def crystals():
    tile = Tile()
    for p in grid(3, 2):
        facet = [p-29, p-13-18j, p+13-18j, p+29, p+30j, p-29]
        tile.stroke(facet+[p+29], THREAD, 4.5)
        tile.stroke([p-13-18j, p-10, p+30j, p+10, p+13-18j], HALF, 4)
        tile.fill([p-11, p-18j, p+11], GOLD)
        tile.fill(star(p+24-27j, 8, 4), GOLD)
    return tile


DESIGNS = (bauhaus, chess, sparks, hearts, paisley, constellation, moths, chains, crystals)

"""Four whitework repeats, two fine laces and two heavier, self-supporting laces."""

from cmath import rect
from math import sin, tau

from drawing import arc, grid, leaf
from lace import CORD, GLOSS, SHADE, cord, sprig
from tile import SIZE, Tile, curve


THREAD = (104, 0, 130)
RIM = (180, 0, 145)
EYE = (0, 157, 74)


def eyelet(tile, p, radius):
    """Raise a whipped edge around an opaque, recessed centre."""
    tile.dot(p+1j, radius+3.4, (0, 67, 94))
    tile.dot(p, radius+2.7, THREAD)
    for z in arc(0, 1, steps=round(radius*3))[:-1]:
        tile.stroke([p+z*radius, p+z*(radius+2.7+.8j)], RIM, 1.15)
    tile.dot(p, radius, EYE)


def madeira():
    tile = Tile()
    for p in grid(3, 4):
        for i in range(5):
            arm = rect(14, tau*(i/5-.25))
            tile.stroke([p+arm, p+arm*(1.65+.13j)], THREAD, 2.4)
            tile.dot(p+arm*1.63, 2.4, RIM)
            eyelet(tile, p+arm, 4.7)
        eyelet(tile, p, 4.5)
    return tile


def vines():
    tile = Tile()
    for x in range(0, SIZE, 64):
        stem = [complex(x+10*sin(tau*y/96), y) for y in range(SIZE+1)]
        tile.stroke(stem, THREAD, 4)
        tile.stroke([q-1 for q in stem], RIM, 1.4)
        for y in range(0, SIZE, 24):
            p = stem[y]
            arm = complex(24 if y%48 else -24, -23)
            edge = leaf(p, p+arm, .51)
            tile.fill(edge, EYE)
            tile.stroke(edge, THREAD, 4.7)
            tile.stroke([q-.9j for q in edge], RIM, 1.7)
            eyelet(tile, p, 3.8)
    return tile


def scallops():
    tile = Tile()
    for p in grid(2, 4):
        for radius in (36, 44):
            path = arc(p, radius, 0, .5)
            tile.stroke(path, THREAD, 5)
            tile.stroke([z-1j for z in path], RIM, 1.8)
        for i in range(1, 16):
            tile.stroke([p+rect(r, tau*i/32) for r in (36, 44)], THREAD, 2)
        for i in range(7):
            eyelet(tile, p+rect(25, tau*(i+.5)/14), 3)
        eyelet(tile, p+5j, 6)
    return tile


def wheels():
    tile = Tile()
    for p in grid(2, 2):
        tile.dot(p, 31, EYE)
        for i in range(12):
            arm = rect(31, tau*i/12)
            tile.stroke([p, p+arm], THREAD, 3)
            tile.stroke([p-1, p+arm-1], RIM, 1.2)
            tile.stroke(arc(p+arm*.91, 9.5), THREAD, 3)
            tile.dot(p+arm*1.31, 2, RIM)
        for r in (15, 29):
            tile.stroke(arc(p, r), RIM, 3)
        eyelet(tile, p, 7)
    return tile


def tulle():
    tile = Tile((0, 0, 111))
    for p in grid(12, 16):
        for sign in (-1, 1):
            tile.stroke([p+sign*8+4j, p+8j], (76, 0, 130), 1.4)
        tile.stroke([p+8j, p+16j], (95, 0, 122), 1.5)
    for p in grid(3, 4):
        for i in range(4):
            arm = rect(16, tau*(i+.5)/4)
            tile.stroke(leaf(p, p+arm, .65), CORD, 2)
            tile.dot(p+arm*1.4, 2.3, GLOSS)
        tile.dot(p, 4, GLOSS)
    return tile


def needle():
    tile = Tile(SHADE)
    for p in grid(2, 4):
        for sign in (-1, 1):
            center = p+sign*23
            scroll = [center + sign*rect(27-i*.22, tau*(.49+i/64)) for i in range(96)]
            cord(tile, scroll, 2.7)
            for i in range(0, 32, 2):
                tile.stroke([scroll[i], scroll[i+64]], (135, 0, 111), 1.4)
                tile.dot(center+1.16*(scroll[i]-center), 1.7, GLOSS)
            sprig(tile, center, sign*(12+10j))
        cord(tile, arc(p, 5), 2)
    return tile


def guipure():
    tile = Tile(SHADE)
    for p in grid(2, 2):
        for stem in (48+96j, -48+96j, 96):
            for side in (-1, 1):
                cord(tile, curve(p, p+stem*(.5+.24j*side), p+stem), 6.4)
            center = p+stem*.5
            cord(tile, [center-stem*.11j, center+stem*.11j], 4)
            tile.dot(center, 5.2, CORD)
    for p in grid(2, 2):
        for i in range(5):
            arm = rect(28, tau*i/5+.34)
            lobe = leaf(p+arm*.27, p+arm*1.36, .86)
            tile.fill(lobe, (92, 0, 111))
            cord(tile, lobe, 7.5)
        cord(tile, arc(p, 10), 8)
    return tile


def ribbons():
    tile = Tile(SHADE)
    for x in range(0, SIZE, 64):
        for y in range(0, SIZE, 48):
            p = complex(x, y+24)
            for dx in (-1, 1):
                cord(tile, [p+dx*(8-6j), p+dx*(20-12j)], 3)
                cord(tile, [p+dx*(8+6j), p+dx*(20+12j)], 3)
            cord(tile, arc(p, 10), 4.5)
        for sign in (-1, 1):
            tape = [complex(x+sign*30*sin(tau*y/96), y) for y in range(SIZE+1)]
            tile.stroke(tape, (79, 0, 104), 15)
            for y in range(0, SIZE, 4):
                tile.stroke([tape[y]-7, tape[y+2]+7], GLOSS, 1.6)
            for side in (-1, 1):
                cord(tile, [p+6*side for p in tape], 3.1)
    return tile


DESIGNS = (madeira, vines, scallops, wheels, tulle, needle, guipure, ribbons)

"""Woven stripes, district checks and heavy knitted stitches."""

from math import sin, tau

from PIL import Image

from drawing import DUSK, GOLD, HALF, THREAD, grid, leaf, star
from tile import PLAIN, SIZE, Tile


def stripes(bands, slant=0):
    tile = Tile()
    for y, width, ink in bands:
        tile.fill([1j*y, SIZE+1j*(y+slant), SIZE+1j*(y+width+slant), 1j*(y+width)], ink)
    return tile


def breton():
    return stripes(((0, 19, THREAD), (48, 19, THREAD), (96, 19, THREAD), (144, 19, THREAD)))


def rugby():
    return stripes(((0, 79, THREAD), (85, 6, GOLD), (179, 6, GOLD)))


def doubles():
    return stripes(((18, 8, THREAD), (33, 5, THREAD), (114, 8, GOLD), (129, 5, THREAD)))


def diagonal():
    return stripes(((0, 29, THREAD), (36, 7, GOLD), (95, 29, THREAD), (131, 7, GOLD)), -SIZE)


def check(bands):
    cloth = stripes(bands)
    crossing = cloth.image.transpose(Image.Transpose.TRANSPOSE)
    cloth.image = Image.blend(cloth.image, crossing, .5)
    return cloth


def windowpane():
    tile = Tile()
    for p in (12, 108):
        for direction in (1, 1j):
            tile.stroke([p*direction, p*direction+SIZE*(1+1j-direction)], THREAD, 5)
    return tile


def glen():
    bands = [(k+i*9, 4, THREAD) for k in (0, 87) for i in range(5)]
    return check(bands + [(57, 4, GOLD), (151, 7, THREAD), (168, 7, THREAD)])


def houndstooth():
    """A two-over-two twill with alternating groups of four dark and four light yarns."""
    tile = Tile()
    step = SIZE//16
    for i in range(16):
        for j in range(16):
            strand = i if (i-j)%4 < 2 else j
            if strand%8 < 4:
                p = complex(i,j)*step
                tile.fill([p,p+step,p+step*(1+1j),p+step*1j], THREAD)
    return tile


def madras():
    return check(((0, 11, THREAD), (17, 5, THREAD), (33, 44, GOLD), (46, 9, DUSK),
                  (101, 34, HALF), (112, 6, THREAD), (152, 6, GOLD), (164, 15, THREAD)))


def buffalo():
    return check(((0, 96, THREAD),))


def cable():
    tile = Tile()
    for x in (0, 96):
        for y in range(-48, SIZE, 48):
            sign = 1 if y%96 else -1
            for side in (-sign, sign):
                path = [x+side*24*sin(tau*(dy-24)/96) + 1j*(dy+y) for dy in range(49)]
                for color, width in ((DUSK, 18), (HALF, 13), ((117, 0, 154), 5)):
                    tile.stroke(path, color, width)
        for y in range(0, SIZE, 24):
            for d in (-1, 1):
                p = x+48+1j*y
                tile.fill(leaf(p, p+20j+11*d, .58), (83, 0, 149))
    return tile


def fair_isle():
    tile = stripes(((6, 6, THREAD), (180, 6, THREAD), (23, 4, GOLD), (165, 4, GOLD)))
    for p in grid(2, 1):
        for side in (-1, 1):
            tile.fill(star(p+side*61j, 11, 4, .63), GOLD)
        tile.fill(star(p, 44, 8, .51), THREAD)
        tile.fill(star(p, 20, 8, .58), PLAIN)
        tile.dot(p, 6, GOLD)
    return tile


def basket():
    tile = Tile(DUSK)
    for i in range(4):
        for j in range(4):
            p = 48*(i+1j*j)
            direction = 1j if (i+j)%2 else 1
            for d in (-12, 0, 12):
                center = p+d*direction
                tile.stroke([center-43j*direction, center+43j*direction], HALF, 10)
                tile.stroke([center-39j*direction, center+39j*direction], (147, 0, 142), 4)
    return tile


def chevron():
    tile = Tile()
    for i in range(4):
        y = 48*i
        points = [complex(k*48, y+28*(k%2)) for k in range(5)]
        tile.stroke(points, GOLD if i == 1 else THREAD, 16)
        tile.stroke([z+17j for z in points], HALF, 4)
    return tile


DESIGNS = (breton, rugby, doubles, diagonal, windowpane, glen, houndstooth, madras, buffalo,
           cable, fair_isle, basket, chevron)

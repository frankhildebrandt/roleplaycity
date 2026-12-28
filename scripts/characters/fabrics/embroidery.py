"""Seven lace repeats with independent grounds, stitch directions and edge treatments."""

from cmath import rect
from math import sin, tau

from drawing import arc, conch, grid, leaf, star
from lace import CORD, GLOSS, SHADE, cord, net, sprig
from tile import SIZE, Tile, curve


def roses():
    tile = Tile()
    net(tile)
    for p in grid(2, 2):
        for turn in (0, .5):
            arm = rect(42, tau*(turn+.1))
            sprig(tile, p+arm*.53, arm*.74)
            cord(tile, curve(p+arm, p+arm*(1.9+.08j), p+arm*(1.53-.72j)), 2.4)
        tile.dot(p, 26, SHADE)
        for radius, petals, phase in [(29, 6, 0), (19, 5, .15), (10, 4, .2)]:
            for i in range(petals):
                v = rect(radius, tau*(i/petals + phase))
                a, b = p+v*(.52-.65j), p+v*(.72+.65j)
                shape = curve(a, p+v*1.6, b) + curve(b, p+v*.19, a)
                tile.fill(shape, (69, 0, 115))
                cord(tile, shape, 2.8)
        tile.dot(p, 4, GLOSS)
    return tile


def fans():
    tile = Tile()
    for row in range(4):
        for col in range(2):
            p = col*96 + 48*(row%2) + row*48j
            for i in range(-5, 6):
                tip = p+rect(47, tau*(i/20-.25))
                tile.stroke(leaf(p, tip, .2), CORD, 2)
                tile.dot(tip, 2.4, GLOSS)
            for radius in (12, 38, 45):
                cord(tile, arc(p, radius, .5, .5), 3)
            tile.dot(p, 6, CORD)
            tile.dot(p, 3, SHADE)
    return tile


def lashes():
    tile = Tile()
    for y in range(0, SIZE, 64):
        for shift in (-6, 0, 5):
            cord(tile, [x + 1j*(y+shift+17*sin(tau*x/96)) for x in range(SIZE+1)], 2.8)
        for x in range(0, SIZE, 3):
            p = x + 1j*(y+17*sin(tau*x/96))
            tip = p+complex(10*sin(tau*x/48), 19+7*sin(tau*x/24))
            tile.stroke(curve(p+5j, p+14j, tip), CORD, 1.4)
            tile.dot(tip, 1.1, GLOSS)
        for x in (24, 120):
            sprig(tile, x+1j*(y+9), 12-29j)
            sprig(tile, x+1j*(y+9), -12-29j)
    return tile


def bobbins():
    tile = Tile()
    for p in grid(2, 4):
        for i in range(4):
            arm = rect(48, tau*i/4)
            cord(tile, [p+arm, p+arm*1j], 3)
            tile.stroke([p+arm*.86, p+arm*.86j], GLOSS, 1.4)
            for j in range(1, 5):
                step = arm*j/5
                tile.stroke([p+step, p+arm*1j-step], CORD, 1.1)
            sprig(tile, p+arm*.07, arm*.54)
        tile.dot(p, 7, CORD)
        tile.dot(p, 4, SHADE)
    return tile


def ivy():
    tile = Tile()
    net(tile)
    for x in (48, 144):
        path = [complex(x+16*sin(tau*y/96), y) for y in range(SIZE+1)]
        cord(tile, path, 4)
        for y in range(0, SIZE, 48):
            p = path[y]
            side = 1 if y%96 else -1
            q = p+complex(17*side, -8)
            cord(tile, [p, q], 2.2)
            for d in (-1, 0, 1):
                sprig(tile, q, rect(36 if d == 0 else 24, tau*(d*.15-.16 if side>0 else d*.15-.34)))
            tile.dot(q, 4, GLOSS)
            tile.dot(q+6j, 2.3, CORD)
    return tile


def shells():
    tile = Tile()
    for p in grid(2, 4):
        hinge, tips, outline = conch(p, 29)
        tile.fill(outline, (53, 0, 103))
        cord(tile, outline, 2.5)
        for tip in tips:
            cord(tile, [hinge, tip], 2.1)
            tile.dot((hinge+tip)/2, 2.8, GLOSS)
        for r in (3, 10, 15):
            cord(tile, arc(hinge, r, .59, .32), 2)
        for side in (-1, 1):
            start = hinge + side*7
            cord(tile, curve(start, start+side*25+8j, start+side*44-20j), 1.8)
    return tile


def stars():
    tile = Tile()
    for p in grid(2, 2):
        for i in range(8):
            v = rect(43, tau*i/8)
            tile.stroke([p+v*.4, p+v*1.65], CORD, 1.6)
            tile.stroke(leaf(p+v*.3, p+v*1.04, .42), GLOSS, 2)
            tile.dot(p+v, 3.2, CORD)
            tile.dot(p+v, 1.4, GLOSS)
        for size in (32, 23):
            shape = star(p, size, 8)
            cord(tile, shape + shape[:1], 3)
        cord(tile, arc(p, 8), 3.5)
    return tile


DESIGNS = (roses, fans, lashes, bobbins, ivy, shells, stars)

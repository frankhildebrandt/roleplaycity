"""Three spot inks. Zero ink exposes the fabric pattern between the strokes."""

from drawing import box, star
from tile import Tile


CLEAR = (0, 0, 0)
PAPER = (255, 0, 0)
GOLD = (0, 255, 0)
INK = (0, 0, 255)
MID = 96+96j


def plate():
    return Tile(CLEAR)


def badge():
    tile = plate()
    tile.dot(MID, 86, PAPER)
    tile.dot(MID, 81, INK)
    return tile


def sparkle(tile, x, y, radius=9, ink=PAPER):
    tile.fill(star(complex(x, y), radius, 4, .26), ink)


def rounded(tile, x, y, w, h, radius, color):
    tile.fill(box(x+radius, y, w-2*radius, h), color)
    tile.fill(box(x, y+radius, w, h-2*radius), color)
    for i in (x+radius, x+w-radius):
        for j in (y+radius, y+h-radius):
            tile.dot(complex(i, j), radius, color)


def sky(tile, p, radius):
    tile.dot(p, radius, GOLD)
    for i in range(5):
        h = .07+.021*i
        tile.fill(box(p.real-radius, p.imag + radius*(1-(5-i)*.212),
                      radius*2, radius*h), CLEAR)


def crescent(tile, p, r):
    tile.dot(p, r, PAPER)
    tile.dot(p+r*(.29-.22j), r*.84, INK)

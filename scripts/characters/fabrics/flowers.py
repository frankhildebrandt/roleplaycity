"""Two botanical prints. The third ink is reserved for leaves on these two tiles."""

from cmath import rect
from math import tau
from random import Random

from tile import Tile, curve


THREAD = (237, 0, 0)
PETAL = (0, 244, 0)
LEAF = (0, 0, 232)
GROUND = (0, 0, 0)


def leaf(tile, start, tip):
    mid = start + tip*.53
    tile.fill(curve(start, mid + tip*.43j, start+tip) + curve(start+tip, mid - tip*.31j, start), LEAF)
    tile.stroke([start, mid+tip*.15], (54, 0, 70), 1.1)


def daisy(tile, center, size, angle, color=THREAD):
    for i in range(8):
        v = rect(size, angle + tau*i/8)
        edge = center + v
        tile.fill(curve(center, center+v*(.8+.66j), edge, 9)
                  + curve(edge, center+v*(.69-.35j), center, 9), color)
    tile.dot(center, size*.29, PETAL if color == THREAD else THREAD)
    tile.dot(center - .75j, size*.1, GROUND)


def meadow():
    tile = Tile(GROUND)
    rng = Random(21)
    for row in range(4):
        for col in range(4):
            root = 48*col + 24*(row % 2) + 1j*(row*48+19)
            center = root + rng.uniform(-12, 12) + 1j*rng.uniform(-8, 8)
            direction = rect(1, rng.uniform(-1.5, 1.5))
            stem = center + direction*21j
            tile.stroke(curve(center, center+direction*(5+12j), stem), LEAF, 1.2)
            leaf(tile, stem, direction*(13-9j))
            leaf(tile, stem-direction*5j, direction*(-9-5j))
            daisy(tile, center, rng.uniform(9, 15), rng.random(), PETAL if (row+col)%3 == 0 else THREAD)
            bud = root + 23+17j
            for step in (0, 4j-4, 5j+2):
                tile.dot(bud+step, 1.6, PETAL)
    return tile


def poppy(tile, center, size, angle):
    """Fan the outer petals, fold each lip and draw the centre last."""
    for i in range(6):
        v = rect(size, angle + tau*i/6)
        edge = center + v
        a = curve(center, edge+v*.87j, edge+v*.28j)
        lip = curve(a[-1], edge+v*(.17+.13j), edge)
        lip += curve(edge, edge+v*(.17-.19j), edge-v*.31j)
        b = curve(lip[-1], center+v*(.62-.63j), center)
        tile.fill(a + lip + b, PETAL if i % 2 else (27, 201, 0))
        tile.stroke(lip, (96, 142, 0), 1.2)
        for side in (-1, 0, 1):
            tile.stroke([center+v*.14, center+v*(.76+side*.23j)], (26, 126, 0), 1.1)
    tile.dot(center, size*.24, GROUND)
    for i in range(14):
        v = rect(size*.31, i*tau/14)
        tile.stroke([center+v*.5, center+v], THREAD)
        tile.dot(center+v, 1.3, THREAD)
    tile.dot(center, size*.105, (94, 140, 0))


def vines():
    """Twine two climbing stems through the repeat, then print the flowers over the leaves."""
    tile = Tile(GROUND)
    blooms = [(40+34j, 1), (136+130j, -1)]
    for center, direction in blooms:
        stem = curve(center, center+direction*(42-48j), center+direction*(4-96j))
        stem += curve(stem[-1], center-direction*(34+144j), center-direction*192j)
        tile.stroke(stem, LEAF, 3.2)
        for index, dx in [(8, -31), (12, -38), (16, 22), (21, -28), (26, 32), (33, -29)]:
            leaf(tile, stem[index], direction*(dx-17j))
        bud = center + direction*(50-40j)
        tile.stroke(curve(stem[12], bud+direction*(5-28j), bud), LEAF, 1.7)
        daisy(tile, bud, 13, .3)
        for offset in (15-11j, 6-20j, 14-22j):
            tile.dot(bud+direction*offset, 2.2, THREAD)
    for center, direction in blooms:
        poppy(tile, center, 28+direction*3, direction*.27)
    return tile

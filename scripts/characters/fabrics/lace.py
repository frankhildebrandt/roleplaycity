"""Opaque lace with a knotted ground, outlined satin stitches and scalloped picots."""

from cmath import rect
from math import sin, tau

from tile import SIZE, Tile, curve


CORD = (161, 0, 136)
GLOSS = (63, 160, 143)
SHADE = (0, 0, 80)


def cord(tile, points, width=3):
    """Lift the thread off its dyed lining with a narrow contact shadow."""
    tile.stroke([z+.9j for z in points], SHADE, width+1)
    tile.stroke(points, CORD, width)
    tile.stroke([z-.55j for z in points], GLOSS, width*.32)


def sprig(tile, start, tip):
    """An almond-shaped leaf in slanted satin stitches."""
    edge = curve(start, start+tip*(.65+.43j), start+tip, 12)
    back = curve(start, start+tip*(.45-.43j), start+tip, 12)
    tile.fill(edge+back[::-1], (72, 0, 113))
    for a, b in zip(edge[:-2], back[2:]):
        tile.stroke([a, b], CORD, 1)
    cord(tile, edge+back[::-1], 2.2)
    tile.stroke([start, start+tip*.84], GLOSS, 1.4)


def rosette(tile, center, size):
    for i in range(8):
        v = rect(size, (i+.5)*tau/8)
        edge = curve(center+v*.16, center+v*(.94+.54j), center+v)
        edge += curve(edge[-1], center+v*(.95-.54j), center+v*.16)
        tile.fill(edge, (60, 0, 100))
        cord(tile, edge, 2.8)
        for skew in (-.11, 0, .11):
            tile.stroke([center+v*.26, center+v*(.73+skew*1j)], CORD, 1.1)
        tile.dot(center+v*.71, 1.65, GLOSS)
        gap = rect(size, i*tau/8)
        cord(tile, [center+gap*.56, center+gap*.91], 1.35)
        tile.dot(center+gap*.92, 1.6, CORD)
    tile.dot(center, size*.29, SHADE)
    for i in range(10):
        tile.dot(center+rect(size*.22, i*tau/10), size*.086, GLOSS)
    tile.dot(center, size*.105, CORD)


def net(tile):
    for x in range(0, SIZE, 16):
        for direction in (-1, 1):
            tile.stroke([x, x+192*(direction+1j)], (52, 0, 121), 1.2)
    for y in range(0, SIZE, 8):
        for x in range(y%16, SIZE, 16):
            tile.dot(x+1j*y, 1.45, (89, 0, 124))


def scallop(tile, origin, hem=False):
    """One fan from valley to valley with an eyelet in each section."""
    depth = 60 if hem else 39
    edge = [origin + x + depth*1j*sin(x*tau/384) for x in range(SIZE+1)]
    if hem:
        tile.fill(edge + [192+191.75j, 191.75j], (0, 0, 117))
    inside = [z-16j for z in edge]
    for i in range(8, SIZE, 16):
        crown = edge[i]+7j
        cord(tile, curve(edge[i-8], crown+8j, edge[i+8]), 2.3)
        tile.dot(crown+1j, 1.9, GLOSS)
        tile.dot(edge[i]-8j, 6, CORD)
        tile.dot(edge[i]-8j, 3.2, SHADE)
        tile.stroke([edge[i-8], inside[i-8]], CORD, 2)
    cord(tile, edge, 4)
    cord(tile, inside, 3)
    for sign in (-1, 1):
        hub = origin+96+(depth-24)*1j
        stem = curve(hub, hub+sign*74-1j, hub+sign*83-62j)
        cord(tile, stem)
        for i in (6, 12, 17):
            sprig(tile, stem[i], sign*13-(30 if hem else 19)*1j)
        if hem:
            reach = hub+58*sign-78j
            cord(tile, curve(stem[10], reach-22*sign+9j, reach), 2)
            sprig(tile, reach, sign*12-18j)
            sprig(tile, reach+4j, -sign*13-12j)
    rosette(tile, origin+96+(depth-51)*1j, 37 if hem else 29)


def allover():
    tile = Tile((0, 0, 111))
    net(tile)
    scallop(tile, 48j)
    scallop(tile, -96+144j)
    return tile


def border():
    tile = Tile((0, 0, 111))
    net(tile)
    scallop(tile, 118j, hem=True)
    for y in (5, 23):
        cord(tile, [192+1j*y, 1j*y], 5)
    for x in range(0, SIZE, 12):
        tile.stroke([x+5j, x+6+22j, x+12+5j], CORD, 3)
        tile.dot(x+14j, 2, GLOSS)
    for x in (0, 48, 96, 144):
        anchor = x+24j
        cord(tile, [anchor, anchor+26j], 1.6)
        for dx in (-9, 9):
            sprig(tile, anchor+3j, dx+16j)
        tile.dot(anchor+26j, 4, GLOSS)
    return tile

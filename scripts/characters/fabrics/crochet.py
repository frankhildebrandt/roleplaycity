"""Looped cotton yarn on an opaque backing. Red lifts a strand, green sinks it."""

from cmath import rect
from math import tau

from drawing import arc, grid, leaf
from tile import SIZE, Tile, curve


BACKING = (0, 94, 98)
DARK = (0, 146, 93)
COTTON = (42, 0, 121)
CREAM = (152, 0, 127)


def yarn(tile, path, width=4, color=COTTON):
    """Set one glossy edge above a soft shadow where the hook pulled the yarn through."""
    tile.stroke([z+.9j for z in path], DARK, width+1.6)
    tile.stroke(path, color, width)
    tile.stroke([z-.6j for z in path], (color[0]+64, 0, 135), width*.37)


def chain(tile, start, end, links):
    """Hook the loop ends into one another instead of drawing a plain grid."""
    step = (end-start)/links
    for i in range(links):
        p = start + i*step
        yarn(tile, leaf(p-step*.18, p+step*1.12, .48), 2.45)
        tile.stroke([p-step*(.24+.17j), p+step*(.25+.14j)], (89, 0, 130), 2.4)


def net():
    tile = Tile(BACKING)
    for p in grid(4, 6):
        for side in (-1, 1):
            chain(tile, p, p+24*side-32j, 4)
    for p in grid(4, 6):
        yarn(tile, arc(p, 3.2), 3.5, CREAM)
    return tile


def filet():
    tile = Tile(BACKING)
    heart = ("00000000", "01100110", "11111111", "11111111",
             "01111110", "00111100", "00011000", "00000000")
    for row in range(16):
        for col in range(16):
            p = 12*complex(col, row)
            yarn(tile, [p, p+12j], 3.2)
            if heart[row%8][col%8] == "1":
                for x in (4, 8):
                    yarn(tile, [p+x+2, p+x-2+12j], 4.1, CREAM)
            yarn(tile, [p, p+6-1j, p+12], 3)
    return tile


def shells():
    tile = Tile(BACKING)
    for p in grid(3, 6):
        for i in range(-4, 5):
            arm = rect(31, tau*(i/17-.25))
            yarn(tile, leaf(p+arm*.14, p+arm, .22), 3.6)
            yarn(tile, [p+arm*(.64-.09j), p+arm*(.6+.1j)], 2.1, CREAM)
        yarn(tile, arc(p, 31, .5, .5), 4, CREAM)
        for i in range(13):
            tip = p+rect(32, tau*(.5+i/24))
            yarn(tile, arc(tip, 2.1), 2.4)
    return tile


def blossoms():
    tile = Tile(BACKING)
    for p in grid(4, 4):
        for i in range(6):
            arm = rect(27, tau*i/6)
            yarn(tile, leaf(p+arm*.14, p+arm, .6), 4)
            tile.stroke([p+arm*.27, p+arm*.74], CREAM, 2.5)
        yarn(tile, arc(p, 6), 5, CREAM)
        for i in range(6):
            tile.dot(p+rect(6, tau*i/6), 1.3, (87, 0, 125))
    return tile


def granny():
    """Work successive rounds of three treble stitches out towards the corners."""
    tile = Tile(BACKING)
    for p in grid(2, 2, False):
        yarn(tile, arc(p, 7), 5, CREAM)
        for radius, color in ((17, COTTON), (30, CREAM), (43, COTTON)):
            for corner in range(4):
                arm = rect(radius, corner*tau/4)
                for k in (-1, 0, 1):
                    hinge = p + arm*(.53+.48j*k)
                    for dx in (-.18, 0, .18):
                        end = p + arm*(1+1j*(.7*k+dx))
                        bend = (hinge+end)*.5 + .12j*arm
                        yarn(tile, curve(hinge, bend, end), 4.1, color)
                for k in (-1, 0, 1):
                    hook = p+arm*(1+.66j*k)
                    yarn(tile, curve(hook-.33j*arm, hook+.15*arm, hook+.33j*arm), 3, color)
                yarn(tile, arc(p+arm*(.91+.91j), 3), 2.5, color)
        for v in (1, 1j):
            chain(tile, p+v*(-48+48j), p+v*(48+48j), 10)
    return tile


def puffs():
    tile = Tile(BACKING)
    for p in grid(6, 8):
        for side in (1, -1):
            yarn(tile, [p, p+16*side-24j], 5)
    for p in grid(6, 8):
        for dx in (-15, 15, -8, 8, 0):
            yarn(tile, curve(p-12j, p+dx, p+12j), 5, CREAM if dx == 0 else COTTON)
        yarn(tile, [p-5-10j, p+5-10j], 3.3)
    return tile


def ripples():
    tile = Tile(BACKING)
    for row in range(12):
        y = 16j*row
        for x in range(0, SIZE, 48):
            rise = 24j if x%96 else -24j
            start = y+x+(0 if x%96 else 24j)
            col = (CREAM, COTTON, (7, 45, 99))[row%3]
            for i in range(6):
                p = start+(48+rise)*(i/6)
                yarn(tile, leaf(p, p+18j, .38), 3.3, col)
            yarn(tile, [start, start+48+rise], 3.6, col)
    return tile


def hairpin():
    tile = Tile(BACKING)
    for y in range(0, SIZE, 48):
        for side in (-1, 1):
            for x in range(0, SIZE, 12):
                p = complex(x, y)
                end = p+complex(18 if x%48 < 24 else -6, 26*side)
                yarn(tile, leaf(p, end, .31), 2.8)
        chain(tile, y*1j, SIZE+y*1j, 16)
        yarn(tile, [y*1j, SIZE+y*1j], 2.4, CREAM)
    return tile


DESIGNS = (net, filet, shells, blossoms, granny, puffs, ripples, hairpin)

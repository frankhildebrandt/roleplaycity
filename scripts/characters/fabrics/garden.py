"""Botanical repeats. As on the old meadow, blue stores leaves instead of relief."""

from cmath import rect
from math import sin, tau

import flowers
from drawing import arc, grid, leaf
from flowers import GROUND, LEAF, PETAL, THREAD
from tile import Tile, curve


def wildrose():
    tile = Tile(GROUND)
    for p in grid(2, 2):
        for i in range(3):
            shoot = rect(54, tau*i/3+.21)
            flowers.leaf(tile, p+shoot*.32, shoot)
        for k in range(5):
            arm = rect(31, tau*k/5)
            edge = arc(p+arm*.61, 17)
            tile.fill(edge, PETAL)
            tile.stroke(edge, (152, 64, 0), 2)
            for sign in (-1, 1):
                tile.stroke(curve(p, p+arm*(.6+.27j*sign), p+arm*.9), (85, 145, 0), 1.7)
        tile.dot(p, 9.5, GROUND)
        for i in range(10):
            tile.dot(p+rect(8, tau*i/10), 1.9, THREAD)
        tile.dot(p, 4, PETAL)
    return tile


def daisies():
    tile = Tile(GROUND)
    for i, p in enumerate(grid(3, 3, False)):
        for k in range(12):
            arm = rect(24, tau*(k/12+i*.1))
            tile.fill(leaf(p, p+arm, .39), THREAD)
        tile.dot(p, 8, PETAL)
        tile.dot(p+31+12j, 2.8, LEAF)
        tile.dot(p+27+20j, 2.5, THREAD)
    return tile


def fern():
    tile = Tile(GROUND)
    for p in grid(2, 2):
        path = curve(p-37+47j, p-8-28j, p+40-48j, 24)
        tile.stroke(path, LEAF, 4)
        for i in range(2, 24, 2):
            length = 11 + 24*sin(tau*i/48)
            for sign in (-1, 1):
                v = rect(length, -1.02+i/72+.99*sign)
                tile.fill(leaf(path[i], path[i]+v, .31), LEAF if sign < 0 else (39, 0, 179))
                tile.stroke([path[i], path[i]+v*.78], (103, 0, 59), 1.3)
    return tile


def hibiscus():
    tile = Tile(GROUND)
    for i, p in enumerate(grid(2, 2)):
        for angle in (.25, .48, .85):
            v = rect(64, angle*tau)
            flowers.leaf(tile, p+v*.14, v)
        for n in range(5):
            arm = rect(37, tau*(n/5+i*.14))
            a, b = p+arm*(.73+.61j), p+arm*(1-.18j)
            border = curve(p, p+arm*(.38+.48j), a)+curve(a, p+arm*(1.34+.42j), b)
            border += curve(b, p+arm*(.63-.77j), p)
            tile.fill(border, PETAL)
            tile.stroke(border, (83, 159, 0), 1.9)
            for side in (-.18, 0, .18):
                tile.stroke(curve(p, p+arm*.39, p+arm*(.74+side*1j)), (114, 55, 0), 2)
        tile.dot(p, 7, GROUND)
        tile.stroke([p, p+15-21j], THREAD, 3.2)
        for j in range(6):
            tile.dot(p+15-21j+rect(4.5, tau*j/6), 2.7, THREAD)
    return tile


DESIGNS = (wildrose, daisies, fern, hibiscus)

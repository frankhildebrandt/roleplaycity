"""Silver silk, scalloped bat wings, lancet tracery and a lunar frieze."""

from cmath import rect
from math import cos, sin, tau

from tile import SIZE, Tile, curve


SILVER = (221, 0, 136)
PEWTER = (116, 0, 120)
JEWEL = (0, 231, 122)
INK = (0, 0, 78)


def star(tile, at, radius, color):
    tile.fill([at+rect(radius*(.27 if i%2 else 1), i*tau/8) for i in range(8)], color)


def web():
    """Share the diamond perimeter between offset hubs so the spokes cross the repeat."""
    tile = Tile()
    for origin, shift in [(0, 8-7j), (96+96j, -11+4j)]:
        hub = origin+shift
        tips = []
        for i in range(16):
            v = rect(1, tau*i/16)
            tip = origin + 96*v/(abs(v.real)+abs(v.imag))
            tips.append(tip)
            tile.stroke([hub, tip], (157, 0, 132), 1.65)
        for i, tip in enumerate(tips):
            for ring, scale in enumerate((.17, .32, .52, .75, .96)):
                a = (tips[i-1]-hub)*scale
                b = (tip-hub)*scale
                thread = curve(hub+a, hub+(a+b)*.395, hub+b)
                tile.stroke(thread, SILVER if ring==4 else PEWTER, 1.8 if ring==4 else 1.3)
                if (3*i+ring)%7 == 0:
                    tile.dot(hub+b, 2.2, SILVER)
        tile.dot(hub, 6, INK)
        star(tile, hub, 9.5, JEWEL)
    return tile


def bat(tile, center, size, angle):
    """Mirror the two wings around the ears before banking the silhouette."""
    axis = rect(size, angle)
    for side in (-1, 1):
        def place(p):
            return center+complex(side*p.real, p.imag)*axis

        anchors = [2-4j, 16-15j, 42-22j, 36+3j, 23+8j, 11+11j, 2+16j]
        controls = [10-17j, 28-14j, 34-13j, 27-3j, 16+1j, 5+6j]
        edge = []
        for a, b, control in zip(anchors, anchors[1:], controls):
            edge += curve(place(a), place(control), place(b), 10)
        tile.fill(edge, SILVER)
        for end in (36+3j, 23+8j, 11+11j):
            tile.stroke(curve(place(16-14j), place(10-4j), place(end)), PEWTER, 1.3)
    tile.fill([center+axis*z for z in (-5-13j, -1-8j, 1-8j, 5-13j, 4+4j, 18j, -4+4j)], SILVER)
    tile.dot(center-3j*axis, 1.9, JEWEL)


def bats():
    tile = Tile()
    for y, shift, angle in [(29, 0, -.17), (93, 32, .24), (157, 64, .04)]:
        for x in (0, 96):
            center = x+shift+y*1j
            bat(tile, center, .91 if x else .77, angle if x else -angle)
            star(tile, center+47-9j, 5.3, PEWTER)
            star(tile, center+23+22j, 3.2, JEWEL)
    return tile


def arch(tile, peak, width, height, bottom, color, weight):
    for sign in (-1, 1):
        start = peak + sign*width
        vault = curve(peak, start+height*.48j, start+height*1j)
        tile.stroke(vault+[start+bottom*1j], color, weight)


def lancets():
    tile = Tile()
    for x in (0, 96):
        peak = x+9j
        arch(tile, peak, 46, 67, 181, PEWTER, 4)
        arch(tile, peak+8j, 40, 61, 173, SILVER, 2)
        rose = peak+53j
        for r, color in [(20, SILVER), (18, INK)]:
            tile.dot(rose, r, color)
        for i in range(4):
            off = rect(8.7, i*tau/4)
            tile.dot(rose+off, 7.3, PEWTER)
            tile.dot(rose+off, 5, INK)
        star(tile, rose, 10, JEWEL)
        for sign in (-1, 1):
            pane = peak+sign*20+68j
            arch(tile, pane, 20, 33, 113, PEWTER, 3)
            arch(tile, pane+9j, 15, 26, 104, SILVER, 1.7)
            tile.stroke([pane+10j, pane+51j], PEWTER, 1.4)
            star(tile, pane+57j, 10, JEWEL)
            tile.dot(pane+78j, 2, SILVER)
        star(tile, peak+48+10j, 11.5, PEWTER)
        tile.stroke([x-48+190j, x+48+190j], PEWTER, 3)
    return tile


def moons():
    """A full disc flanked by two half-moons and two crescents, with a chain of stars."""
    tile = Tile()
    for row in (0, 1):
        center = 96*row + (46+96*row)*1j
        for step in range(-2, 3):
            at = center + step*(SIZE/5)
            r = 17-abs(step)*2
            path = [at+rect(r, tau*i/64) for i in range(65)]
            tile.stroke(path, PEWTER, 1.2)
            if step == 0:
                tile.dot(at, r, SILVER)
                star(tile, at, 12, JEWEL)
            else:
                side = 1 if step > 0 else -1
                rim = [complex(-side*cos(tau*i/64), sin(tau*i/64))*r for i in range(-16, 17)]
                shadow = [complex(z.real*(.62 if abs(step)==2 else 0), z.imag) for z in rim[::-1]]
                tile.fill([at+z for z in rim+shadow], SILVER)
            tile.stroke([at+19j, at+33j], PEWTER, 1.4)
            star(tile, at+43j, 11 if step==0 else 6, SILVER)
            tile.dot(at+19+31j, 1.9, JEWEL)
    return tile

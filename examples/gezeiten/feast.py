"""The furniture of the feast. Long table and bar follow the round deck, so both have its middle as their origin."""

from math import cos, degrees, pi, radians, sin

import greenware as gw
import numpy as np

from flora import Bouquet
from prints import (BRASS, CHAMPAGNE, CREAM, FLAME, GLAZE, INK, LINEN, SHADOW, STONE, ash)
from examples.finish import ThinGlass

GLASS = ThinGlass((.12, .14, .15, .13), .08)
TABLE = {"radius": 6.32, "width": .96, "half": 62}
BAR = {"radius": 6.75, "width": .58, "half": 19}


def around(radius, angle, side=-1):
    """The long table lies on the -X side, the bar on the +X side."""
    return side*radius*cos(angle), radius*sin(angle)


def slab(m, paint, inner, outer, half, bottom, top, side=-1, steps=40, grain=1.0):
    """A bent board with closed ends."""
    n = max(3, steps//(1, 2, 4)[m.lod])
    points, uv, faces = [], [], []
    for i in range(n+1):
        a = radians(-half+2*half*i/n)
        for radius, z in ((inner, bottom), (outer, bottom), (outer, top), (inner, top)):
            points.append((*around(radius, a, side), z))
            uv.append((a*(inner+outer)/2, (radius+z)*grain))
    for i in range(n):
        for k in range(4):
            a, b = 4*i+k, 4*i+(k+1) % 4
            faces += [(a, b, b+4), (a, b+4, a+4)]
    faces += [(0, 2, 1), (0, 3, 2), (4*n, 4*n+1, 4*n+2), (4*n, 4*n+2, 4*n+3)]
    return m.put(paint, gw.mesh(points, faces, uv0=uv, crease_deg=30, orient="outward"))


def fence(m, name, spec, height, side, pieces):
    """Straight boxes follow the bend closely enough for feet and elbows."""
    if not m.fine:
        return
    step = 2*spec["half"]/pieces
    for i in range(pieces):
        a = radians(-spec["half"]+step*(i+.5))
        x, y = around(spec["radius"], a, side)
        length = 2*(spec["radius"]+spec["width"]/2)*sin(radians(step/2))
        m.boxes[f"{name}{i}"] = gw.draw(gw.box(spec["width"], length, height, at=(x, y, height/2), turn=(0, 0, side*degrees(a))))


def coupe(m, at, filled=True):
    """A shallow champagne bowl on a thin stem."""
    x, y, z = at
    sides = 12 if m.fine else 7
    m.put(GLASS, gw.revolve([(.004, .088), (.036, .098), (.046, .122), (.047, .135), (.045, .135), (.043, .122), (.034, .102), (.003, .093)],
                            sides=sides, at=at, crease_deg=50))
    m.put(GLAZE, gw.cylinder(.0035, .088, at=at, sides=5))
    m.put(GLAZE, gw.cylinder(.031, .004, at=at, sides=sides))
    if filled:
        m.put(CHAMPAGNE, gw.cylinder(.04, .006, at=(x, y, z+.113), sides=sides))


def setting(m, radius, angle, inwards):
    """A plate, a folded napkin and a glass in front of one guest."""
    top = .76
    x, y = around(radius, angle)
    m.put(GLAZE, gw.revolve([(0, .002), (.085, .003), (.132, .016), (.135, .019), (.13, .02), (.084, .009), (0, .008)] if m.fine else
                            [(0, .004), (.13, .018), (0, .012)], sides=m.sides(20), at=(x, y, top), crease_deg=50))
    if not m.near:
        return
    m.box(INK, (x, y, top+.022), (.15, .05, .014), 0, (0, 0, -degrees(angle)))
    gx, gy = around(radius+(-.16 if inwards else .16), angle+(.022 if inwards else -.022))
    coupe(m, (gx, gy, top))


def table(m):
    """A single bent board of ash for 32 guests, laid with linen, flowers and candles."""
    r, w, half = TABLE["radius"], TABLE["width"], TABLE["half"]
    slab(m, ash, r-w/2, r+w/2, half, .715, .76)
    slab(m, ash, r-.3, r-.25, half-4, .6, .715)
    slab(m, ash, r+.25, r+.3, half-4, .6, .715)
    slab(m, LINEN, r-.15, r+.15, half+.02, .755, .7625, steps=40)
    for i in range(8):
        a = radians(-half+5+(2*half-10)*i/7)
        for side in (-1, 1):
            foot, head = around(r+side*.36, a), around(r+side*.22, a)
            m.put(ash, gw.loft([[(-.03, -.03), (.03, -.03), (.03, .03), (-.03, .03)], [(-.045, -.045), (.045, -.045), (.045, .045), (-.045, .045)]],
                               path=[(*foot, 0), (*head, .715)], crease_deg=30))
    for count, radius, inwards in ((18, r+.31, True), (14, r-.31, False)):
        for i in range(count):
            setting(m, radius, seat(i, count), inwards)
    flowers = Bouquet(m, 23)
    for i in range(13):
        a = radians(-half+5+(2*half-10)*i/12)
        flowers.posy((*around(r, a), .775), .105, 6, 18)
    for i in range(round(150/(1, 3, 12)[m.lod])):
        a = radians(-half+4+(2*half-8)*flowers.chance.random())
        x, y = around(r+flowers.chance.uniform(-.06, .06), a)
        flowers.leaf((x, y, .77), (sin(a)*(1 if i % 2 else -1), cos(a)*(1 if i % 2 else -1), .18), .1)
    flowers.bind()
    for i in range(12):
        a = radians(-half+10+(2*half-20)*i/11)
        x, y = around(r+.075*(1 if i % 2 else -1), a)
        height = .2+.06*(i % 3)
        m.disc(BRASS, (x, y, .772), .035, .02, sides=12)
        m.disc(CREAM, (x, y, .78+height/2), .011, height, sides=7)
        m.oval(FLAME, (x, y, .795+height), (.008, .008, .02), sides=5)
    fence(m, "table", TABLE, .76, -1, 10)


def seat(i, count, half=TABLE["half"]-3.5):
    """The angle of a place at the table. The Lua plan uses the same rule for the chairs."""
    return radians(-half+2*half*i/(count-1))


def pyramid(m, at):
    """Twenty coupes in four storeys."""
    x, y, z = at
    for level, n in enumerate((4, 3, 2, 1)):
        for i in range(n):
            for j in range(n-i):
                u, v = (j+(i-n+1)/2)*.097, (i-(n-1)/3)*.084
                coupe(m, (x+u, y+v, z+.136*level))


def bar(m):
    """Fluted ash below a top of pale stone. The staff stand between the bar and the sea of grass."""
    r, w, half = BAR["radius"], BAR["width"], BAR["half"]
    slab(m, STONE, r-w/2, r+w/2, half, 1.03, 1.08, 1, 24)
    slab(m, SHADOW, r-.2, r+.2, half-1, 0, .1, 1, 24)
    slab(m, ash, r-.23, r+.16, half-.7, .1, 1.03, 1, 24)
    if m.near:
        flutes = 74 if m.fine else 30
        for i in range(flutes):
            a = radians(-half+1+(2*half-2)*i/(flutes-1))
            x, y = around(r-.232, a, 1)
            part = m.put(ash, gw.cylinder(.027 if m.fine else .06, .9, at=(x, y, .115), sides=8 if m.fine else 5))
            part.uv0[:] = np.column_stack((part.positions[:, 2], part.positions[:, 0]*.9+i*.37))
        slab(m, BRASS, r-.262, r-.2, half-.6, .985, 1.0, 1, 24)
    pyramid(m, (*around(r, radians(-12), 1), 1.08))
    x, y = around(r+.04, radians(9), 1)
    m.lathe(BRASS, (x, y, 1.08), [(0, 0), (.13, 0), (.2, .1), (.215, .2), (.205, .2), (.18, .1), (.1, .03), (0, .03)], 26)
    for i in range(5):
        a = 2*pi*i/5
        turn = (18*sin(a), 18*cos(a), 0)
        m.lathe(INK, (x+.1*cos(a), y+.1*sin(a), 1.12), [(0, 0), (.041, 0), (.042, .17), (.016, .25), (.015, .3), (0, .3)], 12, turn)
        m.lathe(BRASS, (x+.1*cos(a)+.3*sin(radians(18))*cos(a), y+.1*sin(a)+.3*sin(radians(18))*sin(a), 1.12+.27), [(0, 0), (.018, 0), (.019, .05), (0, .055)], 10, turn)
    flowers = Bouquet(m, 31)
    flowers.posy((*around(r, radians(17), 1), 1.14), .15, 10, 30)
    flowers.posy((*around(r, radians(-18), 1), 1.1), .1, 6, 18)
    flowers.bind()
    fence(m, "bar", BAR, 1.08, 1, 4)


def cake(m):
    """Three ribbed tiers on a round table with linen down to the floor."""
    folds = 22
    n = {0: 88, 1: 44, 2: 14}[m.lod]
    points, faces = [(0, 0, .75)], []
    for z, r, wave in ((.75, .46, 0), (.738, .472, .004), (.4, .49, .02), (.015, .515, .034)):
        for i in range(n):
            a = 2*pi*i/n
            d = r+wave*cos(folds*a)
            points.append((d*cos(a), d*sin(a), z))
    faces += [(0, 1+i, 1+(i+1) % n) for i in range(n)]
    for row in range(3):
        for i in range(n):
            a, b = 1+row*n+i, 1+row*n+(i+1) % n
            faces += [(a, a+n, b), (b, a+n, b+n)]
    m.put(LINEN, gw.mesh(points, faces, crease_deg=60))
    m.disc(ash, (0, 0, .775), .27, .05, sides=30)
    z = .8
    for radius, height in ((.215, .17), (.155, .16), (.098, .15)):
        waves = 7 if m.fine else 1
        side = [(radius-.005*(i % 2), .004+(height-.02)*i/(2*waves)) for i in range(2*waves+1)]
        m.lathe(CREAM, (0, 0, z), [(0, 0), *side, (radius-.014, height), (0, height)], 32)
        z += height
    flowers = Bouquet(m, 3)
    flowers.posy((0, 0, z+.01), .1, 8, 22)
    flowers.posy((.15, -.14, .99), .1, 6, 20, (.5, -.7, .5))
    flowers.posy((-.12, -.1, 1.14), .075, 5, 14, (-.6, -.6, .5))
    flowers.posy((-.24, -.2, .81), .1, 6, 18, (-.5, -.6, .6))
    flowers.bind()
    m.solid("cake", (0, 0, .6), (.86, .86, 1.2))

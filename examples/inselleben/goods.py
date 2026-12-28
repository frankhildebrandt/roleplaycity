"""Fresh produce in tilted wooden trays and four varieties of cut flowers."""

from functools import cache
from math import cos, sin, tau
from random import Random

import greenware as gw
import numpy as np
from greenware.geom import profile_circle
from PIL import Image, ImageColor, ImageDraw

from examples.mode.salon.forms import Display
from examples.tontechnik.finishes import mount
from .finishes import BRASS, CEDAR, CREAM, HONEY, OAK, SEA, SILVER, TEAL, ZINC, wood
from .flowers import BLUSH, CORAL, LILAC, PINK, RED, SUN, WHITE, bloom, leaf
from .market_art import PRODUCE

PETALS = ((PINK, BLUSH, RED), (SUN, SUN, WHITE), (CORAL, WHITE, PINK), (LILAC, WHITE, LILAC))


def pail(m, x, height, paint):
    shape = [(.101, 0), (.107, .024), (.144, height-.025), (.15, height-.019),
             (.15, height), (.138, height), (.134, height-.026)]
    m.lathe(paint, (x, -.371, .815), shape, 20)
    top = .815+height
    m.disc("#293E33", (x, -.371, top-.024), .135, .006, sides=18)
    if m.fine:
        m.disc(BRASS, (x, -.371, top-.046), .143, .01, sides=20)
        m.disc(CREAM, (x, -.371, .858), .114, .012, sides=20)
        for s in (-1, 1):
            m.disc(BRASS, (x+s*.141, -.371, top-.06), .015, .018, "+x", 10)
        m.rail(ZINC, [(x+.152*cos(tau*j/24), -.371-.155*sin(tau*j/24),
                       top-.06-.097*sin(tau*j/24)) for j in range(13)], .005, sides=5)


def bouquets(m):
    rng = Random(21)
    for i, height in enumerate((.288, .352, .236, .314)):
        x = (i-1.5)*.505
        top = .815+height
        paint = (ZINC, SEA, "#BF5A3A", SILVER)[i]
        if not m.near:
            m.box(paint, (x, -.371, .815+height*.5), (.243, .257, height))
            m.oval(PETALS[i][0][2], (x, -.371, top+.103), (.235, .204, .193), sides=6)
            continue
        pail(m, x, height, paint)
        n = 15 if m.fine else 8
        for j in range(n):
            angle = 2.4*j+i
            c, s = cos(angle), sin(angle)
            spread = (j/n)**.5
            z = top + .34 - spread*.17 + rng.uniform(-.041, .043)
            head = np.array([x+.207*spread*c, -.371+.197*spread*s, z])
            base = np.array([x+.054*c, -.371+.054*s, top-.037])
            axis = (.92*spread*c, .92*spread*s-.19, 1-spread*.45)
            m.put("#51813E", gw.sweep(profile_circle(.0049, sides=3), [base, head]))
            bloom(m, head, axis, rng.uniform(.049, .074), rng.choice(PETALS[i]), angle)
            if m.fine:
                for step in (.38, .68):
                    point = (1-step)*base + step*head
                    leaf(m, point, angle+step, (c, s, .73), rng.uniform(.135, .2), j%3)
            else:
                leaf(m, .53*base+.47*head, angle, axis, .197, j%3)


def tray(m):
    m.box(CEDAR, (0, 0, .016), (.479, .526, .032), .005)
    for sign in (-1, 1):
        m.box(wood(OAK), (sign*.224, 0, .071), (.025, .484, .096), .004)
        for z in (.047, .099):
            m.box(wood(HONEY), (0, sign*.25, z), (.474, .02, .042), .003)
            if m.fine:
                for x in (-.22, .22):
                    m.disc(CEDAR, (x, sign*.261, z), .005, .006, "+y", 6)


@cache
def skin(index):
    """Add a sun blush, fine flecks and a shaded underside to the fresh fruit."""
    y, x = np.indices((56, 86))
    colour = np.array(ImageColor.getrgb(PRODUCE[index][2]))
    tint = ((33, 72, -2), (25, 4, -12), (0, -72, 12), (46, 28, 54))[index]
    blush = (.5+.5*np.cos(x*tau/85))**2 * np.sin(y*.049)
    rgb = colour*(.70+.39*np.sin(y*.041))[..., None] + blush[..., None]*tint
    rgb += 20*(np.sin(16*np.sin(x*5.31+y*7.42)+x*y)> .997)[..., None]
    return Image.fromarray(rgb.clip(0, 255).astype("uint8"))


def fruit(m, index, at, size, rng):
    shapes = (
        [(0, .14), (.75, 0), (1, .94), (.79, 1.77), (.50, 1.91), (0, 1.58)],
        [(0, 0), (.77, .12), (1, .86), (.59, 1.62), (.36, 2.28), (0, 2.34)],
        [(0, 0), (.74, .19), (1, .87), (.78, 1.64), (0, 1.84)],
        [(0, 0), (.76, .23), (.87, 1.13), (.67, 1.88), (0, 2.06)],
    )
    tilt = rng.uniform(-11, 11)
    profile = [(size*r, size*z) for r, z in shapes[index]]
    m.put(skin(index), gw.revolve(profile, sides=8, crease_deg=77, at=at, turn=(0, tilt, 0)))
    if rng.random() < .46:
        z = size*shapes[index][-1][1]
        point = np.array(at) + (z*sin(tilt*tau/360), 0, z-.004)
        m.put(CEDAR, gw.sweep(profile_circle(.0024, sides=3), [point, point+(.007, 0, .024)]))
        if rng.random() < .58:
            leaf(m, point+(.009, 0, .013), rng.uniform(0, tau), (.3, -.35, 1), .063, 1)


@cache
def produce_print(index):
    image = Image.new("RGB", (104, 120), CEDAR)
    d = ImageDraw.Draw(image)
    for j in range(6):
        for i in range(5):
            x, y = 10+i*21, 10+j*20
            d.ellipse((x-11, y-10, x+10, y+10), PRODUCE[index][2])
            d.arc((x-8, y-8, x+6, y+6), 196, 275, CREAM, 2)
            d.ellipse((x, y-7, x+6, y-4), TEAL)
    return image


def harvest(m):
    rng = Random(14)
    for i in range(4):
        x = (i-1.5)*.505
        if not m.near:
            box = m.box(OAK, (x, -.372, .918), (.474, .494, .206))
            m.top(box, produce_print(i))
            continue
        crate = Display(m.lod)
        tray(crate)
        m.box(CEDAR, (x, -.168, .863), (.42, .068, .102), .006)
        if m.fine:
            for tier, (rows, cols) in enumerate(((5, 4), (4, 3))):
                for row in range(rows):
                    for col in range(cols):
                        u = (col-(cols-1)/2)*.099 + rng.uniform(-.007, .007)
                        v = (row-(rows-1)/2)*.094 + rng.uniform(-.004, .004)
                        z = .032+tier*(.077 if i==1 else .064)
                        fruit(crate, i, (u, v, z), rng.uniform(.042, .051), rng)
        else:
            box = crate.box(PRODUCE[i][2], (0, 0, .094), (.422, .473, .128))
            crate.top(box, produce_print(i))
            for j in range(6):
                crate.oval(PRODUCE[i][2], ((j%3-1)*.12, (j//3-.5)*.167, .147),
                           (.069, .074, .059), sides=6)
        mount(m, crate, (x, -.372, .868), tilt=11.5)

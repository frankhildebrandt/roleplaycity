"""Right-hand twill with warp streaks, dye loss, whiskering, torn wefts and repairs."""

from math import tau
from random import Random

import numpy as np

from drawing import arc
from dye import X, Y, cloth, noise
from tile import SIZE, curve


def jeans(wear, shade=0):
    """Expose the pale weft at every fourth crossing under the indigo warp."""
    weft = np.maximum(0, np.cos(tau*(2*X+Y)/8))
    warp = noise(76, 80, 6)
    return cloth(wear + 37*weft + 13*warp, shade + 12*(1-weft),
                 118 + 13*weft + 8*warp + 6*noise(66, 192))


def raw():
    slub = .62*noise(11, 41, 12) + .58*noise(13, 9, 10)
    return jeans(12 + 44*slub, 31 - 34*slub)


def stone():
    wash = 30*noise(23, 8) + 35*noise(53, 28) + 29*noise(17, 91)
    return jeans(62 + wash, 17 - wash*.54)


def salt():
    fleck = noise(41, 96, 116)
    streaks = noise(8, 39, 8)
    pale = np.where(fleck + .44*streaks > .24, 128, 0)
    return jeans(pale, np.where(fleck < -.2, 104, 9))


def acid():
    stain = noise(34, 5) + .56*noise(15, 13) + .32*noise(11, 39) + .23*noise(9, 87)
    return jeans(72 + 126*np.tanh(3*stain), 26 - 78*stain)


def whiskers():
    """Short curved ridges catch the wash while the creases beneath stay dark."""
    wash = 31 + 17*noise(91, 6)
    for x, y, tilt, width in [(6, 19, .2, 63), (15, 32, -.08, 49), (178, 51, -.19, 53),
                              (93, 82, .22, 68), (99, 97, -.14, 54), (85, 121, -.05, 78),
                              (39, 164, .15, 41), (166, 152, -.31, 47)]:
        dx = (X-x+96)%SIZE-96
        dy = (Y-y+tilt*dx-.0019*dx**2+96)%SIZE-96
        fold = 87*np.exp(-(dy/3)**2)-38*np.exp(-((dy-5)/4)**2)
        wash += fold*np.maximum(0, 1-(dx/width)**2)**2
    return jeans(wash, 43-wash*.78)


def distressed():
    tile = jeans(23 + 16*noise(38, 9))
    rng = Random(78)
    for p, width, height in [(28+34j, 40, 9), (114+55j, 21, 4), (158+104j, 51, 13),
                             (68+150j, 38, 6), (50+168j, 19, 3)]:
        for dy in range(-height-4, height+5):
            span = width*(1.3-.73*(dy/height)**2)
            if span > 3:
                start = p+dy*1j-span*rng.uniform(.8, 1.15)
                end = p+dy*1j+span*rng.uniform(.8, 1.15)
                tile.stroke([start, end], (rng.randrange(72, 152), 0, 127), 1.6)
        for dy in range(-height, height+1, 2):
            span = width*(1-.83*(dy/height)**2)*rng.uniform(.76, 1)
            start, end = p+dy*1j-span, p+dy*1j+span
            tile.stroke([start, end], (0, 152, 88), 3.5)
        for dx in range(-width, width, 3):
            edge = height*(1-(dx/width)**2)
            for side in (-1, 1):
                q = p+dx+side*1j*(edge+rng.uniform(-1, 2))
                tile.stroke([q, q+1-1j*side*rng.uniform(1, 6)], (96, 0, 113), 1)
        for dy in range(-height, height+1, 3):
            a, b = p+dy*1j-width, p+dy*1j+width
            tile.stroke(curve(a, p+dy*1j+rng.uniform(-3, 11)*1j, b), (171, 0, 132), 1)
    return tile


def patches():
    tile = jeans(39 + 22*noise(67, 8))
    for p, width, height, tilt, ink in [
        (15+36j, 67, 57, .09, (8, 64, 110)), (103+15j, 58, 39, -.13, (85, 0, 128)),
        (131+108j, 97, 89, .055, (15, 48, 113)), (39+145j, 91, 54, -.08, (76, 0, 121)),
    ]:
        u = (1+tilt*1j)*width*.5
        v = (1j-tilt)*height*.5
        corners = [p-u-v, p+u-v, p+u+v, p-u+v, p-u-v]
        tile.fill(corners, ink)
        for i in range(-9, 10):
            start = p + (u-v)*(i/10)
            step = (u+v)*(1-abs(i)/10)
            tile.stroke([start-step, start+step], (ink[0]+22, ink[1], 127), 1.7)
        tile.stroke(corners, (0, 78, 99), 3)
        for a, b in zip(corners, corners[1:]):
            step = (b-a)/round(abs(b-a)/9)
            for i in range(round(abs(b-a)/9)):
                start = a + i*step + step*(.12+.4j)
                tile.stroke([start, start+step*.59], (174, 0, 131), 1.8)
    return tile


def bleached():
    tile = jeans(8 + 14*noise(14, 6), 41 + 17*noise(36, 10))
    rng = Random(80)
    for _ in range(10):
        p = complex(rng.randrange(SIZE), rng.randrange(SIZE))
        for _ in range(39):
            q = p+complex(rng.gauss(0, 17), rng.gauss(0, 13))
            radius = .6+7*rng.random()**5
            edge = [q + (z-q)*rng.uniform(.68, 1.18) for z in arc(q, radius, steps=14)]
            tile.fill(edge, (rng.randrange(79, 182), 0, 125))
    return tile


DESIGNS = (raw, stone, salt, acid, whiskers, distressed, patches, bleached)

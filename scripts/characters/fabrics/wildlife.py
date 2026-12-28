"""Animal markings with deterministic irregular edges and a periodic warp."""

from cmath import rect
from math import cos, sin, tau
from random import Random

from drawing import GOLD, THREAD, grid
from tile import PLAIN, SIZE, Tile, curve


def dapple(p, w, h, phase, warp):
    points = []
    for n in range(65):
        t = n*tau/64
        r = 1+warp*(sin(3*t+phase)+.63*cos(5*t-phase)+.4*sin(8*t))
        points.append(p + r*complex(w*cos(t), h*sin(t)))
    return points


def leopard():
    tile = Tile()
    rng = Random(21)
    for i, p in enumerate(grid(4, 4)):
        p += rect(7, rng.random()*tau)
        w, h = rng.uniform(11, 18), rng.uniform(10, 16)
        spot = dapple(p, w, h, i, .16)
        tile.fill(spot, GOLD)
        tile.stroke(spot[:23], THREAD, 7)
        tile.stroke(spot[33:57], THREAD, 6)
        tile.dot(p+complex(w+6, 12), 3.8, THREAD)
        if i%3 == 2:
            tile.dot(p-3j, 4.3, PLAIN)
    return tile


def zebra():
    tile = Tile()
    for k in range(6):
        x = k*32
        path, back = [], []
        for y in range(0, SIZE+1, 2):
            t = y*tau/SIZE
            a = x+17*cos(t+k*tau/6)+9*sin(2*t)
            r = 6+2*sin(3*t+k)
            path.append(complex(a-r, y))
            back.append(complex(a+r, y))
        tile.fill(path+back[::-1], THREAD)
        v = back[(k*21)%60]
        tile.fill(curve(v, v+20+9j, v+27+52j)+curve(v+27+52j, v+12+9j, v+10j), THREAD)
    return tile


def tiger():
    tile = Tile()
    for k in range(8):
        sign = 1 if k%2 else -1
        p = complex(0 if sign == 1 else SIZE, k*24)
        tip = p+complex(sign*(101+19*sin(k)), 29*sin(tau*k/4))
        top = curve(p-12j, p+sign*48+19j, tip)
        lower = curve(tip, p+sign*43+35j, p+11j)
        tile.fill(top+lower, THREAD)
        tile.stroke([z-7j for z in top[3:17]], GOLD, 4)
    return tile


def bisect(polygon, q):
    """Clip a spot in local space to the bisector with the neighbouring centre."""
    def side(z):
        return 2*(z.real*q.real + z.imag*q.imag)-abs(q)**2
    result = []
    for a,b in zip(polygon, polygon[1:]+polygon[:1]):
        sa, sb = side(a), side(b)
        if sa < 0:
            result.append(a)
        if (sa < 0) != (sb < 0):
            result.append(a+(b-a)*sa/(sa-sb))
    return result


def giraffe():
    tile = Tile()
    rng = Random(15)
    sites = [p+rect(rng.uniform(3, 18), rng.random()*tau) for p in grid(3, 4)]
    for p in sites:
        cell = [-80-80j, 80-80j, 80+80j, -80+80j]
        for neighbour in sites:
            for x in (-SIZE,0,SIZE):
                for y in (-SIZE,0,SIZE):
                    q = neighbour-p+complex(x,y)
                    if 0 < abs(q) < 144:
                        cell = bisect(cell,q)
        edge = []
        for a,b,c in zip(cell[-1:]+cell[:-1], cell, cell[1:]+cell[:1]):
            edge.extend(curve(b*.83+a*.17,b,b*.83+c*.17,6))
        tile.fill([p+.86*v for v in edge], THREAD)
        tile.stroke([p+.74*v for v in edge[:15]], GOLD, 2.7)
    return tile


def cow():
    tile = Tile()
    for i, p in enumerate(grid(2, 2)):
        tile.fill(dapple(p, 43 if i%2 else 31, 32, i*1.7, .24), THREAD)
        tile.fill(dapple(p+37+42j, 12, 9, i, .18), THREAD)
    return tile


DESIGNS = (leopard, zebra, tiger, giraffe, cow)

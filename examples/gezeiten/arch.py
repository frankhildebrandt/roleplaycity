"""The arch of Tidebound. Two fans of bent ash ribs roll towards each other like waves and meet above the couple."""

from functools import cache
from math import cos, radians, sin

import greenware as gw
import numpy as np

from flora import Bouquet
from prints import BRASS, STONE, ash

# Foot, length, first heading, turn until the tip, how late it turns, ribs, splay per rib and side towards the sea.
FLOOD = (-2.15, 6.5, 112, -212, 1.55, 7, -.05, .14)
EBB = (2.05, 4.25, 74, 196, 1.45, 5, -.055, -.34)
STEPS = 72
DEPTH = .105


@cache
def curve(wave, rib):
    """Roll up the line of one rib. It bends more the nearer it gets to the tip, like a breaking wave."""
    foot, length, heading, turn, late, ribs, splay, y = wave
    lean = rib-(ribs-1)/2
    points = [np.array((foot, y+lean*DEPTH, .18))]
    for i in range(STEPS):
        t = (i+.5)/STEPS
        angle = radians(heading+turn*(1-abs(splay)*(rib if splay > 0 else ribs-1-rib))*t**late)
        points.append(points[-1]+length/STEPS*(1-.018*rib)*np.array((cos(angle), 0, sin(angle))))
    return np.array(points)


def point(wave, t, rib=None):
    """A point on a rib, by default on the middle of the fan."""
    line = curve(wave, (wave[5]-1)//2 if rib is None else rib)
    return line[min(STEPS, round(t*STEPS))]


def outwards(wave, t, rib=None):
    """Square to the rib on the outside of its bend."""
    d = point(wave, min(1, t+.03), rib)-point(wave, max(0, t-.03), rib)
    d = np.array((-d[2], 0, d[0]))*(1 if wave[3] < 0 else -1)
    return d/np.linalg.norm(d)


def rib(m, wave, i):
    """One bent lamella, thinner towards its tip. The print follows the bend."""
    n = (36, 18, 9)[m.lod]
    points, uv, faces = [], [], []
    for j in range(n+1):
        p, out = point(wave, j/n, i), outwards(wave, j/n, i)
        depth, width = .1*(1-.72*j/n), .025*(1-.35*j/n)
        for side, edge in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
            points.append(p+edge*depth*out+np.array((0, side*width, 0)))
            uv.append((wave[1]*j/n, .5+.3*edge+.1*side+.13*i))
    for j in range(n):
        for k in range(4):
            a, b = 4*j+k, 4*j+(k+1) % 4
            faces += [(a, b, b+4), (a, b+4, a+4)]
    faces += [(0, 2, 1), (0, 3, 2), (4*n, 4*n+1, 4*n+2), (4*n, 4*n+2, 4*n+3)]
    m.put(ash, gw.mesh(points, faces, uv0=uv, crease_deg=40, orient="outward"))


def bloom(m, flowers, wave, stretches):
    """Flowers grow thick at the foot, lean towards the guests and thin out towards the tip."""
    chance = flowers.chance
    for start, stop, clusters, size in stretches:
        for i in range(clusters):
            t = start+(stop-start)*(i+.5)/clusters
            out = outwards(wave, t)
            front = i % 4 != 3
            at = point(wave, t, 0 if front else wave[5]-1)+out*chance.uniform(-.06, .08)
            taper = size*(1-.45*i/clusters)
            flowers.posy(at, taper, 8, 22, out*.45+np.array((0, -.9 if front else .9, .1)))


def arch(m):
    for wave in (FLOOD, EBB):
        for i in range(wave[5]):
            rib(m, wave, i)
        m.box(STONE, (wave[0], wave[7], .1), (.62, wave[5]*DEPTH+.24, .2), .02)
    for wave, t in ((FLOOD, .2), (EBB, .25)):
        m.rail(BRASS, [tuple(point(wave, t, i)) for i in range(wave[5])], .011, sides=6)
    flowers = Bouquet(m, 11)
    bloom(m, flowers, FLOOD, ((.03, .6, 21, .31), (.8, .97, 4, .15)))
    bloom(m, flowers, EBB, ((.04, .4, 10, .28),))
    for x, y, lean in ((-2.1, .42, -.34), (-1.75, .45, .06), (-2.35, -.02, -.5), (2.05, .2, .3), (1.75, .1, .02), (2.2, -.3, .42)):
        flowers.plume((x, y, .2), (x+lean, y+.08, 1.75+.2*sin(9*x)), .11)
    for x, y in ((-1.95, -.28), (-1.5, -.1), (1.3, -.62), (1.75, -.68)):
        flowers.posy((x, y, .2), .26, 9, 26, (0, -.5, .8))
    flowers.bind()
    m.solid("flood", (FLOOD[0]-.08, FLOOD[7], .9), (.75, .95, 1.8))
    m.solid("ebb", (EBB[0]+.05, EBB[7], .9), (.7, .75, 1.8))

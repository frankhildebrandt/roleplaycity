"""Roses, eucalyptus and pampas grass, collected into one mesh per colour."""

from collections import defaultdict
from math import cos, pi, sin, tau
from random import Random

import greenware as gw
import numpy as np

from prints import APRICOT, BLUSH, EUCALYPTUS, IVORY, OLIVE, PAMPAS, RUST, SAGE, STEM, WINE

ROSES = (IVORY,)*5 + (BLUSH,)*4 + (APRICOT,)*2 + (RUST, WINE)


def frame(normal):
    """Two axes square to a direction."""
    n = np.array(normal, float)
    n /= np.linalg.norm(n)
    u = np.cross(n, (0, 0, 1) if abs(n[2]) < .9 else (1, 0, 0))
    u /= np.linalg.norm(u)
    return u, np.cross(n, u), n


class Bouquet:
    """Plant first, then bind everything into the model."""

    def __init__(self, m, seed):
        self.m, self.chance = m, Random(seed)
        self.sheets = defaultdict(lambda: ([], []))

    def patch(self, colour, points, faces):
        vertices, indices = self.sheets[colour]
        base = len(vertices)
        vertices.extend(map(tuple, points))
        indices.extend(tuple(base+i for i in face) for face in faces)

    def rose(self, at, normal, radius, colour=None):
        """Three rings of petals close around the heart. From afar a low cup is enough."""
        colour = colour or self.chance.choice(ROSES)
        u, v, n = frame(normal)
        at = np.array(at, float)
        turn = self.chance.uniform(0, tau)
        if not self.m.fine:
            rim = [at+radius*(cos(turn+tau*i/5)*u+sin(turn+tau*i/5)*v) for i in range(5)]
            self.patch(colour, [at+.55*radius*n, at-.4*radius*n, *rim],
                       [f for i in range(5) for f in ((0, 2+i, 2+(i+1) % 5), (1, 2+(i+1) % 5, 2+i))])
            return
        for ring, (count, reach, rise, open_) in enumerate(((5, 1, .12, .42), (4, .68, .42, .2), (3, .36, .58, .05))):
            for i in range(count):
                a = turn+ring*.7+tau*i/count
                half = pi/count*1.25
                points = [at-.25*radius*n]
                for b in (-1, 0, 1):
                    c = a+b*half
                    out = cos(c)*u+sin(c)*v
                    points.append(at+radius*(.62*reach*out+(rise-.1*abs(b))*n))
                    points.append(at+radius*((reach*(.96 if b else 1.08))*out+(rise+.2-open_*.5)*n))
                self.patch(colour, points, [(0, 1, 3), (0, 3, 5), (1, 2, 4), (1, 4, 3), (3, 4, 6), (3, 6, 5)])

    def leaf(self, at, along, length, colour=None):
        """A rounded leaf, folded along its rib."""
        u, v, n = frame(along)
        a = self.chance.uniform(0, tau)
        side, up = cos(a)*u+sin(a)*v, cos(a)*v-sin(a)*u
        at = np.array(at, float)
        middle = at+.5*length*n+.08*length*up
        points = [at, middle+.3*length*side+.1*length*up, at+length*n-.1*length*up, middle-.3*length*side+.1*length*up, middle-.02*length*up]
        faces = [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)] if self.m.fine else [(0, 1, 2), (0, 2, 3)]
        self.patch(colour or self.chance.choice((SAGE, EUCALYPTUS, EUCALYPTUS, OLIVE)), points, faces)

    def plume(self, at, tip, width):
        """Pampas grass: a stem with a feathery head of overlapping tufts."""
        at, tip = np.array(at, float), np.array(tip, float)
        u, v, n = frame(tip-at)
        size = np.linalg.norm(tip-at)
        self.m.rail(STEM, [tuple(at), tuple(at+.55*size*n)], .006, sides=4)
        rows, tufts = ((20, 7), (8, 4), (3, 3))[self.m.lod]
        for i in range(rows):
            t = .45+.5*i/rows
            spread = width*sin(pi*(.16+.78*(t-.45)/.55))
            for j in range(tufts):
                a = i*1.9+tau*j/tufts
                out = cos(a)*u+sin(a)*v
                side = np.cross(n, out)
                base = at+t*size*n
                reach = base+spread*self.chance.uniform(.8, 1.25)*out+size*(.15, .22, .36)[self.m.lod]*n
                broad = spread*(.17, .45, .9)[self.m.lod]
                self.patch(PAMPAS, [base, base+.6*(reach-base)+broad*side, reach, base+.6*(reach-base)-broad*side],
                           [(0, 1, 2), (0, 2, 3)])

    def posy(self, at, radius, roses, leaves, up=(0, 0, 1)):
        """A round bunch whose flowers face away from its heart."""
        u, v, n = frame(up)
        at = np.array(at, float)
        for i in range(round(leaves/(1, 2.5, 8)[self.m.lod])):
            a, h = i*2.39996, self.chance.uniform(-.35, .8)
            out = cos(a)*u+sin(a)*v+h*n
            self.leaf(at+.5*radius*out, out, radius*self.chance.uniform(.7, 1.05)*(1, 1.5, 2.4)[self.m.lod])
        for i in range(max(1, round(roses/(1, 1.6, 4)[self.m.lod]))):
            t = (i+.5)/max(1, round(roses/(1, 1.6, 4)[self.m.lod]))
            a, h = i*2.39996+.4, 1-.95*t
            out = (1-h*h)**.5*(cos(a)*u+sin(a)*v)+h*n
            self.rose(at+.72*radius*out, out, radius*self.chance.uniform(.3, .42)*(1, 1.25, 1.9)[self.m.lod])

    def bind(self):
        for colour, (vertices, faces) in self.sheets.items():
            self.m.put(colour, gw.mesh(vertices, faces, two_sided=True, crease_deg=62))

"""Narrow warehouse and timber party walls. The attic floors are scenery only."""

from examples.cladding import open_box
from masonry import Wall
from roofs import chimney, gable
from surfaces import (BEAM, BRASS, CREAM, DECK, GLASS, HEMP, IRON, MOSS, OAK, OXIDE, PETROL, SAND,
                      SMOKE, STEEL, TAR, ZINC, clinker, driftwood, limewash)


class Front(Wall):
    """Outward-facing bays with painted recesses, sashes and the occasional boarded light."""

    def sash(self, x, low, w, h, frame, seed):
        shade = (SMOKE, GLASS, "#48575A", "#907658", "#334349", "#7E8881")[seed % 6]
        a, b = x-w/2, x+w/2
        top = low+h
        if not self.m.near:
            self.face(shade, a, b, low, top, .113)
            return
        if not self.m.fine:
            self.face(frame, a, b, low, top, .093)
            self.face(shade, a+.09, b-.09, low+.09, top-.09, .119)
            self.face(frame, x-.027, x+.027, low+.08, top-.08, .141)
            self.face(frame, a+.08, b-.08, top-.49, top-.435, .158)
            self.bar(SAND, a-.108, b+.108, low-.094, low, .19, .092)
            return
        self.bar(frame, a, b, low, top, .082, .049)
        self.bar(shade, a+.085, b-.085, low+.085, top-.085, .044, .103)
        self.bar(SAND, a-.108, b+.108, low-.094, low, .19, .092)
        self.bar(frame, x-.027, x+.027, low+.079, top-.079, .032, .139)
        self.bar(frame, a+.074, b-.074, top-.491, top-.435, .044, .144)
        self.bar(BEAM, a-.132, b+.132, top, top+.117, .147, .075)
        if seed % 9 == 0:
            for i in range(3):
                self.bar((OAK, BEAM, DECK)[i], a-.052, b+.052, low+.16+.215*i,
                         low+.339+.215*i, .066, .18)
        else:
            self.bar(frame, a+.073, b-.073, low+.555, low+.595, .032, .144)
            self.bar(HEMP, a+.098, b-.098, top-.162, top-.093, .015, .121)

    def hatch(self, x, width, base, height, paint):
        a, b = x-width/2, x+width/2
        self.bar(IRON, a-.109, b+.109, base, base+height+.118, .084, .049)
        self.bar(paint, a, b, base+.012, base+height, .046, .114)
        if self.m.near:
            for z in (base+.212, base+height-.37):
                self.bar(BEAM, a+.032, b-.032, z, z+.135, .057, .157)
            self.bar(IRON, x-.029, x+.029, base+.02, base+height-.02, .08, .177)
        if self.m.fine:
            for k in (-3, -2, -1, 1, 2, 3):
                u = x+width*k/8
                self.bar(OAK, u-.014, u+.014, base+.018, base+height-.018, .014, .137)
            self.bar(BRASS, x-.24, x+.24, base+1, base+1.092, .068, .252)


def block(m, w, d, h, paint):
    m.solid("masonry", (0, 0, h/2), (w, d, h))
    m.put(TAR, open_box((w, d, h), "-x", "+x", "-y", "+y", "-z", at=(0, 0, h/2)))
    fronts = []
    for side in (-1, 1):
        for x, y, width in ((None, side*d/2, w), (side*w/2, None, d)):
            wall = Front(m, h, x=x, y=y, outside=side)
            wall.face(paint, -width/2, width/2, .37, h, 0)
            wall.bar(STEEL, -width/2, width/2, 0, .37, .08, .04)
            if m.near:
                wall.bar(SAND, .03-width/2, width/2-.03, .37, .445, .13, .06)
            fronts.append(wall)
    return fronts


def kontor(m):
    h = 8.82
    front, west, rear, east = block(m, 9.4, 7.3, h, clinker)
    gable(m, -4.7, 4.7, -3.65, 3.65, h, 2.98, clinker, BEAM, STEEL)
    chimney(m, 2.73, 1.94, h+.57, 2.27)
    for i, facade in enumerate((front, rear)):
        for j in range(3):
            base = .79+2.76*j
            for k, x in enumerate((-3.05, 0, 3.05)):
                if i == 0 and k == 1:
                    facade.hatch(x, 1.905, base-.713 if not j else base-.369, 2.341, MOSS)
                else:
                    facade.sash(x, base, 1.414, 1.774, CREAM, i+4*j+2*k)
            if m.near:
                facade.bar(BEAM, -4.683, 4.683, base+1.99, base+2.076, .105, .055)
        if m.near:
            for x in (-4.414, -1.533, 1.533, 4.414):
                facade.bar(OXIDE, x-.147, x+.147, .455, h-.04, .194, .073)
        if m.fine:
            for x in (-4.143, 4.143):
                facade.bar(IRON, x-.047, x+.047, .147, h+.04, .102, .181)
                for z in (1, 3.19, 5.78, 8.34):
                    facade.bar(ZINC, x-.067, x+.067, z, z+.081, .134, .183)
    for i, side in enumerate((west, east)):
        for j in range(3):
            for k, x in enumerate((-2.21, 0, 2.21)):
                side.sash(x, .92+2.73*j, 1.09, 1.6, OAK, i+j+3*k+6)
    for i in range(5):
        edge = 4.72-i*.935
        z = h+i*.623
        front.bar(OXIDE, -edge, edge, z, z+.623, .328, .212)
        front.bar(SAND, -edge-.05, edge+.05, z+.54, z+.624, .428, .231)
    if m.near:
        Front(m, h, y=-4.096).hatch(0, 1.31, h+.036, 1.64, OAK)
        m.box(BEAM, (0, -4.41, h+1.9), (.225, 1.652, .19))
        m.disc(BRASS, (0, -5.022, h+1.714), .19, .13, "+x")
        m.rail(TAR, [(0, -5.17, h+1.74), (0, -5.17, h+.26),
                     (0, -4.84, h+.26), (0, -4.84, h+1.74)], .026, .16)


def giebel(m):
    h = 6.42
    front, west, rear, east = block(m, 8.4, 6.6, h, limewash)
    gable(m, -4.2, 4.2, -3.3, 3.3, h, 3.25, limewash, PETROL)
    chimney(m, -1.79, 1.54, h+1.55, 1.95)
    for i, wall in enumerate((front, rear, west, east)):
        width = 4.2 if i < 2 else 3.3
        wall.bar(BEAM, -width+.042, width-.042, 3.1, 3.31, .144, .043)
        wall.bar(BEAM, -width+.042, width-.042, 6.07, 6.24, .144, .043)
        for side in (-1, 1):
            x = side*(width-.125)
            wall.bar(BEAM, x-.081, x+.081, .47, h-.08, .126, .105)
        for k, x in enumerate((-2.67, 0, 2.67) if i < 2 else (-1.542, 1.542)):
            wall.sash(x, 3.946, 1.32, 1.66, CREAM, 3*i+k+1)
            if i == 0 and k == 1:
                wall.hatch(x, 1.53, .05, 2.6, PETROL)
            elif i != 1 or k != 1:
                wall.sash(x, .94, 1.38, 1.66, PETROL, 4*i+k+3)
            if m.near:
                for sign in (-1, 1):
                    u = x+sign*.969
                    wall.bar(MOSS, u-.167, u+.167, 3.937, 5.605, .067, .055)
                    if m.fine:
                        for z in (4.11, 5.34):
                            wall.bar(IRON, u-.182, u+.182, z, z+.052, .044, .105)
        if i < 2:
            wall.sash(0, 6.93, 1.13, 1.48, PETROL, i+3)
            if m.near:
                for x in (-2.47, -1.31, 1.31, 2.47):
                    wall.bar(BEAM, x-.073, x+.073, 6.236, 9.59-.775*abs(x), .082, .048)
                for x in (-1.518, 1.518):
                    wall.bar(BEAM, x-.066, x+.066, .451, 6.067, .145, .099)


def remise(m):
    h = 3.45
    front, west, rear, east = block(m, 6, 4.8, h, driftwood)
    gable(m, -3, 3, -2.4, 2.4, h, 1.08, driftwood, TAR, STEEL)
    front.hatch(-.794, 3.31, .04, 2.88, PETROL)
    front.sash(1.776, 1.18, 1.22, 1.28, SAND, 3)
    rear.sash(-1.493, 1.41, 1.78, 1.33, OAK, 9)
    for i, side in enumerate((west, east)):
        side.sash(-.817, 1.71, 1.694, .938, CREAM, i+1)
    if m.near:
        for x in (-2.86, 2.86):
            front.bar(BEAM, x-.082, x+.082, .012, h-.025, .186, .094)
            rear.bar(BEAM, x-.082, x+.082, .012, h-.025, .186, .094)
        m.box(IRON, (-.79, -2.697, 3.102), (3.848, .605, .126))
    if m.fine:
        for x in (-2.244, .658):
            m.rail(TAR, [(x, -2.447, 2.738), (x, -2.915, 3.112)], .028)

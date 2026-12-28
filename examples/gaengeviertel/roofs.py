"""Long ridges, split gables and the north-light roof over the tinsmith's bench."""

from math import hypot

import greenware as gw

from surfaces import BEAM, CREAM, GLASS, IRON, OXIDE, SAND, STEEL, TAR, ZINC, pantiles


def quad(m, paint, points, tiles=(1, 1)):
    u, v = tiles
    m.put(paint, gw.mesh(points, [(0, 1, 2), (0, 2, 3)], uv0=[(0, v), (u, v), (u, 0), (0, 0)]))


def end_wall(m, paint, points, start, end):
    """Cap a triangular gable independently of the eaves and attic lights."""
    for y, face in ((start, (0, 1, 2)), (end, (2, 1, 0))):
        m.put(paint, gw.mesh([(x, y, z) for x, z in points], [face],
                             uv0=[(x/4, -z/3) for x, z in points]))


def pitch(m, paint, a, b, front, back, trim):
    x, z = a
    u, h = b
    top = [(x, front, z), (u, front, h), (u, back, h), (x, back, z)]
    lower = [(i, j, k-.138) for i, j, k in top]
    quad(m, paint, top, (hypot(u-x, h-z)/1.8, (back-front)/1.8))
    quad(m, BEAM, lower[::-1])
    for i, j in ((0, 1), (2, 3)):
        quad(m, trim, [lower[i], lower[j], top[j], top[i]])


def chimney(m, x, y, base, height):
    m.box(OXIDE, (x, y, base+height/2), (.62, .7, height))
    m.box(TAR, (x, y, base+height+.07), (.776, .826, .14))
    if m.near:
        for dy in (-.162, .162):
            m.disc(STEEL, (x, y+dy, base+height+.285), .124, .29, sides=10)
        m.box(SAND, (x, y, base+height-.18), (.671, .748, .094))


def gable(m, left, right, start, end, eaves, rise, wall, trim=CREAM, tile=pantiles, over=.22, valley=False):
    mid, peak = (left+right)/2, eaves+rise
    end_wall(m, wall, [(left, eaves), (right, eaves), (mid, peak)], start, end)
    edge = eaves+.14-over*2*rise/(right-left)
    front, back = start-.22, end+.22
    pitch(m, tile, (left-over, edge), (mid, peak+.14), front, back, trim)
    pitch(m, tile, (mid, peak+.14), (right+over, edge), front, back, trim)
    gutters = (right+over,) if valley else (left-over, right+over)
    for x in gutters:
        m.box(IRON, (x, (start+end)/2, edge-.09), (.131, end-start+.495, .202))
    if m.near:
        m.box(TAR, (mid, (start+end)/2, peak+.142), (.142, end-start+.512, .09))


def sawtooth(m, half, depth, eaves):
    """A ribbed zinc slope and vertical clerestory every 3.87 m."""
    bay = 2*half/3
    for i in range(3):
        a, b = -half+i*bay, -half+(i+1)*bay
        end_wall(m, STEEL, [(a, eaves), (b, eaves), (b, eaves+1.53)], 0, depth)
        pitch(m, ZINC, (a, eaves+.14), (b, eaves+1.67), -.22, depth+.22, IRON)
        m.box(GLASS, (b-.038, depth/2, eaves+.78), (.076, depth+.114, 1.56))
        m.box(IRON, (b, depth/2, eaves+1.648), (.112, depth+.493, .11))
        if m.near:
            for j in range(7):
                m.box(IRON, (b+.016, j*depth/6, eaves+.816), (.089, .079, 1.53))
        if m.fine:
            for j in range(1, 7):
                m.box(STEEL, (a+j*bay/7, depth/2, eaves+.16+1.53*j/7),
                      (.048, depth+.438, .048))

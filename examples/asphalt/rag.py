"""Folded cotton from the inspection bay, with a woven edge and oil transfer marks."""

from math import cos, exp, pi, sin

import greenware as gw
import numpy as np

from examples.gaengeviertel.surfaces import grain, tile


def cotton():
    """Fade two woven bands into the hem before staining the folded fabric."""
    rng = np.random.default_rng(128)
    y, x = np.indices((160, 320))
    edge = np.minimum(x, 319-x)
    hem = np.minimum(edge, np.minimum(y, 159-y))
    fabric = np.full((*x.shape, 3), (170, 192, 187), float)
    fabric[(edge >= 14) & (edge < 21)] = (51, 91, 101)
    fabric[(edge == 24) | (edge == 25)] = (165, 63, 56)
    fabric[hem < 4] *= .73
    fabric[(hem == 4) & ((x+y)%5 < 3)] = (227, 219, 188)
    mottling = grain(rng, x.shape, 8)
    u = x+2.7*mottling
    v = y+3.1*grain(rng, x.shape, 8)
    oil = np.zeros_like(u)
    for cx, cy, w, h, slope in ((75, 96, 59, 9, -.42), (73, 110, 34, 8, -.38),
                                (128, 57, 31, 23, .6), (287, 36, 27, 21, .3), (180, 122, 18, 12, 0)):
        oil += np.exp(-((u-cx)/w)**2-((v-cy+(u-cx)*slope)/h)**2)
    ring = np.hypot(u-105, v-72)
    oil += .77*np.exp(-((ring-27)/3.2)**2)
    for _ in range(24):
        radius = rng.uniform(.7, 3)
        oil += np.exp(-((x-rng.uniform(10, 308))**2+(y-rng.uniform(8, 151))**2)/radius**2)
    bleed = np.clip(oil*2, 0, 1)[..., None]
    stain = np.clip(oil*1.35-.13, 0, 1)[..., None]
    fabric = fabric*(1-bleed)+[122, 95, 57]*bleed
    fabric = fabric*(1-stain)+[33, 35, 33]*stain
    thread = ((x+2*y)%5 < 2)*13-5 + rng.normal(0, 5, x.shape)
    return tile(fabric+(thread+7*mottling)[..., None])


def drape(u, v):
    """Gather the cloth into soft ridges with flat valleys resting on the worktop."""
    x = .30*(u-.5)+.011*sin(7*v+u)+.013*sin(4*v+3*u)
    y = .22*(v-.5)+.015*sin(8*u+v)+.005*cos(18*u-2*v)
    a = (u-.17-.15*v-.046*sin(8*v))/.085
    b = (u-.46-.085*sin(5*v))/.082
    c = (u-.74+.095*v-.036*sin(7*v))/.079
    ridge = .032*exp(-a*a-((v-.26)/.52)**2)+.048*exp(-b*b-((v-.66)/.46)**2)
    ridge += .026*exp(-c*c-((v-.18)/.5)**2)
    ridge += .019*exp(-((v-.19-.35*u)/.091)**2-((u-.72)/.28)**2)
    return x, y, max(0, ridge+.004*sin(26*u+11*v)+.002*cos(14*v-17*u)-.003)


def row(n, turn, v):
    """Roll the right edge through half a turn and lay it back over matching vertices."""
    radius = .012+.003*sin(8*v)
    for i in range(n+1):
        yield drape(i/n, v)
    x, y, z = drape(1, v)
    for i in range(1, turn+1):
        a = pi*i/turn
        yield x+radius*sin(a), y, z+radius*(1-cos(a))
    for i in range(1, n//3+1):
        t = 3*i/n
        x, y, z = drape(1-i/n, v)
        yield x, y, z+2*radius*(1-t)+.005*t


def rag(m):
    """Wrap the side seam between two offset faces to keep the rolled edge closed."""
    n, turn, depth = ((18, 4, 14), (12, 2, 8), (6, 2, 4))[m.lod]
    cloth = np.array([list(row(n, turn, j/depth)) for j in range(depth+1)])
    length = cloth.shape[1]
    angle = np.r_[np.zeros(n), np.linspace(0, pi, turn+1), np.full(n//3, pi)]
    offset = .00095*np.column_stack((-np.sin(angle), np.zeros(length), np.cos(angle)))
    points = np.vstack((cloth+offset, cloth-offset)).reshape(-1, 3)
    points[:, 2] -= points[:, 2].min()
    u = np.cumsum(np.linalg.norm(np.diff(cloth, axis=1), axis=2).mean(axis=0))
    uv = [(s, 1-j/depth) for j in range(depth+1) for s in np.r_[0, u/u[-1]]]
    faces = []
    for j in range(depth):
        for i in range(length-1):
            a = j*length+i
            faces.extend(((a, a+1, a+length+1), (a, a+length+1, a+length)))
    count = len(uv)
    faces += [(c+count, b+count, a+count) for a, b, c in faces]
    grid = np.arange(count).reshape(-1, length)
    edge = np.r_[grid[0, :-1], grid[:-1, -1], grid[-1, :0:-1], grid[::-1, 0]]
    for a, b in zip(edge, edge[1:]):
        faces.extend(((a, a+count, b+count), (a, b+count, b)))
    uv = np.vstack((uv, .99*np.array(uv)+.005))
    m.put(cotton, gw.mesh(points, faces, uv0=uv, crease_deg=72))
